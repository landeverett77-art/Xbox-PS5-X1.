package com.example.crossplay

import com.auth0.jwt.JWT
import com.auth0.jwt.algorithms.Algorithm
import io.ktor.http.HttpStatusCode
import io.ktor.serialization.kotlinx.json.json
import io.ktor.server.application.*
import io.ktor.server.engine.embeddedServer
import io.ktor.server.netty.Netty
import io.ktor.server.plugins.contentnegotiation.ContentNegotiation
import io.ktor.server.plugins.calllogging.CallLogging
import io.ktor.server.request.header
import io.ktor.server.request.receive
import io.ktor.server.response.respond
import io.ktor.server.routing.*
import io.ktor.server.websocket.*
import io.ktor.websocket.*
import kotlinx.serialization.Serializable
import kotlinx.serialization.encodeToString
import kotlinx.serialization.decodeFromString
import kotlinx.serialization.json.Json
import io.lettuce.core.RedisClient
import io.lettuce.core.SetArgs
import io.lettuce.core.pubsub.RedisPubSubAdapter
import java.time.Duration
import kotlinx.coroutines.channels.Channel
import kotlinx.coroutines.launch
import kotlin.time.Duration.Companion.seconds

@Serializable data class ApiError(val error: String)
@Serializable data class JoinRequest(val platform: String)
@Serializable data class LobbyEvent(val type: String, val lobbyId: String, val playerId: String, val platform: String? = null, val members: List<LobbyMember>? = null)
@Serializable data class LobbyMember(val playerId: String, val platform: String)
@Serializable data class JoinResponse(val lobbyId: String, val playerId: String, val status: String)
@Serializable data class DeviceLockStatus(val deviceId: String, val locked: Boolean, val reason: String)
@Serializable data class DeviceRevokeRequest(val action: String, val deviceId: String, val timestampEpochSeconds: Long, val nonce: String, val signatureBase64: String)

private val codec = Json { ignoreUnknownKeys = true; encodeDefaults = true }
private val platforms = setOf("android", "xbox", "ps5")

