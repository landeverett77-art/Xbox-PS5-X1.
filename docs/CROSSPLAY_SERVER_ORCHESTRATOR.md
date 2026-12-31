# Cross-platform dedicated-server orchestrator (Kotlin + Ktor)

## Purpose and placement

The proposed backend is a headless Kotlin service/CLI that coordinates match
creation for Xbox and PlayStation clients and allocates one PlayFab Multiplayer
Server (MPS) session for the whole party.

This is a backend service, not Android application code. It belongs beside the
future server deployment component and must never ship inside the Flutter client.
A standalone JVM JAR is the first practical deployment target; GraalVM native
image can be evaluated later after Ktor, serialization, TLS, and runtime
reflection requirements are verified.

## Correct PlayFab allocation endpoint

The REST route is:

```http
POST https://<TitleId>.playfabapi.com/MultiplayerServer/RequestMultiplayerServer
X-EntityToken: <entity-session-token>
Content-Type: application/json
```

The endpoint requires an Entity Session Token obtained through the PlayFab
Entity GetEntityToken flow. The request requires `PreferredRegions` and a
GUID `SessionId`, and accepts either a `BuildId` or build-alias parameters.
Optional fields include `InitialPlayers`, `SessionCookie`, and `CustomTags`.

A successful response includes the allocated session's public IPv4 address,
region, and port mappings. Select the configured game port by its name and
protocol; do not assume the first returned port is UDP. Only return the
client-connectable public address and matching public port to clients.

## Trusted service boundary

- Keep the title EntityToken and any title secret exclusively on the backend.
  Never return them to either console, include them in a connection response,
  log them, or store them in client-visible session state.
- Prefer a title-level entity token for a trusted matchmaking/orchestration
  service. Player-token allocation is a separate opt-in model that requires
  the title's client-allocation setting; do not enable that merely to avoid
  building the backend.
- Store credentials in the deployment secret store or managed identity flow,
  and refresh EntityTokens before expiry.
- Authenticate Xbox and PSN players independently through their authorized
  platform/PlayFab identity flows. The orchestrator must verify that each
  participant is entitled to join the requested match.
- Do not trust a client-supplied PlayFab ID, platform account ID, region,
  server address, or match membership without validating it against the
  authenticated session.
- Return only the minimum join response: match/session ID, server address,
  selected UDP port, and a short-lived, single-use or bounded-use join ticket
  if the game protocol requires one. Never expose the EntityToken.

## One allocation shared by both platforms

1. Xbox and PlayStation clients authenticate and request to join the same
   orchestrated party/match.
2. The service authenticates each caller and creates a match record with a
   server-generated GUID `SessionId`.
3. Matchmaking chooses an ordered `PreferredRegions` list using client QoS
   measurements and policy, not an untrusted arbitrary region from one client.
4. The service makes one `RequestMultiplayerServer` call for that match, using
   a configured server `BuildId` (or build alias) and the same `SessionId`
   for retries of that logical allocation.
5. The service waits for/validates a usable allocation response and resolves the
   configured UDP port mapping.
6. It stores the allocation against the match record and returns the same
   connection details to every authorized participant. A second player joining
   the match must receive the existing allocation; it must not trigger another
   allocation.
7. The dedicated game server validates each connecting player and join ticket,
   enforces the match roster, and reports lifecycle/player events to the
   orchestrator.
8. On match completion, the service requests termination using the matching
   PlayFab MPS lifecycle API and marks the allocation closed.

PlayFab documents that reusing the same SessionId for retries of the same
logical request helps prevent accidental duplicate allocations. The orchestrator
must also enforce its own atomic match-state transition/idempotency key so
simultaneous Xbox/PlayStation join requests cannot race into two allocations.

## Ktor implementation requirements

The first implementation should be a small Ktor server with:

- A typed request/response model for create-match, join-match, and match status.
- Ktor client JSON serialization and explicit request/response timeouts.
- A dedicated PlayFab MPS client that attaches `X-EntityToken` only to
  server-to-PlayFab requests.
- Strict response validation for `SessionId`, `State`, `IPV4Address`,
  `Region`, and the configured port name/protocol.
- A persistent match/allocation store with atomic create-or-join semantics;
  in-memory state is suitable only for local development.
- Authentication middleware, rate limits, per-player allocation limits,
  request idempotency, audit events with secrets redacted, and health/readiness
  endpoints.
- Graceful shutdown and reconciliation of allocations left active after service
  restarts.

Do not treat a successful HTTP response as proof the game server is ready for
players unless the returned allocation state and the server's own readiness
handshake confirm it.

## Deployment relationship

The future `crossplay-server` container is the dedicated game-server build,
not automatically the Ktor orchestrator. Keep the roles distinct:

- **Ktor orchestrator:** authentication, matchmaking coordination, MPS
  allocation, match records, join responses, cleanup.
- **PlayFab MPS game-server build:** authoritative game simulation, player
  admission, gameplay networking, and server lifecycle callbacks.

The orchestrator can be deployed as a separate Azure Container Apps or other
managed service workload; the dedicated game-server image is deployed through
PlayFab Multiplayer Servers. Publishing the orchestrator container to ACR does
not itself create or deploy a PlayFab MPS build.

## Current repository status

This document records the architecture and API contract only. The current
repository does not yet contain a Ktor service, server Dockerfile, persistent
match store, PlayFab title configuration, MPS build, or live allocation
credentials. No servers were allocated and no client connection details were
generated.

## Official API references

- [Request Multiplayer Server REST API](https://learn.microsoft.com/en-us/rest/api/playfab/multiplayer/multiplayer-server/request-multiplayer-server)
- [Allocate game servers and connect clients](https://learn.microsoft.com/en-us/gaming/playfab/multiplayer/servers/allocating-game-servers-and-configuring-vs-debugging-tools)
- [Get Multiplayer Server Details REST API](https://learn.microsoft.com/en-us/rest/api/playfab/multiplayer/multiplayer-server/get-multiplayer-server-details)
- [PlayFab Multiplayer Server wrapper sample](https://learn.microsoft.com/en-us/gaming/playfab/multiplayer/servers/wrapper-sample)
