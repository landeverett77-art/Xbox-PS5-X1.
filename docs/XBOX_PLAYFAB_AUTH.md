# Xbox One sign-in: XUser, PlayFab, and Party

## Scope

This integration is an optional Xbox GDK-only native adapter. It must not be compiled into
the Android/Flutter target or treated as a portable Xbox Live login implementation.
The current console profile is descriptive; this document records the next integration
boundary and does not claim that Xbox authentication is already connected.

## Preferred GDK path

For titles using PlayFab Services, Microsoft's current recommended route is:

1. Sign in the player with `XUserAddAsync` and retain the resulting `XUserHandle`.
2. Call `PFAuthenticationLoginWithXUserAsync` from the PlayFab Services C SDK,
   passing that `XUserHandle` and the title's deliberate `createAccount` policy.
3. Retrieve the resulting `PFEntityHandle` from the asynchronous result.
4. With the PlayFab Unified SDK (v2) Party library, call
   `PartyManager::CreateLocalUser(entityHandle, &localUser)`.

This avoids manually transporting an Xbox token through the application. Use the
PlayFab Party Xbox Live Helper Library instead when Party is the only PlayFab service
and Xbox services are the only authentication provider.

## Explicit XSTS + PlayFab Client API fallback

Use this only when the preferred `PFAuthenticationLoginWithXUserAsync` route is not
available in the authorized GDK/PlayFab SDK configuration:

1. Use the active `XUserHandle` with
   `XUserGetTokenAndSignatureUtf16Async` for method `POST` and the Xbox/PlayFab
   relying-party URI `https://playfabapi.com/`.
2. Complete the async operation and retrieve its result using
   `XUserGetTokenAndSignatureUtf16ResultSize` and
   `XUserGetTokenAndSignatureUtf16Result`. Treat the returned XSTS token as opaque.
3. Send the token as the `XboxToken` field in a
   `POST https://<TitleId>.playfabapi.com/Client/LoginWithXbox` request.
   Include `TitleId` and the explicit `CreateAccount` policy in the JSON body.
   The PlayFab REST reference documents this login endpoint as requiring no request
   authentication header; do not confuse the Xbox token in the request body with a
   PlayFab Entity Token.
4. Parse the successful PlayFab response and retain the `EntityToken`,
   `Entity.Id`, `Entity.Type`, and token expiration metadata needed by the selected
   Party SDK version.
5. For standalone Party SDK v1, use the
   `PartyManager::CreateLocalUser(entityId, entityToken, &localUser)` overload.
   For PlayFab Unified SDK v2 (including the GDK Party library), use the
   `PFEntityHandle` overload instead.

The sample call shape supplied in the implementation discussion is only the token
request kickoff. Production code must check its HRESULT, complete the async block,
retrieve and validate the result, perform the HTTPS PlayFab login, parse errors, and
release all async/result resources. The target URI passed to the Xbox token API and
the title-specific PlayFab REST endpoint serve different purposes; keep the trailing
slash on the relying-party URI exactly as documented.

## Token lifecycle and security

- Never log, persist, cache in app storage, commit, or display Xbox XSTS tokens,
  PlayFab Entity Tokens, session tickets, or raw authorization headers.
- Keep the Xbox token only long enough to make the PlayFab login request. The Xbox
  runtime manages its own token cache.
- Keep the PlayFab Entity Token in protected process memory only as required by the
  Party SDK. Track its expiration and refresh by repeating PlayFab login; update the
  existing Party local user with `PartyLocalUser::UpdateEntityToken` when applicable.
  Microsoft recommends refreshing around halfway through the token validity period.
- Never place a PlayFab title secret or player secret in the client application.
- Make account creation a deliberate product setting; do not silently choose it in a
  generic auth adapter.
- Redact token-bearing request/response bodies and headers from diagnostics.

## Build boundary

The Xbox adapter may include `XUser.h`, PlayFab Services C headers, and the matching
Party headers only in the licensed Xbox GDK build. Keep it behind an explicit build
option and vendor SDK configuration. Android NDK, Windows desktop Flutter, and the
portable CMake test target must not include or link Xbox GDK libraries.

## Current implementation status

- Xbox One capability profile: metadata only; no live XUser sign-in.
- PlayFab login: design documented; no network request or credentials are implemented.
- Party local user: design documented; no Party runtime is initialized.
- GDK SDK, title configuration, relying-party setup, and Xbox hardware validation:
  not present in this repository checkout.

## Microsoft references

- [GDK player sign-in with PlayFab](https://learn.microsoft.com/en-us/gaming/gdk/docs/services/playfab-integration/gdk-playfab-player-sign-in-steps?view=gdk-2604)
- [XUserGetTokenAndSignatureUtf16Async](https://learn.microsoft.com/en-us/gaming/gdk/docs/reference/system/xuser/functions/xusergettokenandsignatureutf16async?view=gdk-2604)
- [PlayFab Client LoginWithXbox REST API](https://learn.microsoft.com/en-us/rest/api/playfab/client/authentication/login-with-xbox?view=playfab-rest)
- [PartyManager::CreateLocalUser](https://learn.microsoft.com/en-us/xbox/playfab/multiplayer/networking/reference/classes/partymanager/methods/partymanager_createlocaluser)
- [PartyLocalUser::UpdateEntityToken](https://learn.microsoft.com/en-us/xbox/playfab/multiplayer/networking/reference/classes/partylocaluser/methods/partylocaluser_updateentitytoken)
