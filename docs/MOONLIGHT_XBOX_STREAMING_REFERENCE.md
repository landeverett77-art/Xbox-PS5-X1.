# Moonlight Xbox streaming reference

## Research target

- Upstream: [TheElixZammuto/moonlight-xbox](https://github.com/TheElixZammuto/moonlight-xbox)
- Purpose: Moonlight client port for Xbox One and Xbox Series X|S, streaming games from a compatible host such as Sunshine.
- Upstream default branch: `master`
- Inspected upstream revision: `353ebdde73df2c4067a5d118fdc611ff8dac155d`
- Upstream release observed: `1.19.0`
- License declared by the repository: GPL-3.0. Check each submodule and bundled dependency separately before any reuse or redistribution.

This document records architectural research only. It does not copy or vendor upstream code, and it does not claim that streaming is implemented in this project.

## What the upstream client demonstrates

The repository is a native C++ / UWP application built around WinUI/XAML, Direct3D, FFmpeg, GameStream protocol code, and Xbox platform APIs. Its documented working areas include host discovery, pairing, application-list retrieval, video/audio streaming, controller input, rumble, battery reporting, virtual keyboard, graceful disconnect, host configuration, saved hosts, and HDR.

Useful upstream areas to study:

- `Streaming/FFmpegDecoder.*`: software/hardware video decode integration.
- `Streaming/PyroWaveDecoder.*` and `Streaming/PyroWave/*`: specialized low-latency decoder and packet framing path.
- `Streaming/FrameQueue.*`, `FrameCadence.*`, and `Pacer.*`: frame buffering, cadence, and pacing.
- `Streaming/VideoRenderer.*`: Direct3D video presentation.
- `Streaming/AudioPlayer.*`: audio output and buffering.
- `Streaming/StatsRenderer.*` and `LogRenderer.*`: runtime telemetry and diagnostics.
- `State/GamepadState.h`: controller state and input mapping.
- `libgamestream/*`: host discovery, pairing, HTTP and GameStream protocol handling.
- `Pages/StreamPage.xaml*`: streaming controls and user interaction.

## Recent upstream capability notes

The upstream `1.19.0` release notes describe PyroWave support on Xbox Series S/X, IPv6 support, improved host discovery, reconnect stability, surround-audio stability, and an Xbox One 4K crash fix. PyroWave is documented as wired-only and capable of very high throughput under suitable host, client, and network conditions. Those figures are upstream claims and must not be treated as performance guarantees for this project or other hardware.

The upstream FAQ recommends gigabit Ethernet where possible, a wired host, and using its stream performance graphs to diagnose network quality. It also notes platform-specific constraints such as UWP apps not being able to use VRR.

## Fit with Xbox-PS5-X1.

Potentially reusable *design ideas*:

1. Keep host discovery/pairing separate from the active streaming session.
2. Model stream lifecycle explicitly: discovered, paired, ready, connecting, streaming, reconnecting, stopping, and failed.
3. Track network and decode telemetry separately: received FPS, decoded FPS, rendered FPS, bitrate, jitter, packet loss, decode time, queue depth, and audio glitches.
4. Use bounded frame queues and an explicit pacing policy; measure latency rather than assuming that a higher bitrate is always better.
5. Keep controller mapping and stream input transport behind platform adapters.
6. Treat codec/decoder selection as capability negotiation, not a hard-coded global setting.
7. Keep graceful disconnect, decoder reset, and reconnect recovery as first-class workflows.

These are reference patterns only. The current Flutter dashboard and cross-play orchestrator do not yet contain a Moonlight-compatible streaming client.

## Important platform boundary

This upstream implementation is an Xbox UWP application. It depends on Xbox/Windows APIs, WinUI/XAML, Direct3D, an Xbox-oriented build environment, and an x64 UWP dependency triplet. It is **not** a portable Flutter package, Android library, PS5 SDK adapter, or cross-platform server component.

Do not try to compile the complete UWP application into the existing Android client or the Ktor orchestrator. A future cross-platform streaming feature would need a separate transport/codec abstraction and distinct platform backends, each built and tested against its authorized SDK and device capabilities.

The Xbox-specific Direct3D/PyroWave renderer cannot be assumed to work on PS5, Android, or the portable C++ engine. A Vulkan/Android path and a Sony-authorized PS5 path would be separate engineering work.

## Licensing and dependency audit

The repository declares GPL-3.0. Before copying, linking, statically/dynamically integrating, or distributing any code, obtain a project-level license review. The repository also uses Git submodules including moonlight-common-c, vcpkg, DirectXTK, Dear ImGui, PyroWave, and a Tracy fork; inspect the exact pinned revisions and each component's license and notices independently.

Do not import the upstream repository wholesale into this project. Prefer a clean-room adapter based on documented protocols and independently licensed components unless the project explicitly chooses and can comply with the resulting license obligations.

## Build and verification boundary

Upstream build instructions require Windows 10, Visual Studio 2022, the WinUI application workload, Windows 10 SDK 10.0.19041.0, UWP C++ toolsets, recursive submodules, and vcpkg dependencies. The upstream setup script and Visual Studio solution are not a substitute for this repository's Flutter/CMake build.

No upstream clone, local build, Xbox hardware test, Sunshine pairing test, or streaming benchmark was performed in this environment. This project has not gained a working streaming feature from this research entry.

## Sources

- [Upstream repository and README](https://github.com/TheElixZammuto/moonlight-xbox)
- [Upstream releases](https://github.com/TheElixZammuto/moonlight-xbox/releases)
- [Upstream FAQ](https://github.com/TheElixZammuto/moonlight-xbox/blob/master/FAQ.md)
- [Moonlight project](https://moonlight-stream.org/)
- [Sunshine host](https://github.com/LizardByte/Sunshine)
