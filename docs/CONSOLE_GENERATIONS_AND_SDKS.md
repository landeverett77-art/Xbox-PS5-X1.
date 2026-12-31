# Console generations and SDK boundaries

This document defines the platform profiles used by the application. A profile is descriptive metadata; it is not proof of a connected console, an installed SDK, or permission to access console storage or services.

## Supported first-class console profiles

| Profile | Hardware family | Development boundary |
|---|---|---|
| PlayStation 3 | Cell Broadband Engine (PowerPC PPU plus Synergistic Processing Elements) and NVIDIA RSX; separate XDR system-memory and GDDR3 graphics-memory pools | Sony's PS3 Cell SDK and its PPU/SPU toolchain are a distinct legacy environment. SPU code uses local store and explicit DMA. |
| PlayStation 4 | AMD Jaguar CPU family and GCN graphics; unified memory architecture | Requires the authorized PS4 SDK and platform-specific build/debug tooling. |
| PlayStation 5 | AMD Zen 2 CPU and RDNA 2 graphics; unified GDDR6 memory, custom SSD I/O and decompression hardware, Tempest audio | Requires the authorized Prospero SDK and supported Sony toolchain. It is not interchangeable with the PS3 Cell SDK. |
| Xbox One | AMD Jaguar CPU family and GCN graphics; generation-specific memory architecture including ESRAM on applicable models | Requires authorized Microsoft Xbox development access and the matching generation's tools. |

The PS5 Pro is represented separately in the native registry as an optional profile. Its GPU feature labels should remain provisional until verified against current Sony technical documentation; do not infer an exact RDNA generation solely from marketing-level descriptions.

## PSP is a separate device profile

PSP is not a fourth PlayStation console generation. Its Allegrex MIPS-based processor, Media Engine, graphics core, memory and storage model require a separate PSP profile and (for native homebrew) a PSP-specific toolchain such as PSPSDK. Licensed commercial PSP development used Sony's proprietary PSP SDK/tooling.

The PS3 ecosystem included PSP integration workflows such as supported Remote Play, second-screen use and content transfer. Model these as **PS3-host integration capabilities**, not as capabilities of the PSP acting as a host. The PSP profile describes PSP hardware and does not imply a PS3 connection.

PS5 does not provide native PSP integration. PS5 Remote Play and PlayStation Portal are separate modern remote-play experiences; they must not be presented as PSP compatibility.

## Keep toolchains and adapters isolated

- PS3 Cell/PPU/SPU code, PS4 platform code, PS5 Prospero code, PSP homebrew code and Xbox platform code belong in separate optional adapter/toolchain boundaries.
- The portable C++ core may define common metadata, scheduling interfaces, serialization and testable algorithms. It must not pretend that portable CMake, Android NDK or a desktop compiler can build proprietary console binaries.
- Vendor SDK adapters should only be enabled when the developer has the applicable authorized SDK, hardware access and toolchain. Keep proprietary SDK headers and libraries out of the default portable build.
- A detected or selected profile must never be reported as a live console connection. Device discovery, authentication, game enumeration, installation and remote play each need their own supported integration and permission checks.

## Browser automation is not a console driver

ChromeDriver/Selenium on Windows is a browser-automation/testing concern. It can be used to test a supported web dashboard or development portal, but it is not a PS3, PS4, PS5, PSP or Xbox hardware driver. Chromebook Windows driver injection and DISM driver injection into Windows installation media are also separate Windows administration workflows.

## Account and token safety

Do not request, store in source control, log, or expose PSN session cookies, NPSSO values, device setup passwords, voucher codes or two-factor authentication codes. Community PSN wrappers may depend on private or undocumented endpoints and can break; any account integration needs an explicit security review and must use a user-authorized authentication flow. Never promise official public API access where Sony has not provided it.

## Implementation status

The current application profiles and selector are informational UI and native metadata only. They do not connect to consoles, invoke vendor SDKs, enumerate a user's games, change console resource allocation, or perform transfers. Those capabilities require separately implemented and tested platform adapters.