fun main() {
    val redisUrl = System.getenv("REDIS_URL") ?: "redis://localhost:6379"
    val secret = System.getenv("JWT_HS256_SECRET") ?: error("JWT_HS256_SECRET is required")
    require(secret.length >= 32) { "JWT_HS256_SECRET must be at least 32 characters" }
    val port = System.getenv("PORT")?.toIntOrNull() ?: 8080
    val ownerEntityId = System.getenv("OWNER_ENTITY_ID")
    val ownerPublicKey = System.getenv("OWNER_PUBLIC_KEY_ED25519")
    val redis = RedisClient.create(redisUrl)
    val redisConnection = redis.connect()
    redisConnection.setTimeout(Duration.ofSeconds(3))

    embeddedServer(Netty, port = port) {
        install(ContentNegotiation) { json(codec) }
        install(CallLogging)
        install(WebSockets) { pingPeriod = 20.seconds; timeout = 30.seconds; maxFrameSize = 16 * 1024L }
        routing {
            PspPairingRoutes(
                redis = redisConnection.sync(),
                publicVerifyUrl = System.getenv("PUBLIC_VERIFY_URL") ?: ""
            ).register(this)
            get("/health/live") { call.respond(mapOf("status" to "ok")) }
            // Owner allowlist: no configured trust anchor means all device-admin operations fail closed.
            post("/api/v1/owner/devices/enroll") {
                if (ownerEntityId.isNullOrBlank() || ownerPublicKey.isNullOrBlank()) { call.respond(HttpStatusCode.ServiceUnavailable, ApiError("owner_trust_anchor_unconfigured")); return@post }
                val grant = try { call.receive<OwnerDeviceSecurity.DeviceGrant>() } catch (_: Exception) { call.respond(HttpStatusCode.BadRequest, ApiError("invalid_grant")); return@post }
                val now = java.time.Instant.now().epochSecond
                if (!OwnerDeviceSecurity.verifyOwnerGrant(ownerEntityId, ownerPublicKey, grant, now)) { call.respond(HttpStatusCode.Forbidden, ApiError("invalid_owner_grant")); return@post }
                val commands = redisConnection.sync()
                val revokedAt = commands.get("owner:device:${grant.deviceId}:revoked_at")?.toLongOrNull()
                if (revokedAt != null && grant.issuedAtEpochSeconds <= revokedAt) { call.respond(HttpStatusCode.Forbidden, ApiError("grant_predates_revocation")); return@post }
                commands.set("owner:device:${grant.deviceId}:grant", codec.encodeToString(grant))
                commands.del("owner:device:${grant.deviceId}:revoked_at")
                call.respond(mapOf("status" to "enrolled", "deviceId" to grant.deviceId, "keyFingerprint" to OwnerDeviceSecurity.publicKeyFingerprint(grant.devicePublicKeyBase64)))
            }
            post("/api/v1/owner/devices/revoke") {
                if (ownerEntityId.isNullOrBlank() || ownerPublicKey.isNullOrBlank()) { call.respond(HttpStatusCode.ServiceUnavailable, ApiError("owner_trust_anchor_unconfigured")); return@post }
                val request = try { call.receive<DeviceRevokeRequest>() } catch (_: Exception) { call.respond(HttpStatusCode.BadRequest, ApiError("invalid_revoke_request")); return@post }
                val action = OwnerDeviceSecurity.OwnerAction(request.action, request.deviceId, request.timestampEpochSeconds, request.nonce, request.signatureBase64)
                val now = java.time.Instant.now().epochSecond
                if (!OwnerDeviceSecurity.verifyOwnerAction(ownerPublicKey, action, now)) { call.respond(HttpStatusCode.Forbidden, ApiError("invalid_owner_signature")); return@post }
                val commands = redisConnection.sync()
                val accepted = commands.set("owner:action:nonce:${request.nonce}", "1", SetArgs.Builder.nx().ex(600))
                if (accepted != "OK") { call.respond(HttpStatusCode.Conflict, ApiError("replayed_owner_action")); return@post }
                commands.set("owner:device:${request.deviceId}:revoked_at", now.toString())
                commands.del("owner:device:${request.deviceId}:grant")
                call.respond(mapOf("status" to "revoked", "deviceId" to request.deviceId))
            }
            get("/api/v1/owner/devices/{deviceId}/lock") {
                val deviceId = call.parameters["deviceId"]?.takeIf { it.matches(Regex("[A-Za-z0-9._:-]{1,128}")) }
                if (deviceId == null) { call.respond(HttpStatusCode.BadRequest, ApiError("invalid_device_id")); return@get }
                if (ownerEntityId.isNullOrBlank() || ownerPublicKey.isNullOrBlank()) { call.respond(HttpStatusCode.ServiceUnavailable, ApiError("owner_trust_anchor_unconfigured")); return@get }
                val commands = redisConnection.sync()
                val raw = commands.get("owner:device:$deviceId:grant")
                val grant = raw?.let { runCatching { codec.decodeFromString<OwnerDeviceSecurity.DeviceGrant>(it) }.getOrNull() }
                val revoked = commands.get("owner:device:$deviceId:revoked_at") != null
                val valid = !revoked && grant != null && grant.deviceId == deviceId && OwnerDeviceSecurity.verifyOwnerGrant(ownerEntityId, ownerPublicKey, grant, java.time.Instant.now().epochSecond)
                val reason = when { revoked -> "revoked"; grant == null -> "not_enrolled"; !valid -> "invalid_or_expired_grant"; else -> "authorized" }
                call.respond(DeviceLockStatus(deviceId, locked = !valid, reason = reason))
            }

            get("/health/ready") {
                try { redisConnection.sync().ping(); call.respond(mapOf("status" to "ready")) }
                catch (_: Exception) { call.respond(HttpStatusCode.ServiceUnavailable, ApiError("redis_unavailable")) }
            }
            post("/api/v1/lobbies/{lobbyId}/join") {
                val identity = authenticate(call.request.header("Authorization"), secret)
                if (identity == null) { call.respond(HttpStatusCode.Unauthorized, ApiError("unauthorized")); return@post }
                val lobbyId = call.parameters["lobbyId"]?.takeIf(::validLobbyId)
                if (lobbyId == null) { call.respond(HttpStatusCode.BadRequest, ApiError("invalid_lobby_id")); return@post }
                val request = try { call.receive<JoinRequest>() } catch (_: Exception) { call.respond(HttpStatusCode.BadRequest, ApiError("invalid_request")); return@post }
                val platform = request.platform.lowercase()
                if (platform !in platforms || identity.platform != platform) { call.respond(HttpStatusCode.Forbidden, ApiError("platform_claim_mismatch")); return@post }
                val commands = redisConnection.sync()
                val key = "lobby:$lobbyId:members"
                commands.hset(key, identity.playerId, platform)
                commands.expire(key, 3600)
                val roster = commands.hgetall(key).map { LobbyMember(it.key, it.value) }
                val event = LobbyEvent("member_joined", lobbyId, identity.playerId, platform, roster)
                commands.publish("lobby:$lobbyId:events", codec.encodeToString(event))
                call.respond(JoinResponse(lobbyId, identity.playerId, "joined"))
            }
            webSocket("/ws/lobbies/{lobbyId}") {
                val identity = authenticate(call.request.header("Authorization"), secret)
                val lobbyId = call.parameters["lobbyId"]?.takeIf(::validLobbyId)
                if (identity == null || lobbyId == null) { close(CloseReason(CloseReason.Codes.VIOLATED_POLICY, "unauthorized_or_invalid_lobby")); return@webSocket }
                val commands = redisConnection.sync()
                if (!commands.hexists("lobby:$lobbyId:members", identity.playerId)) { close(CloseReason(CloseReason.Codes.VIOLATED_POLICY, "join_lobby_first")); return@webSocket }
                val pubsubConnection = redis.connectPubSub()
                val pubsub = pubsubConnection.sync()
                val eventQueue = Channel<String>(Channel.BUFFERED)
                val listener = object : RedisPubSubAdapter<String, String>() {
                    override fun message(channel: String, message: String) {
                        if (channel == "lobby:$lobbyId:events") eventQueue.trySend(message)
                    }
                }
                pubsubConnection.addListener(listener)
                pubsub.subscribe("lobby:$lobbyId:events")
                val forwardEvents = launch {
                    for (message in eventQueue) send(Frame.Text(message))
                }
                try {
                    for (frame in incoming) {
                        if (frame is Frame.Close) break
                        if (frame is Frame.Text && frame.readText().length > 2048) {
                            close(CloseReason(CloseReason.Codes.TOO_BIG, "message_too_large"))
                            break
                        }
                    }
                } finally {
                    forwardEvents.cancel()
                    eventQueue.close()
                    pubsub.unsubscribe("lobby:$lobbyId:events")
                    pubsubConnection.removeListener(listener)
                    pubsubConnection.close()
                }
            }
        }
    }.start(wait = true)
    redisConnection.close()
    redis.shutdown()
}

private data class Identity(val playerId: String, val platform: String)
private fun authenticate(header: String?, secret: String): Identity? = runCatching {
    val token = header?.takeIf { it.startsWith("Bearer ") }?.removePrefix("Bearer ") ?: return null
    val decoded = JWT.require(Algorithm.HMAC256(secret)).build().verify(token)
    val playerId = decoded.getClaim("sub").asString()?.takeIf { it.isNotBlank() } ?: return null
    val platform = decoded.getClaim("platform").asString()?.lowercase()?.takeIf { it in platforms } ?: return null
    Identity(playerId, platform)
}.getOrNull()

private fun validLobbyId(value: String): Boolean = value.length in 3..64 && value.all { it.isLetterOrDigit() || it == '-' || it == '_' }
