# Game-server provider foundation

## Separation of concerns

Client identity and hosting are independent:

- `platform` is the authenticated service identity (for example `xbox`,
  `ps5`, or `android`).
- `deviceProfile` describes the UI/device (for example `rog_ally_x` or
  `psp`) and must not grant authentication privileges.
- `HostingProviderId` selects the backend hosting integration
  (`PLAYFAB_MPS` or `PTERODACTYL`).

The ROG Xbox Ally X uses the authorized Xbox sign-in path where applicable;
it is not a new Xbox console authentication platform. PSP is a PlayStation
handheld profile, not a hosting provider.

## Implemented foundation

- Typed allocation request, record, lifecycle state, and port models.
- `GameServerProvider` interface for asynchronous provider implementations.
- `AllocationStore` abstraction and Redis implementation.
- Redis `SET key value NX EX` makes reservation creation atomic across
  orchestrator instances. Retries return the existing reservation.
- Input validation for match IDs, build IDs, regions, player limits, and
  TCP/UDP port protocols.
- Unit tests for allocation request validation.

## Not implemented yet

No PlayFab or Pterodactyl provider implementation, provider credentials,
allocation HTTP endpoint, join-ticket issuer, authoritative game-server
process, or player admission protocol is included in this foundation.
A reservation record is not proof that a server has been allocated or is
ready. Those states must only be set after a provider response and server
readiness handshake are verified.

Redis is currently used by the lobby service. Production allocation storage
requires Redis persistence, high availability, access controls, and a
reconciliation policy. The one-day reservation TTL is configurable in
`RedisAllocationStore`; production retention should be aligned with match
lifecycle and cleanup policy.
