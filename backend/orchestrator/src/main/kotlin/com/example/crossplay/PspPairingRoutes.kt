package com.example.crossplay

import io.ktor.http.HttpHeaders
import io.ktor.http.HttpStatusCode
import io.ktor.server.application.call
import io.ktor.server.response.respond
import io.ktor.server.routing.Route
import io.ktor.server.routing.get
import io.ktor.server.routing.post
import io.lettuce.core.ScriptOutputType
import io.lettuce.core.api.sync.RedisCommands
import kotlinx.serialization.Serializable
import kotlinx.serialization.decodeFromString
import kotlinx.serialization.encodeToString
import kotlinx.serialization.json.Json
import java.security.MessageDigest
import java.security.SecureRandom
import java.time.Instant
import java.util.Base64

@Serializable
data class PspDeviceCodeResponse(
    val device_code: String,
    val user_code: String,
    val verification_uri: String,
    val expires_in: Long,
    val interval: Int = 5
)

@Serializable
data class PspDevicePollResponse(
    val status: String,
    val session_token: String? = null,
    val error: String? = null
)

internal enum class PspPairingPollState { PENDING, EXPIRED, DENIED }

internal fun classifyPspPairingPoll(status: String, expiresAtEpochSeconds: Long, nowEpochSeconds: Long): PspPairingPollState =
    when {
        nowEpochSeconds >= expiresAtEpochSeconds -> PspPairingPollState.EXPIRED
        status == "PENDING" -> PspPairingPollState.PENDING
        else -> PspPairingPollState.DENIED
    }

@Serializable
private data class PspPairingRecord(
    val status: String,
    val expires_at_epoch_seconds: Long
)

/**
 * Redis-backed PSP device-code bootstrap.
 *
 * This deliberately does not implement Sony OAuth or issue a PSP session token.
 * Those transitions are added only after the approved Sony partner configuration
 * and the browser-confirmation flow are available.
 */
class PspPairingRoutes(
    private val redis: RedisCommands<String, String>,
    private val publicVerifyUrl: String,
    private val json: Json = Json { encodeDefaults = true }
) {
    fun register(route: Route) {
        with(route) {
            post("/device/code") {
                if (!publicVerifyUrl.startsWith("https://")) {
                    call.respond(HttpStatusCode.ServiceUnavailable, mapOf("error" to "secure_verification_url_unconfigured"))
                    return@post
                }

                call.response.headers.append(HttpHeaders.CacheControl, "no-store")
                val created = createPairing()
                if (created == null) {
                    call.respond(HttpStatusCode.ServiceUnavailable, mapOf("error" to "pairing_temporarily_unavailable"))
                    return@post
                }
                call.respond(HttpStatusCode.OK, created)
            }

            get("/device/poll") {
                call.response.headers.append(HttpHeaders.CacheControl, "no-store")
                val rawCode = call.request.queryParameters["device_code"]
                if (rawCode.isNullOrBlank() || rawCode.length !in 32..128) {
                    call.respond(HttpStatusCode.BadRequest, mapOf("error" to "invalid_device_code"))
                    return@get
                }

                val digest = digest(rawCode)
                val rawRecord = redis.get(pairingKey(digest))
                if (rawRecord == null) {
                    call.respond(HttpStatusCode.NotFound, PspDevicePollResponse("expired_token", error = "unknown_or_expired_device_code"))
                    return@get
                }

                val record = runCatching { json.decodeFromString<PspPairingRecord>(rawRecord) }.getOrNull()
                if (record == null) {
                    call.respond(HttpStatusCode.InternalServerError, mapOf("error" to "pairing_record_invalid"))
                    return@get
                }

                when (classifyPspPairingPoll(record.status, record.expires_at_epoch_seconds, Instant.now().epochSecond)) {
                    PspPairingPollState.EXPIRED -> {
                        redis.del(pairingKey(digest))
                        call.respond(HttpStatusCode.BadRequest, PspDevicePollResponse("expired_token"))
                    }
                    PspPairingPollState.PENDING -> call.respond(HttpStatusCode.Accepted, PspDevicePollResponse("authorization_pending"))
                    // No route can set AUTHORIZED yet: the Sony OAuth callback is intentionally not enabled.
                    PspPairingPollState.DENIED -> call.respond(HttpStatusCode.BadRequest, PspDevicePollResponse("access_denied", error = "pairing_not_authorized"))
                }
            }
        }
    }

    private fun createPairing(): PspDeviceCodeResponse? {
        val ttlSeconds = 600L
        repeat(8) {
            val deviceCode = randomToken(32)
            val userCode = humanCode()
            val digest = digest(deviceCode)
            val record = PspPairingRecord(
                status = "PENDING",
                expires_at_epoch_seconds = Instant.now().plusSeconds(ttlSeconds).epochSecond
            )
            val script = """
                if redis.call('EXISTS', KEYS[1]) == 1 or redis.call('EXISTS', KEYS[2]) == 1 then
                    return 0
                end
                redis.call('SET', KEYS[1], ARGV[1], 'EX', ARGV[2])
                redis.call('SET', KEYS[2], ARGV[3], 'EX', ARGV[2])
                return 1
            """.trimIndent()
            val inserted = runCatching {
                redis.eval<Long>(
                    script,
                    ScriptOutputType.INTEGER,
                    arrayOf(pairingKey(digest), userCodeKey(userCode)),
                    json.encodeToString(record),
                    ttlSeconds.toString(),
                    digest
                )
            }.getOrNull() ?: return null

            if (inserted == 1L) {
                return PspDeviceCodeResponse(deviceCode, userCode, publicVerifyUrl, ttlSeconds)
            }
        }
        return null
    }

    private fun randomToken(size: Int): String {
        val bytes = ByteArray(size)
        secureRandom.nextBytes(bytes)
        return Base64.getUrlEncoder().withoutPadding().encodeToString(bytes)
    }

    private fun humanCode(): String {
        val alphabet = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
        val chars = CharArray(6) { alphabet[secureRandom.nextInt(alphabet.length)] }
        return "${chars.concatToString().substring(0, 3)}-${chars.concatToString().substring(3, 6)}"
    }

    private fun digest(value: String): String =
        Base64.getUrlEncoder().withoutPadding().encodeToString(
            MessageDigest.getInstance("SHA-256").digest(value.toByteArray(Charsets.UTF_8))
        )

    private fun pairingKey(digest: String) = "psp:pairing:$digest"
    private fun userCodeKey(code: String) = "psp:user-code:$code"

    private companion object {
        val secureRandom = SecureRandom()
    }
}
