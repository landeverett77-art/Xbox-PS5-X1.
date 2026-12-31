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
import kotlinx.serialization.json.Json
import io.lettuce.core.RedisClient
import io.lettuce.core.pubsub.RedisPubSubAdapter
import java.time.Duration
import kotlinx.coroutines.channels.Channel
import kotlinx.coroutines.launch

@Serializable data class ApiError(val error: String)
@Serializable data class JoinRequest(val platform: String)
@Serializable data class LobbyEvent(val type: String, val lobbyId: String, val playerId: String, val platform: String? = null, val members: List<LobbyMember>? = null)
@Serializable data class LobbyMember(val playerId: String, val platform: String)
@Serializable data class JoinResponse(val lobbyId: String, val playerId: String, val status: String)

private val codec = Json { ignoreUnknownKeys = true; encodeDefaults = true }
private val platforms = setOf("android", "xbox", "ps5")

fun main() {
    val redisUrl = System.getenv("REDIS_URL") ?: "redis://localhost:6379"
    val secret = System.getenv("JWT_HS256_SECRET") ?: error("JWT_HS256_SECRET is required")
    require(secret.length >= 32) { "JWT_HS256_SECRET must be at least 32 characters" }
    val port = System.getenv("PORT")?.toIntOrNull() ?: 8080
    val redis = RedisClient.create(redisUrl)
    val redisConnection = redis.connect()
    redisConnection.setTimeout(Duration.ofSeconds(3))

    embeddedServer(Netty, port = port) {
        install(ContentNegotiation) { json(codec) }
        install(CallLogging)
        install(WebSockets) { pingPeriod = Duration.ofSeconds(20); timeout = Duration.ofSeconds(30); maxFrameSize = 16 * 1024L }
        routing {
            get("/health/live") { call.respond(mapOf("status" to "ok")) }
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
                if (commands.hexists("lobby:$lobbyId:members", identity.playerId) != 1L) { close(CloseReason(CloseReason.Codes.VIOLATED_POLICY, "join_lobby_first")); return@webSocket }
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
