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

## Proposed application architecture

```text
Xbox-PS5-X1 shared dashboard
          |
  PlayStation platform UI
          |
  PSN service interface (typed, read-only by default)
          |
  backend service / adapter
          |
  unofficial PSN endpoint client
          |
  Sony PSN services

Separate native PSP branch:
PSP EBOOT -> PSPSDK sceNet / sceNetApctl / sceNetAdhoc
          -> PSP network stack / local network
```

The PSN service must not be called directly from the PSP controller/input adapter. Native PSP networking is for console connectivity; PSN account profile, trophy, library, wishlist and store queries belong in the shared PlayStation cloud-service layer.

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

## Suggested read-only dashboard scope

- PSN account link status (never display the credential itself).
- Public profile summary and account region when available.
- Trophy level and recent trophy activity.
- Per-game trophy progress and platinum completion.
- PS4 / PS5 play history when the account exposes it.
- Friend presence only when allowed by the account's privacy settings.
- Digital library and wishlist, clearly distinguished from disc ownership and subscription entitlements.
- Public PlayStation Store search, regional prices, and deals without requiring sign-in.

Do not represent an API-derived digital library as a complete inventory of physical discs, offline purchases, other accounts, or every entitlement. Label play-time and presence data with the source and last-updated time.

## Source and validation notes

- PSNAWP's GitHub README states the project moved to Codeberg and that GitHub is now a read-only mirror. Its README identifies MIT licensing and warns that it is unofficial and rate-limited.
- psn-mcp declares MIT and documents that it uses unofficial Sony mobile/web API endpoints. Its read-only PSN data tools are distinct from the login setup tools.
- PAWN declares GPL-3.0.
- PPSSPP is GPL-2.0-or-later; use it for behavior study, not source incorporation without a compatible licensing review.
- PSPSDK describes itself as the native PSP software SDK and provides the documented application libraries and build system.

This is a reference and architecture plan. It does not mean the PSN service has been implemented, credentials have been connected, or Sony API access has been validated in this application.
