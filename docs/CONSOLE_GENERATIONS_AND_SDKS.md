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

## Optional upstream compatibility and graphics references

These integrations are companion/reference modules. They do not change the first-class console profiles above and do not imply a live device connection.

### Xbox Ally FSR Upscaling and Linux handheld reference

- Target handheld: standard **ROG Xbox Ally (2025), model RC73YA**, not the Xbox Ally X.
- ASUS lists the standard model with AMD Ryzen Z2 A, integrated Radeon graphics, Windows 11 Home, 16GB LPDDR5-6400 and a 512GB PCIe 4.0 M.2 2280 SSD. See [ASUS Canada specifications](https://rog.asus.com/ca-en/gaming-handhelds/rog-ally/rog-xbox-ally-2025/spec/).
- AMD identifies Ryzen Z2 A as an RDNA 2 APU and lists the Z2 A among processors supported by the lightweight INT8 model for AMD FSR Upscaling 4.1.2. See [AMD FSR technology requirements](https://www.amd.com/en/products/graphics/technologies/fidelityfx/super-resolution.html) and [AMD Ryzen Z-series specifications](https://www.amd.com/en/products/processors/handhelds/ryzen-z-series.html).
- For the stock Windows 11 handheld, prefer the supported AMD driver/software and game-integration path. Do not imply FSR is a universal system-wide switch; game support and performance vary.
- Related upstream: [aby11364/fsr4-linux-handheld](https://github.com/aby11364/fsr4-linux-handheld), release v1.0.0. It is a Linux OptiScaler/Proton installer, not a Windows installer. Its documented test configuration is the **ROG Xbox Ally X** with Bazzite 44 and GE-Proton 11. That does not establish support for the standard RC73YA model or its stock Windows installation.
- If the standard Ally is later configured with Linux, validate the exact model, distribution, drivers and game workflow before marking the Linux script supported. Never run its Linux scripts on Windows.
- The upstream DLL-injection workflow may conflict with anti-cheat and lead to enforcement action. Avoid protected online games.
- This Android app only records the target hardware and links to guidance; it does not install drivers, modify games, inject DLLs or tune the handheld. Do not bundle upstream binaries. Review each third-party component license before redistribution.

### ROG Xbox Ally Steam Input theme

- Upstream: [wartorias/rog-xbox-ally-steam-input](https://github.com/wartorias/rog-xbox-ally-steam-input), a CSS Loader theme for Steam UI presentation.
- Specifically targets the standard ROG Xbox Ally RC73YA. The maintainer documents testing on Bazzite Deck 45.20261221, InputPlumber 0.86.1, OpenGamepadUI 0.46.1, with the virtual target set to `deck-uhid` and a Bluetooth DualSense.
- Changes Steam's layout-editor device illustration, the rear-button visual slots (M2/M1 in place of the four Steam Deck paddle slots), and navigation prompt glyph presentation so PlayStation prompts can remain visible when using a DualSense.
- This is CSS/UI theming only. It does not set InputPlumber emulation, remap physical buttons, change game-level prompts, restore HHD, or change hardware shortcuts. Steam must already identify the integrated controller as ROG Xbox Ally for the theme selector to apply.
- Documented install requires Decky Loader and CSS Loader on the Bazzite setup; disable overlapping Handheld Controller Glyphs theme rules. Do not represent this as a Windows controller driver or a fix for hardware input.
- The repository states it adapts Handheld Controller Glyphs v2.1 by victor-borges under MIT. Preserve original attribution/license notices for reused assets or code. Validate current Steam CSS selectors after Steam updates.

### Ally-Fix — SteamOS handheld fixes reference

- Upstream: [lonsdaleite/Ally-Fix](https://github.com/lonsdaleite/Ally-Fix), a Decky Loader plugin for the ROG Xbox Ally X on SteamOS.
- The README lists CPU boost/frequency-cap management, fan-curve recovery, gyro orientation correction, Steam gamepad capability/rear-button layout correction, grip-motor vibration control, and optional enhanced vibration/rumble handling.
- The project's verified device is the ROG Xbox Ally X (board RC73XA) running SteamOS/kernel 6.16. The author says the standard ROG Xbox Ally (RC73YA) is expected to share relevant drivers and InputPlumber configuration, but explicitly says it has not been tested.
- These operations depend on SteamOS-specific components and privileged interfaces, including Decky, InputPlumber, sysfs, HID-BPF, Steam service drop-ins and an LD_PRELOAD shim. They are not compatible with the standard Ally's stock Windows 11 installation.
- Treat this repository as a feature/troubleshooting reference only. Do not run its installer on Windows or transplant kernel/controller modifications into this Android app. Any future platform-specific implementation needs model/OS detection, explicit opt-in, safe rollback and device validation.
- Repository license: MIT. Preserve notices for any substantial code reuse and review all bundled/prebuilt components and their licenses separately.

### TrinityXSX

- Upstream: [grzegorz2047/TrinityXSX](https://github.com/grzegorz2047/TrinityXSX), release v0.3.1 (2026-12-31).
- Purpose: experimental PS5 homebrew compatibility runtime for selected Xbox Series X|S GDK software.
- The upstream stack is Prospero/PS5-specific and includes XCL, vkd3d-proton, DXVK, Wine and related components.
- This is not an Android emulator, not an Xbox-console runtime, and not the application's Original Xbox/xemu integration. Compatibility remains experimental and title-dependent.
- Keep TrinityXSX isolated from PSN authentication, PSBox cloud gaming, PSP integration and Original Xbox emulation. Do not bundle PS5 system software, proprietary SDKs or upstream binary packages.
- Review licenses for every dependency before redistribution. The repository-level MIT license does not supersede third-party licenses, including GPL-licensed components.

### Application implementation status

The dashboard exposes informational reference screens for both projects. The screens do not download, install, detect devices, invoke upstream runtimes, or claim compatibility testing. A future native companion workflow must be designed and tested on its actual supported Linux handheld or PS5 homebrew environment; it must not be represented as running inside Android.


### ROG Xbox Ally controller experience

- The dashboard's Ally Controller screen is a reference checklist for the standard RC73YA, not a hardware detection or configuration utility.
- It separates built-in controller identity, the two rear macro buttons (M1/M2), DualSense prompt glyph behavior, and OS-specific support boundaries.
- The wartorias/rog-xbox-ally-steam-input theme changes Steam UI presentation on its documented Bazzite setup. It does not map physical buttons or set game-level prompts.
- Do not install the Bazzite/SteamOS theme workflow or Ally-Fix plugin on the stock Windows 11 installation. Keep Windows and Linux guidance explicitly separated.
- The checklist recommends reversible, one-change-at-a-time configuration and does not claim that any controller is currently connected.
