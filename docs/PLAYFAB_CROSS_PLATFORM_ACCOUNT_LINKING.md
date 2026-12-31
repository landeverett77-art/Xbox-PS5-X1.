# PlayFab Xbox and PlayStation account linking

## Scope and status

This is the design boundary for linking an Xbox-authenticated PlayFab player to a
PlayStation Network identity. The repository currently has no Android Gradle build
configuration, PlayFab Kotlin integration, platform credential adapters, or live
PlayFab requests. This document does not claim account linking is implemented.

Keep this feature behind platform-specific authentication adapters. A portable
Android/Flutter client must not fabricate Xbox XSTS credentials or PSN authorization
codes. Obtain those credentials only through the authorized platform SDK and title
configuration.

## Intended flow

1. Authenticate the player with Xbox using the approved Xbox GDK / PlayFab Services
   integration. Prefer `PFAuthenticationLoginWithXUserAsync` with an `XUserHandle`
   when using the PlayFab Unified SDK v2 path documented in
   [XBOX_PLAYFAB_AUTH.md](XBOX_PLAYFAB_AUTH.md).
2. Establish exactly one authenticated PlayFab player session. Record the returned
   PlayFab player identity for application state; do not print credentials.
3. On a PlayStation device, obtain a short-lived PSN authorization code and issuer
   context through the authorized Sony SDK flow. The redirect URI used to obtain
   that code must also be supplied to PlayFab.
4. While authenticated as the intended PlayFab player, call the Client
   `LinkPSNAccount` API with `AuthCode`, `RedirectUri`, optional `IssuerId`,
   and `ForceLink=false`.
5. Report success only after PlayFab confirms the link. On failure, preserve the
   existing Xbox session and surface a safe, actionable error. Do not silently create
   a second PlayFab account or retry with forced linking.

## Important corrections to the illustrative Kotlin snippet

- The PlayFab Client `LinkPSNAccount` request requires `RedirectUri`; the sample
  must include the exact redirect URI used in the PSN authorization request.
- The Client link endpoint requires the authenticated PlayFab session ticket in
  its `X-Authorization` header. Calling it after a successful Xbox login is what
  targets the same PlayFab player; do not call a Server API from the client.
- PlayFab's Java SDK uses callback-oriented generated API methods in its documented
  examples. Treat calls shaped like synchronous return values
  (`val loginResult = PlayFabClientAPI.LoginWithXbox(...)`) as pseudocode unless
  the exact SDK artifact/version has been inspected and its API verified. Wrap its
  callbacks in cancellable coroutine continuations, propagate API errors, and
  handle cancellation without leaking callbacks.
- `PlayFabSettings.TitleId` is shared SDK configuration. Set it once from trusted
  app configuration before concurrent requests; do not mutate a process-global
  TitleId per player/request.
- The dependency coordinate supplied in the implementation discussion is not
  verified by this repository. PlayFab's Java SDK repository currently warns that
  its Maven package is out of date and directs developers to build/copy the SDK
  source until its artifact publication is updated. Verify the exact artifact and
  version are resolvable before adding them to an Android module. The current
  checkout has no Gradle module build file to amend.

## Safe Kotlin request shape (illustrative)

```kotlin
val linkRequest = LinkPSNAccountRequest().apply {
    AuthCode = psnAuthorizationCode
    RedirectUri = psnRedirectUri
    IssuerId = psnIssuerId
    ForceLink = false
}

// Invoke PlayFabClientAPI.LinkPSNAccount using the callback signature
// from the exact Java SDK version in use. The SDK must already hold the
// authenticated Xbox player's PlayFab session ticket.
```

Do not use `println` or ordinary logs for PlayFab IDs together with credentials,
session tickets, authorization codes, tokens, or raw request/response bodies.
Never place a PlayFab title secret in the client.

## Failure and account-conflict handling

- `AccountAlreadyLinked` / `LinkedAccountAlreadyClaimed`: stop and require an
  explicit account-recovery or support flow. Do not set `ForceLink=true`.
- Invalid/expired PSN authorization code or issuer mismatch: obtain a fresh code
  from the correct Sony environment and matching redirect URI.
- Network, service, or title-configuration errors: preserve the existing login
  session and offer a retry only after diagnosing the transient/configuration issue.
- Treat account linking as an explicit player-authorized action and explain which
  identities will share progression before committing it.

## References

- [PlayFab Java SDK repository and packaging status](https://github.com/PlayFab/JavaSDK)
- [PlayFab Client Link PSN Account API](https://learn.microsoft.com/en-us/rest/api/playfab/client/account-management/link-psn-account?view=playfab-rest)
- [PlayFab Client Login With Xbox API](https://learn.microsoft.com/en-us/rest/api/playfab/client/authentication/login-with-xbox?view=playfab-rest)
- [PlayFab Xbox sign-in with XUser](https://learn.microsoft.com/en-us/xbox/playfab/sdks/unified-sdk/quickstart-core)
