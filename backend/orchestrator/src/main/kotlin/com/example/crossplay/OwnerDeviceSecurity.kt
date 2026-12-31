package com.example.crossplay

import kotlinx.serialization.Serializable
import java.nio.charset.StandardCharsets
import java.security.KeyFactory
import java.security.MessageDigest
import java.security.Signature
import java.security.spec.X509EncodedKeySpec
import java.util.Base64

/**
 * Cryptographic primitives for a single-owner, multi-device trust model.
 * The owner public key is provisioned out-of-band by the deployment operator.
 * Persistence, revocation and atomic nonce replay checks belong to the caller.
 */
object OwnerDeviceSecurity {
    const val MAX_CLOCK_SKEW_SECONDS = 300L
    const val MAX_GRANT_LIFETIME_SECONDS = 31_536_000L

    @Serializable
    data class DeviceGrant(
        val ownerEntityId: String,
        val deviceId: String,
        val devicePublicKeyBase64: String,
        val deviceProfile: String,
        val permissions: Set<String>,
        val issuedAtEpochSeconds: Long,
        val expiresAtEpochSeconds: Long,
        val ownerSignatureBase64: String
    )

    @Serializable
    data class OwnerAction(
        val action: String,
        val deviceId: String,
        val timestampEpochSeconds: Long,
        val nonce: String,
        val signatureBase64: String
    )

    data class SignedRequest(
        val method: String,
        val pathAndQuery: String,
        val timestampEpochSeconds: Long,
        val nonce: String,
        val body: ByteArray,
        val signatureBase64: String
    )

    fun verifyOwnerGrant(configuredOwnerEntityId: String, ownerPublicKeyBase64: String,
                         grant: DeviceGrant, nowEpochSeconds: Long): Boolean {
        if (!validIdentifier(configuredOwnerEntityId) ||
            grant.ownerEntityId != configuredOwnerEntityId ||
            !validIdentifier(grant.deviceId) || !validIdentifier(grant.deviceProfile) ||
            grant.permissions.isEmpty() || grant.permissions.any { !validPermission(it) } ||
            !validPublicKey(grant.devicePublicKeyBase64)) return false

        if (grant.issuedAtEpochSeconds > nowEpochSeconds + MAX_CLOCK_SKEW_SECONDS ||
            grant.expiresAtEpochSeconds <= nowEpochSeconds ||
            grant.expiresAtEpochSeconds <= grant.issuedAtEpochSeconds ||
            grant.expiresAtEpochSeconds - grant.issuedAtEpochSeconds > MAX_GRANT_LIFETIME_SECONDS
        ) return false

        return verifyEd25519(ownerPublicKeyBase64, canonicalGrant(grant), grant.ownerSignatureBase64)
    }

    fun verifyDeviceRequestSignature(devicePublicKeyBase64: String, request: SignedRequest,
                                     nowEpochSeconds: Long): Boolean {
        if (!validPublicKey(devicePublicKeyBase64) ||
            !request.method.matches(Regex("[A-Z]{3,10}")) ||
            !request.pathAndQuery.startsWith("/") || request.pathAndQuery.startsWith("//") ||
            request.pathAndQuery.any { it == '\n' || it == '\r' } ||
            request.timestampEpochSeconds < nowEpochSeconds - MAX_CLOCK_SKEW_SECONDS ||
            request.timestampEpochSeconds > nowEpochSeconds + MAX_CLOCK_SKEW_SECONDS ||
            !request.nonce.matches(Regex("[A-Za-z0-9_-]{22,128}"))) return false

        return verifyEd25519(devicePublicKeyBase64, canonicalRequest(request), request.signatureBase64)
    }

    fun verifyOwnerAction(ownerPublicKeyBase64: String, action: OwnerAction, nowEpochSeconds: Long): Boolean {
        if (action.action !in setOf("revoke-device") || !validIdentifier(action.deviceId) ||
            action.timestampEpochSeconds < nowEpochSeconds - MAX_CLOCK_SKEW_SECONDS ||
            action.timestampEpochSeconds > nowEpochSeconds + MAX_CLOCK_SKEW_SECONDS ||
            !action.nonce.matches(Regex("[A-Za-z0-9_-]{22,128}"))) return false
        return verifyEd25519(ownerPublicKeyBase64, canonicalOwnerAction(action), action.signatureBase64)
    }

    fun canonicalOwnerAction(action: OwnerAction): ByteArray = listOf(
        "OWNER-DEVICE-ACTION-V1", action.action, action.deviceId,
        action.timestampEpochSeconds.toString(), action.nonce
    ).joinToString("\\n").toByteArray(StandardCharsets.UTF_8)

    fun canonicalGrant(grant: DeviceGrant): ByteArray = listOf(
        "OWNER-DEVICE-GRANT-V1", grant.ownerEntityId, grant.deviceId,
        grant.devicePublicKeyBase64, grant.deviceProfile,
        grant.permissions.sorted().joinToString(","),
        grant.issuedAtEpochSeconds.toString(), grant.expiresAtEpochSeconds.toString()
    ).joinToString("\n").toByteArray(StandardCharsets.UTF_8)

    fun canonicalRequest(request: SignedRequest): ByteArray {
        val bodyHash = MessageDigest.getInstance("SHA-256").digest(request.body)
            .joinToString("") { "%02x".format(it) }
        return listOf("OWNER-DEVICE-REQUEST-V1", request.method, request.pathAndQuery,
            request.timestampEpochSeconds.toString(), request.nonce, bodyHash)
            .joinToString("\n").toByteArray(StandardCharsets.UTF_8)
    }

    fun publicKeyFingerprint(publicKeyBase64: String): String {
        val encoded = Base64.getDecoder().decode(publicKeyBase64)
        return MessageDigest.getInstance("SHA-256").digest(encoded)
            .joinToString("") { "%02x".format(it) }
    }

    private fun verifyEd25519(publicKeyBase64: String, message: ByteArray,
                              signatureBase64: String): Boolean = runCatching {
        val keyBytes = Base64.getDecoder().decode(publicKeyBase64)
        val signatureBytes = Base64.getDecoder().decode(signatureBase64)
        val publicKey = KeyFactory.getInstance("Ed25519")
            .generatePublic(X509EncodedKeySpec(keyBytes))
        Signature.getInstance("Ed25519").run {
            initVerify(publicKey)
            update(message)
            verify(signatureBytes)
        }
    }.getOrDefault(false)

    private fun validPublicKey(value: String): Boolean = runCatching {
        val bytes = Base64.getDecoder().decode(value)
        KeyFactory.getInstance("Ed25519").generatePublic(X509EncodedKeySpec(bytes))
        true
    }.getOrDefault(false)

    private fun validIdentifier(value: String): Boolean =
        value.length in 1..128 && value.matches(Regex("[A-Za-z0-9._:-]+"))

    private fun validPermission(value: String): Boolean =
        value.length in 1..64 && value.matches(Regex("[a-z][a-z0-9:_-]*"))
}
