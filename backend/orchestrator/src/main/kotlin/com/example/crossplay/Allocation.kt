package com.example.crossplay

import io.lettuce.core.SetArgs
import io.lettuce.core.api.sync.RedisCommands
import kotlinx.serialization.Serializable
import kotlinx.serialization.encodeToString
import kotlinx.serialization.json.Json

/**
 * Hosting is independent of the player's client platform. A ROG Ally can
 * authenticate through Xbox while using the same provider as a console match.
 */
@Serializable
enum class HostingProviderId { PLAYFAB_MPS, PTERODACTYL }

@Serializable
enum class AllocationState {
    REQUESTED, ALLOCATING, READY, FAILED, RELEASING, RELEASED
}

@Serializable
data class AllocationRequest(
    val matchId: String,
    val buildId: String,
    val preferredRegions: List<String>,
    val maxPlayers: Int,
    val portName: String = "game",
    val portProtocol: String = "UDP"
)

@Serializable
data class ServerPort(
    val name: String,
    val protocol: String,
    val publicPort: Int
)

@Serializable
data class AllocationRecord(
    val matchId: String,
    val provider: HostingProviderId,
    val providerAllocationId: String? = null,
    val buildId: String,
    val state: AllocationState,
    val region: String? = null,
    val publicAddress: String? = null,
    val ports: List<ServerPort> = emptyList(),
    val createdAtEpochSeconds: Long,
    val updatedAtEpochSeconds: Long,
    val failureCode: String? = null
)

interface GameServerProvider {
    val id: HostingProviderId
    suspend fun allocate(request: AllocationRequest): AllocationRecord
    suspend fun getStatus(providerAllocationId: String): AllocationRecord
    suspend fun release(providerAllocationId: String)
}

/**
 * Redis SET NX provides atomic create-if-absent semantics across orchestrator
 * replicas. The first request for a match wins; retries read the same record
 * instead of creating a second provider allocation.
 *
 * This is a reservation store, not a substitute for a provider allocation or
 * a durable SQL match database. Redis persistence/HA must be configured by
 * the deployment before production use.
 */
interface AllocationStore {
    fun createIfAbsent(record: AllocationRecord): AllocationRecord
    fun find(matchId: String): AllocationRecord?
}

class RedisAllocationStore(
    private val commands: RedisCommands<String, String>,
    private val json: Json = Json { ignoreUnknownKeys = true; encodeDefaults = true },
    private val ttlSeconds: Long = 86_400
) : AllocationStore {
    init {
        require(ttlSeconds > 0) { "ttlSeconds must be positive" }
    }

    override fun createIfAbsent(record: AllocationRecord): AllocationRecord {
        require(isValidMatchId(record.matchId)) { "Invalid match ID" }
        val key = key(record.matchId)
        val encoded = json.encodeToString(record)
        val created = commands.set(key, encoded, SetArgs.Builder.nx().ex(ttlSeconds))
        if (created == "OK") return record
        val existing = commands.get(key)
            ?: error("Allocation reservation disappeared during create")
        return json.decodeFromString<AllocationRecord>(existing)
    }

    override fun find(matchId: String): AllocationRecord? {
        if (!isValidMatchId(matchId)) return null
        return commands.get(key(matchId))?.let {
            json.decodeFromString<AllocationRecord>(it)
        }
    }

    private fun key(matchId: String) = "allocation:$matchId"
}

fun isValidMatchId(value: String): Boolean =
    value.length in 3..64 && value.all {
        it.isLetterOrDigit() || it == '-' || it == '_'
    }

fun AllocationRequest.validate(): String? {
    if (!isValidMatchId(matchId)) return "invalid_match_id"
    if (buildId.isBlank() || buildId.length > 128) return "invalid_build_id"
    if (preferredRegions.isEmpty() || preferredRegions.size > 10 ||
        preferredRegions.any { it.isBlank() || it.length > 64 }) {
        return "invalid_preferred_regions"
    }
    if (maxPlayers !in 1..256) return "invalid_max_players"
    if (portName.isBlank() || portName.length > 64) return "invalid_port_name"
    if (!portProtocol.equals("UDP", true) && !portProtocol.equals("TCP", true)) {
        return "invalid_port_protocol"
    }
    return null
}
