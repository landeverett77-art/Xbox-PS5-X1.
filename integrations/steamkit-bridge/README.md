# SteamKit Bridge

Optional .NET 10 sidecar boundary for Steam network integration.

## Current scope

- References the upstream SteamKit2 NuGet package (4.0.0).
- Exposes health and capability metadata.
- Does not authenticate, collect credentials, or mutate a Steam account.
- Does not scan local Steam folders; that remains the responsibility of the
  Flutter local-discovery adapter and VDF/appmanifest parsers.

## Run

```sh
dotnet restore
dotnet run
```

The bridge binds using ASP.NET Core's configured URLs. Keep it loopback-only
for local desktop integration until an authenticated, user-approved security
design is implemented.

## Next integration stage

Implement Steam's supported authentication flow, callback processing, and
narrow read-only metadata operations behind explicit user consent. Never store
passwords or Steam Guard codes. Add tests before enabling any account operation.

## Licensing

SteamKit is LGPL-2.1. Preserve upstream notices and provide the required
relinking/source materials for distributed builds that use it. Review the
license obligations for the final packaging model before release.
