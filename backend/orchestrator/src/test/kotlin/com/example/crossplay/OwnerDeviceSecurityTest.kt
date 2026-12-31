package com.example.crossplay

import java.security.KeyPair
import java.security.KeyPairGenerator
import java.security.Signature
import java.util.Base64
import kotlin.test.Test
import kotlin.test.assertFalse
import kotlin.test.assertTrue

class OwnerDeviceSecurityTest {
    private fun keyPair(): KeyPair = KeyPairGenerator.getInstance("Ed25519").generateKeyPair()
    private fun b64(bytes: ByteArray): String = Base64.getEncoder().encodeToString(bytes)
    private fun sign(pair: KeyPair, message: ByteArray): String =
        b64(Signature.getInstance("Ed25519").run {
            initSign(pair.private)
            update(message)
            sign()
        })

    @Test
    fun acceptsValidOwnerSignedDeviceGrant() {
        val owner = keyPair()
        val device = keyPair()
        val unsigned = OwnerDeviceSecurity.DeviceGrant(
            "single-owner", "device-ahlo2", b64(device.public.encoded), "android",
            setOf("library:read", "device:status"), 1_000, 2_000, ""
        )
        val grant = unsigned.copy(ownerSignatureBase64 =
            sign(owner, OwnerDeviceSecurity.canonicalGrant(unsigned)))
        assertTrue(OwnerDeviceSecurity.verifyOwnerGrant(
            "single-owner", b64(owner.public.encoded), grant, 1_500))
    }

    @Test
    fun rejectsDifferentOwnerAndAlteredPermissions() {
        val owner = keyPair()
        val device = keyPair()
        val unsigned = OwnerDeviceSecurity.DeviceGrant(
            "single-owner", "device-1", b64(device.public.encoded), "windows",
            setOf("library:read"), 1_000, 2_000, ""
        )
        val grant = unsigned.copy(ownerSignatureBase64 =
            sign(owner, OwnerDeviceSecurity.canonicalGrant(unsigned)))
        assertFalse(OwnerDeviceSecurity.verifyOwnerGrant(
            "other-owner", b64(owner.public.encoded), grant, 1_500))
        assertFalse(OwnerDeviceSecurity.verifyOwnerGrant(
            "single-owner", b64(owner.public.encoded),
            grant.copy(permissions = setOf("owner:admin")), 1_500))
    }

    @Test
    fun rejectsExpiredGrant() {
        val owner = keyPair()
        val device = keyPair()
        val unsigned = OwnerDeviceSecurity.DeviceGrant(
            "single-owner", "device-1", b64(device.public.encoded), "windows",
            setOf("library:read"), 100, 200, ""
        )
        val grant = unsigned.copy(ownerSignatureBase64 =
            sign(owner, OwnerDeviceSecurity.canonicalGrant(unsigned)))
        assertFalse(OwnerDeviceSecurity.verifyOwnerGrant(
            "single-owner", b64(owner.public.encoded), grant, 201))
    }

    @Test
    fun requestSignatureBindsMethodPathBodyTimestampAndNonce() {
        val device = keyPair()
        val unsigned = OwnerDeviceSecurity.SignedRequest(
            "POST", "/api/v1/owner/devices", 1_500,
            "abcdefghijklmnopqrstuv", "{\"enabled\":true}".toByteArray(), ""
        )
        val request = unsigned.copy(signatureBase64 =
            sign(device, OwnerDeviceSecurity.canonicalRequest(unsigned)))
        assertTrue(OwnerDeviceSecurity.verifyDeviceRequestSignature(
            b64(device.public.encoded), request, 1_500))
        assertFalse(OwnerDeviceSecurity.verifyDeviceRequestSignature(
            b64(device.public.encoded),
            request.copy(body = "{\"enabled\":false}".toByteArray()), 1_500))
        assertFalse(OwnerDeviceSecurity.verifyDeviceRequestSignature(
            b64(device.public.encoded), request, 2_000))
    }
}
