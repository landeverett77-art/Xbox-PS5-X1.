# PlayStation Network integration research

This document separates online PlayStation Network (PSN) account services from the native PSP networking adapter. PSN account APIs are cloud services; PSP `sceNet` / `sceNetApctl` / `sceNetAdhoc` are console networking interfaces. They are different layers and must not be conflated.

## Reference projects

| Reference | Language / license | Capabilities and relevance | Integration boundary |
|---|---|---|---|
| [PSNAWP](https://github.com/isFakeAccount/psnawp) | Python; README states MIT. GitHub repository is a read-only mirror; active project moved to [Codeberg](https://codeberg.org/YoshikageKira/psnawp). | Unofficial PSN API wrapper for profiles, trophies, friends, presence, play time, groups, and store data. | Reference for endpoint behavior and data models only. It is reverse-engineered, has request-rate limits, and may expose account-affecting group/message operations. Do not bulk poll or silently send messages/change groups. |
| [psn-mcp](https://github.com/tmrp/psn-mcp) | TypeScript / Node.js; MIT. | MCP server for profile, friend presence, trophies, game library, play history, wishlist, and public store data. Store browsing does not require an account; personal account features do. | Best reference for a separated read-only PSN service facade and typed tool boundaries. Its documented auth flow uses NPSSO and OAuth; do not place NPSSO, refresh tokens, or access tokens in client source, logs, analytics, or repository secrets exposed to builds. |
| [PsnApiWrapperNet / PAWN](https://github.com/Ragowit/PsnApiWrapperNet) | C# / .NET; GPL-3.0. | Small trophy-data wrapper using an NPSSO token. | Historical .NET implementation reference. Any source reuse requires GPL-3.0 compliance; do not copy into differently licensed modules without a deliberate licensing decision. |
| [PPSSPP sceNet.cpp](https://github.com/hrydgard/ppsspp/blob/master/Core/HLE/sceNet.cpp) | C++; GPL-2.0-or-later. | Emulator implementation of PSP networking HLE, including initialization and infrastructure / Ad-Hoc network behavior. | Behavioral compatibility reference only. Do not link PPSSPP HLE code into the app. Emulator behavior is not proof of real PSP firmware behavior. |
| [PSPSDK](https://github.com/pspdev/pspsdk) | C / PSPDEV SDK. | Native PSP OS stubs and libraries, including Wi-Fi networking, threading, file I/O, GU/GUM, audio, and EBOOT/PRX build support. | Primary authority for native PSP application code. Use documented SDK APIs and validate on hardware. |
| [GitHub PSP development topic](https://github.com/topics/psp-development) | Discovery index | Finds additional PSP development repositories and tools. | Discovery only; inspect each project's maintenance, source provenance, and license before adopting anything. |

## Approved integration scope: sign-in entry point only

The PlayStation dashboard is limited to opening the official Sony sign-in experience for the user’s existing account. It must not retrieve or display profile details, games/software library, trophies, friends, presence, play history, wishlist, store data, or other PSN account information. Those features are out of scope unless the user explicitly requests them later.

The Android client hands off to the official PlayStation website in the system browser. The app must never render a credential form, embed Sony sign-in in an app-controlled WebView, scrape login pages, request an NPSSO value, or collect passwords, passkeys, or verification codes. Returning from the browser is not proof of authentication and must not change the app to a “connected” state.

Sony’s PSN OAuth integration documentation is available only to approved partners. A real app-linked OAuth session therefore remains unavailable until the owner obtains Sony-approved client credentials and redirect configuration. Do not substitute undocumented first-party mobile-client credentials or reverse-engineered cookie flows.

Separate native PSP branch:
PSP EBOOT -> PSPSDK sceNet / sceNetApctl / sceNetAdhoc
          -> PSP network stack / local network

Native PSP networking remains separate from the PlayStation account sign-in entry point.

## Security and reliability requirements

1. Treat NPSSO as a long-lived bearer credential. Never request that the user paste it into chat, commit it, package it in an APK/EBOOT, or write it to logs.
2. Authenticate through an isolated, user-controlled browser flow or a secure backend flow. Keep tokens server-side in an encrypted secret store with least-privilege access and owner-only permissions.
3. Prefer public, unauthenticated store catalog queries where possible. Require explicit account linking before retrieving personal profile, friend, trophy, library, play-history, or wishlist data.
4. Default to read-only operations. Any future social write action (message, group rename, join/leave, friend/block changes) requires a separate feature scope, clear preview, and explicit confirmation.
5. Respect PSN privacy settings. Do not attempt to bypass hidden presence, private profiles, blocked users, or account restrictions.
6. Apply bounded concurrency, caching, exponential backoff for transient failures, and immediate stop on HTTP 429. Avoid bulk collection and high-frequency polling.
7. Treat unofficial endpoints and persisted GraphQL query hashes as unstable. Surface authentication expiry, privacy denial, throttling, schema drift, and service outages as distinct user-visible states.
8. Store only the minimum data needed for the dashboard; provide disconnect and local-data-clear flows. Do not retain friends' or other players' data longer than necessary.
9. Never claim Sony endorsement. These projects explicitly describe themselves as unofficial / reverse-engineered wrappers and may be affected by Sony API changes or account enforcement.

## Dashboard behavior

- Show the selected PlayStation console generation and a single sign-in entry point.
- Display a neutral “Sign-in takes place on Sony’s website; app link status is not verified” notice.
- Do not show profile, games/software, trophies, friends, presence, activity, library, wishlist, or store sections.
- Do not persist Sony credentials or claim that a browser session is linked to this dashboard.

## Source and validation notes

- PSNAWP's GitHub README states the project moved to Codeberg and that GitHub is now a read-only mirror. Its README identifies MIT licensing and warns that it is unofficial and rate-limited.
- psn-mcp declares MIT and documents that it uses unofficial Sony mobile/web API endpoints. Its read-only PSN data tools are distinct from the login setup tools.
- PAWN declares GPL-3.0.
- PPSSPP is GPL-2.0-or-later; use it for behavior study, not source incorporation without a compatible licensing review.
- PSPSDK describes itself as the native PSP software SDK and provides the documented application libraries and build system.

The Android browser handoff is a sign-in entry point only; it does not create an authenticated app session. No Sony credentials are stored, no PSN account data is queried, and no Sony-approved OAuth client has been provisioned or validated for this application.


## PSP device-pairing backend status

The Ktor orchestrator has an experimental Redis-backed PSP pairing bootstrap at `POST /device/code` and `GET /device/poll`. It generates a high-entropy device code, stores only its SHA-256 digest, and applies Redis TTLs to the pairing and short user-code mapping. The endpoints fail closed unless `PUBLIC_VERIFY_URL` is configured with HTTPS.

This bootstrap is not a completed Sony sign-in integration. The browser user-code resolution/confirmation route, OAuth state and PKCE persistence, Sony authorization callback, partner token exchange, JWKS validation, and one-time PSP session-token claim are not yet connected. The current poll endpoint can report pending or expiry only. The PSP sample's plain-HTTP transport is development-only and must not be used with real device codes or session tokens. A production PSP client must use certificate-validated HTTPS and avoid logging device codes.

The orchestrator's lobby and owner-device security routes remain separate. Sony account linking remains login-only; do not query or expose PSN profile, games, trophies, friends, presence, play history, wishlist, or store data.
