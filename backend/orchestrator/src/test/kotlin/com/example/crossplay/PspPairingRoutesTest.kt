package com.example.crossplay

import kotlin.test.Test
import kotlin.test.assertEquals

class PspPairingRoutesTest {
    @Test
    fun pendingPairingRemainsPendingBeforeExpiry() {
        assertEquals(
            PspPairingPollState.PENDING,
            classifyPspPairingPoll("PENDING", expiresAtEpochSeconds = 700, nowEpochSeconds = 699)
        )
    }

    @Test
    fun pairingExpiresAtTheExactExpirySecond() {
        assertEquals(
            PspPairingPollState.EXPIRED,
            classifyPspPairingPoll("PENDING", expiresAtEpochSeconds = 700, nowEpochSeconds = 700)
        )
    }

    @Test
    fun unknownOrUnauthorizedStatesFailClosed() {
        assertEquals(
            PspPairingPollState.DENIED,
            classifyPspPairingPoll("AUTHORIZED", expiresAtEpochSeconds = 700, nowEpochSeconds = 699)
        )
        assertEquals(
            PspPairingPollState.DENIED,
            classifyPspPairingPoll("UNRECOGNIZED", expiresAtEpochSeconds = 700, nowEpochSeconds = 699)
        )
    }

    @Test
    fun expiryTakesPrecedenceOverPairingStatus() {
        assertEquals(
            PspPairingPollState.EXPIRED,
            classifyPspPairingPoll("AUTHORIZED", expiresAtEpochSeconds = 700, nowEpochSeconds = 701)
        )
    }
}
