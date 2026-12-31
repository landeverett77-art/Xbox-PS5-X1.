# Cross-play lobby and gameplay connection protocol

## Scope

One protocol is shared by Android, Xbox, and PS5. Lobby control uses HTTPS/WSS; gameplay uses UDP to the allocated dedicated server. The orchestrator is not the authoritative gameplay server.

## Identity and transport security

- Clients obtain a short-lived access token from a trusted authentication flow. Send it in the HTTP Authorization: Bearer header, including the WebSocket upgrade request. Never put tokens, PlayFab IDs, or platform account IDs in URLs.
- The service scaffold verifies HS256 signatures and requires sub/platform claims. Production must additionally enforce configured issuer, audience, key rotation, and token lifetime policies.
- HTTPS/WSS is mandatory outside local development. Raw UDP is not secure; production gameplay must use DTLS or a vetted encrypted game-networking protocol, with replay protection and per-session keys.
- Client-supplied identity is never authoritative. The backend derives identity from verified token claims.

## Join sequence

1. POST /api/v1/lobbies/{lobbyId}/join with bearer token and JSON { "platform": "android|xbox|ps5" }.
2. Backend verifies the token and requires the requested platform to match the signed platform claim.
3. Backend records membership and returns lobbyId/playerId/status.
4. Client opens /ws/lobbies/{lobbyId} with the same bearer token in the WebSocket upgrade Authorization header.
5. Server streams lobby events. The event stream is authoritative; reconnecting clients need a fresh roster snapshot in the next protocol revision.
6. A future authenticated allocation action returns matchId, public address, configured UDP port, protocol version, expiry, and short-lived join ticket. This action is not yet implemented.
7. Client sends the join ticket in the initial UDP handshake. The dedicated server validates signature, expiry, match ID, and roster membership before admitting the player.

## WebSocket event envelope

LobbyEvent fields: type, lobbyId, playerId, optional platform, optional members. Ignore unknown event types safely. Redis Pub/Sub events are ephemeral and are not replayed.

## UDP wire contract

The first client adapter sends a JSON handshake envelope containing protocolVersion, type, matchId, and joinTicket. This is a development transport only. Before public deployment, replace it with a versioned binary or compact envelope containing a monotonic sequence, nonce, authenticated payload, packet-size limits, replay defense, rate limits, and session-key rotation. Never send platform refresh tokens or PlayFab session tickets in gameplay packets.

## Redis state

- lobby:{id}:members is a Redis hash of verified player IDs to platform labels.
- lobby:{id}:events is a Redis Pub/Sub channel for cross-node event fan-out.
- Membership currently has a one-hour TTL. Production needs per-player presence/heartbeats, explicit leave, atomic capacity limits, durable match records, and restart reconciliation.
- Do not rely on a process-local map for multi-replica state.

## Local development

Set JWT_HS256_SECRET to a random value of at least 32 characters, then run docker compose up --build. The service exposes /health/live and /health/ready on port 8080. Tokens must be issued by a trusted test issuer with sub and platform claims. Never use the development signing key in production.

## Current limitations

The first scaffold does not issue tokens, integrate Xbox/PSN login, enforce issuer/audience, implement lobby capacity/ownership, persist match state, allocate PlayFab servers, issue or validate join tickets, or provide encrypted UDP. Console socket adapters and integration tests are still pending. Build and test the backend before deployment.
