# Unified Game Library

## Scope

The Flutter dashboard owns the cross-storefront library experience. Platform-specific
adapters discover installed games and storage locations; the shared model does not
assume every storefront exposes the same metadata or launch mechanism.

### Initial integration boundaries

- **Steam local discovery:** read Steam's `libraryfolders.vdf` and app manifests.
  The initial VDF parser in `lib/library/steam_vdf_parser.dart` is read-only.
- **Steam network integration:** SteamKit is an optional .NET sidecar/integration
  for Steam network protocol operations. It is not a local filesystem scanner and
  is not required for the Flutter app to start.
- **Xbox / Microsoft Store:** use supported Windows APIs and documented app
  discovery interfaces; do not scrape or modify protected package state.
- **Epic / GOG / Battle.net:** implement independent adapters, each with its own
  capability flags and supported metadata.
- **Linux / Bazzite:** use a separate filesystem and launcher adapter. Do not
  assume Windows registry or package APIs exist.

## SteamKit boundary

SteamKit is maintained by SteamRE and is licensed LGPL-2.1. The upstream project
currently documents .NET 10 as its runtime and SDK requirement. Keep it in a
separate, optional integration process/package with its license notices and
corresponding source/relinking obligations preserved when distributing it.

The SteamKit adapter may provide authenticated Steam network operations and
network-backed metadata where the user explicitly connects an account. It must
not collect Steam credentials in Flutter, persist passwords, bypass Steam Guard,
or imply that protocol access grants access to private account data. Prefer
Steam's supported authentication flows and least-privilege operations.

Local installation discovery must continue to work without signing into Steam.
Never treat SteamKit as a replacement for VDF parsing, appmanifest inspection,
or filesystem validation.

## Safety invariants

1. Discovery is read-only.
2. Moving, deleting, repairing, or backing up files requires a preview and
   explicit confirmation.
3. Before changing Steam configuration, create a timestamped backup and verify
   the target file can be parsed.
4. Use same-volume temporary files and atomic replacement where supported.
5. Never delete an app manifest, Workshop directory, shader cache, or mod folder
   as an automatic cleanup action.
6. Report unsupported or inaccessible libraries instead of silently skipping them.

## Current implementation status

- Shared storefront and game models: implemented.
- Defensive read-only VDF parser for legacy and modern library-folder formats: implemented.
- Parser unit tests: added; not yet executed in this environment.
- Filesystem discovery, appmanifest parsing, SteamKit sidecar, migration, backup,
  and non-Steam storefront adapters: planned, not yet implemented.
