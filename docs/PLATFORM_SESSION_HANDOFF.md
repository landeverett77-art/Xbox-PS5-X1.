# Platform session and legacy-controller handoff

## Scope

The application has two account/session providers:

- PlayStation (Sony sign-in)
- Xbox (Microsoft/Xbox sign-in)

The PSP code is a supporting device/pairing module, not a third account provider. It may signal pairing completion, cancellation, expiry, or disconnect to the shared session coordinator, but it does not own a Sony or Microsoft identity.

## Ownership invariant

At most one authenticated platform session may own controller focus. The pre-existing legacy controller/input path is suspended while that session is active. On every terminal path, the provider's local resources are released first and legacy input is resumed afterward.

The native C++ engine is a separate application-lifecycle resource. Logging out of PlayStation or Xbox must not call `EngineBootstrap.shutdown()`, destroy the native engine, or discard the legacy controller object.

## Implemented coordinator

`lib/platform/platform_session_handoff.dart` provides:

- A single serialized transition queue, preventing overlapping login/logout callbacks from racing.
- Separate `playStation` and `xbox` session identities.
- A lease returned when a provider takes focus. Its `end()` operation is idempotent; stale leases cannot terminate a newer session.
- Common terminal reasons: logout, expiry, disconnect, cancellation, replacement, and app shutdown.
- Provider cleanup before legacy input restoration.
- Restoration even if provider cleanup fails.
- A retry path if restoring legacy input itself fails.
- Provider replacement without briefly resuming legacy input between providers.

The coordinator does not perform OAuth, persist tokens, or make platform API calls. Platform auth adapters must pass a cleanup callback that revokes their local session resources and stops their input/event source. Never pass raw credentials or tokens into the coordinator.

## Required adapter integration

1. Keep the existing legacy controller alive and implement `LegacyControllerPort` using its real pause/resume APIs.
2. After a provider has completed its authorized sign-in and is ready to own input, call `beginSession(provider: ..., closeSession: ...)` and retain the returned lease in that provider's session state.
3. On user logout, token/session expiry, provider disconnect, auth cancellation after ownership was acquired, or app-level session shutdown, call `lease.end(reason)`.
4. If the app receives a provider-wide terminal event without its lease, call `endCurrentSession(reason)`.
5. If legacy restoration reports an error, show a recoverable controller status and retry `restoreLegacyControl()`; do not start a second input stream while restoration is pending.

The PlayStation browser launch currently does not prove authentication or create a dashboard session. The Xbox console tile is currently descriptive metadata and does not perform Microsoft sign-in. Therefore, the coordinator is a tested integration seam, not a claim that either provider has a live OAuth/session implementation yet.

## PSP module boundary

The PSP pairing module remains a transport/device adapter. Pairing state and PSP connection lifetime must not be confused with the Sony or Microsoft identity session. A PSP disconnect may end an explicitly associated platform session, but it must not implicitly log out an unrelated provider.

## Tests

`test/platform/platform_session_handoff_test.dart` covers logout ordering, provider replacement, stale leases, duplicate terminal callbacks, provider-cleanup failure, and retry after legacy-resume failure.

The tests are committed but have not been executed in this environment. The repository branch also currently lacks a complete Android Gradle project configuration, so no Android build or device-level controller test is claimed.
