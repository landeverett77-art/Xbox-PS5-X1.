# Single-owner device security

## Security authority

This application uses a **single configured owner entity** as the root of trust.
There is no self-service owner transfer, multi-owner election, or device-created
ownership. The owner identity is configured by the deployment and anchored by
an Ed25519 public key held outside the application repository. The matching
private key must remain offline or in a protected signing device and must never
be shipped in Flutter, Android assets, environment examples, or source control.

The owner may authorize multiple devices. A device is not an owner: it receives
only the permissions explicitly included in an owner-signed grant. Device
profiles (Android/Ahlo2, Windows handheld, desktop, etc.) describe capability
and do not establish ownership.

## Device validation protocol

The backend security core in
backend/orchestrator/src/main/kotlin/com/example/crossplay/OwnerDeviceSecurity.kt
provides Ed25519 verification for:

1. Owner-signed device grants, bound to the configured owner entity, device ID,
   device public key, device profile, permission set, issue time, and expiry.
2. Device-signed requests, bound to HTTP method, path/query, timestamp, random
   nonce, and SHA-256 body digest.
3. Public-key fingerprints for stable device registration and audit display.

The grant and request formats are versioned and canonicalized before signature
verification. The verifier rejects altered claims, wrong-owner grants, invalid
keys, expired grants, malformed identifiers, and stale/future request timestamps.

## Device lock and backend endpoints

The Ktor backend now exposes an owner-controlled device allowlist backed by Redis:

- `POST /api/v1/owner/devices/enroll` accepts an owner-signed grant and stores it only after signature, owner ID, expiry, and revocation-time checks.
- `POST /api/v1/owner/devices/revoke` requires an owner-signed `revoke-device` action and consumes its nonce with Redis `SET NX EX` before revoking the device.
- `GET /api/v1/owner/devices/{deviceId}/lock` reports locked unless a valid, unexpired grant exists and the device is not revoked.

Configure `OWNER_ENTITY_ID` and `OWNER_PUBLIC_KEY_ED25519` in the backend runtime. The owner private key is never configured on the server. If either trust-anchor setting is absent, enrollment, revocation and lock status fail closed. Re-enrollment after revocation requires a newly issued grant whose issue time is later than the recorded revocation time.

This is the device enrollment/lock registry, not yet universal route enforcement: no proprietary feature routes currently consume this decision as middleware. Existing player lobby routes remain separate and are not locked behind the owner device allowlist.

## Remaining production requirements

The verifier and Redis-backed registry are a security foundation, not a complete
deployed authorization service. Before enabling owner-only operations, integrate all of
the following:

- Persist device grants in the backend registry (Redis or a durable database),
  keyed by owner entity and device ID.
- Check grant expiry, permission scope, and revocation on every protected call.
- Consume each request nonce atomically with a short TTL (Redis SET NX EX);
  signature verification alone does not prevent replay.
- Require TLS for remote connections and loopback binding plus OS access controls
  for local sidecars.
- Rate-limit enrollment and failed proof attempts; audit owner actions without
  logging request signatures, private keys, bearer tokens, or secrets.
- Use a separate, owner-signed revocation action. Revocation must take effect
  before a cached authorization can be reused.
- Keep the owner private key out of the app and server. Only its public key is
  configured on the server; signing occurs in a protected owner-controlled
  environment.
- Fail closed when the owner trust anchor, device registry, permission record,
  or replay store is unavailable.

## Authorization boundaries

- Owner-only: device enrollment/revocation, security policy changes, proprietary
  administration, and high-impact deployment controls.
- Device-scoped: explicitly granted application functions such as library read,
  device status, or approved management actions.
- Player/platform authentication: existing Xbox/PlayStation/Android player
  identity remains separate. A valid player JWT does not make a device an owner.
- Storefront entitlements: Steam/Xbox/other store ownership is verified through
  each platform's supported APIs. The proprietary owner grant must never be used
  to claim ownership of third-party games, bypass DRM, forge tickets, or evade
  platform access controls.

## OpenSteamTool reference boundary

OpenSteamTool is a Windows C++ tool that documents Steam unlock, ticket, process
injection, and DRM-bypass functionality. It is not an owner/device trust system.
No OpenSteamTool source or bypass mechanism is incorporated here. Its repository
uses GPL-3.0; do not copy or link its implementation into this proprietary
application without a separate legal and security review.

## Current status

- Ed25519 owner-grant and device-request signature verification: implemented.
- Unit tests for signature binding, owner mismatch, expiry, and request tampering: added.
- Persistent device registry, nonce replay store, enrollment/revocation endpoints,
  route-level authorization middleware, audit trail, and runtime key provisioning:
  not yet integrated or production-enabled.
- Existing player JWT/lobby authentication is unchanged.

Do not describe the application as fully owner-secured until the mandatory
integration requirements above are implemented and tested.
