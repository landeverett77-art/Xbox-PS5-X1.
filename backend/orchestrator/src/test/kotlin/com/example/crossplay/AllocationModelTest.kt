package com.example.crossplay

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull

class AllocationModelTest {
    @Test
    fun acceptsValidMatchRequest() {
        val request = AllocationRequest(
            matchId = "match_123",
            buildId = "build-abc",
            preferredRegions = listOf("CanadaCentral", "EastUS"),
            maxPlayers = 8
        )
        assertNull(request.validate())
    }

    @Test
    fun rejectsInvalidMatchIdentifiers() {
        assertEquals(false, isValidMatchId("../match"))
        assertEquals(false, isValidMatchId("ab"))
        assertEquals(true, isValidMatchId("match-123_abc"))
    }

    @Test
    fun rejectsInvalidAllocationBoundsAndProtocols() {
        val base = AllocationRequest(
            matchId = "match-123",
            buildId = "build-1",
            preferredRegions = listOf("CanadaCentral"),
            maxPlayers = 8
        )
        assertEquals("invalid_max_players", base.copy(maxPlayers = 0).validate())
        assertEquals("invalid_port_protocol", base.copy(portProtocol = "ICMP").validate())
        assertEquals("invalid_preferred_regions", base.copy(preferredRegions = emptyList()).validate())
    }
}
