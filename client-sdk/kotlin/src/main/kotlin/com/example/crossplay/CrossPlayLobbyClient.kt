package com.example.crossplay

import io.ktor.client.HttpClient
import io.ktor.client.engine.cio.CIO
import io.ktor.client.plugins.websocket.WebSockets
import io.ktor.client.plugins.websocket.webSocketSession
import io.ktor.client.request.header
import io.ktor.client.request.post
import io.ktor.client.request.setBody
import io.ktor.client.statement.bodyAsText
import io.ktor.http.ContentType
import io.ktor.http.HttpHeaders
import io.ktor.http.contentType
import io.ktor.serialization.kotlinx.json.json
import io.ktor.client.plugins.contentnegotiation.ContentNegotiation
import io.ktor.websocket.DefaultClientWebSocketSession
import io.ktor.websocket.Frame
import io.ktor.websocket.readText
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.flow
import kotlinx.serialization.Serializable
import kotlinx.serialization.encodeToString
import kotlinx.serialization.decodeFromString
import kotlinx.serialization.json.Json
import java.net.DatagramPacket
import java.net.DatagramSocket
import java.net.InetAddress
import java.net.InetSocketAddress

@Serializable data class LobbyJoinRequest(val platform: String)
@Serializable data class LobbyJoinResponse(val lobbyId: String, val playerId: String, val status: String)
@Serializable data class UdpJoinHandshake(val protocolVersion: Int = 1, val type: String = "join", val matchId: String, val joinTicket: String)
data class UdpEndpoint(val host: String, val port: Int, val matchId: String, val joinTicket: String)

/** Shared Kotlin client transport. Supply a short-lived token from trusted auth.
 * The JSON UDP handshake is development-only until encrypted transport and
 * server-side join-ticket validation are deployed. */
class CrossPlayLobbyClient(
    private val httpsBaseUrl: String,
    private val websocketBaseUrl: String,
    private val accessToken: String,
    private val platform: String = "android",
    private val http: HttpClient = HttpClient(CIO) {
        install(WebSockets)
        install(ContentNegotiation) { json(Json { ignoreUnknownKeys = true }) }
    }
) {
    init {
        require(platform in setOf("android", "xbox", "ps5"))
        require(accessToken.isNotBlank())
        require(httpsBaseUrl.startsWith("https://") || httpsBaseUrl.startsWith("http://localhost"))
        require(websocketBaseUrl.startsWith("wss://") || websocketBaseUrl.startsWith("ws://localhost"))
    }

    suspend fun joinLobby(lobbyId: String): LobbyJoinResponse {
        require(lobbyId.matches(Regex("[A-Za-z0-9_-]{3,64}")))
        val response = http.post("$httpsBaseUrl/api/v1/lobbies/$lobbyId/join") {
            header(HttpHeaders.Authorization, "Bearer $accessToken")
            contentType(ContentType.Application.Json)
            setBody(LobbyJoinRequest(platform))
        }
        if (response.status.value !in 200..299) error("Lobby join failed: HTTP ${response.status.value}")
        return Json.decodeFromString(response.bodyAsText())
    }

    suspend fun openLobbySocket(lobbyId: String): DefaultClientWebSocketSession {
        require(lobbyId.matches(Regex("[A-Za-z0-9_-]{3,64}")))
        return http.webSocketSession {
            url("$websocketBaseUrl/ws/lobbies/$lobbyId")
            header(HttpHeaders.Authorization, "Bearer $accessToken")
        }
    }

    fun lobbyEvents(session: DefaultClientWebSocketSession): Flow<String> = flow {
        for (frame in session.incoming) if (frame is Frame.Text) emit(frame.readText())
    }

    /** Development-only UDP handshake. Do not use on public networks before DTLS or equivalent. */
    fun sendUdpJoin(endpoint: UdpEndpoint, timeoutMs: Int = 5_000) {
        require(endpoint.port in 1..65535)
        require(endpoint.host.isNotBlank() && endpoint.matchId.isNotBlank() && endpoint.joinTicket.isNotBlank())
        val payload = Json.encodeToString(UdpJoinHandshake.serializer(), UdpJoinHandshake(matchId = endpoint.matchId, joinTicket = endpoint.joinTicket)).toByteArray(Charsets.UTF_8)
        require(payload.size <= 1200) { "UDP handshake exceeds conservative datagram limit" }
        DatagramSocket().use { socket ->
            socket.soTimeout = timeoutMs
            val address = InetAddress.getByName(endpoint.host)
            socket.connect(address, endpoint.port)
            socket.send(DatagramPacket(payload, payload.size, InetSocketAddress(address, endpoint.port)))
        }
    }

    fun close() { http.close() }
}
