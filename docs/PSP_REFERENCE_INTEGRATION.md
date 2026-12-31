# PSP upstream reference integration

This project uses the following public repositories as research and compatibility references. They are not vendored wholesale into the application.

| Reference | Intended use | Integration boundary |
|---|---|---|
| [PSP_IPL_SDK](https://github.com/mathieulh/PSP_IPL_SDK) | GPL-2.0 early-boot / IPL SDK research: boot startup, cache, NAND, Memory Stick, Syscon, Sysreg and KIRK components | Separate boot-chain research only. Never link into the user-mode dashboard or use for automatic NAND/flash/firmware writes. Any future source reuse requires GPL-2.0 compliance and component-level review. |
| [PSPSDK](https://github.com/pspdev/pspsdk) | Supported user-mode APIs, headers, import libraries, GU/GUM, controller, networking, storage, build system and samples | Primary SDK/toolchain for the native homebrew target. Link against the installed SDK; do not duplicate SDK source into this repository. |
| [uOFW](https://github.com/uofw/uofw) | Reverse-engineered firmware structures and system behavior | MIT-licensed research reference; it also contains BSD-licensed PSPSDK material. Preserve component-level notices if any source is ever reused. Firmware API docs are incomplete; treat undocumented behavior and hardware register details as provisional. |
| [uPSPD documentation](https://uofw.github.io/upspd/docs/) | PSP hardware, memory-map and software research notes | Research only. The documentation is historical and explicitly incomplete; cross-check model and firmware assumptions before implementation. |
| [ARK-4](https://github.com/PSP-Archive/ARK-4) | Custom-firmware architecture and compatibility research | Archived firmware project. No code is copied into the normal user-mode dashboard. Its repository currently has no declared GitHub license, so do not incorporate its source without resolving permissions. |
| [PPSSPP](https://github.com/hrydgard/ppsspp) | Emulator behavior, HLE implementation, graphics and compatibility cross-checks | Behavioral reference only. PPSSPP is not a hardware specification and emulator success does not prove real-device correctness. |
| [kpspemu](https://github.com/soywiz-archive/kpspemu) | Kotlin emulator architecture and possible test-harness ideas | Archived/moved emulator reference; no runtime dependency. |
| [ghidra-allegrex](https://github.com/kotcrab/ghidra-allegrex) | Allegrex instruction analysis, disassembly and reverse-engineering support | Separate developer tool; not part of the PSP runtime. |
| [mist](https://github.com/kotcrab/mist) | Allegrex/MIPS disassembly, symbolic execution and recompiler research | GPL-3.0; keep separate from the application unless a deliberate GPL-compatible distribution decision is made. |

## uOFW subsystem-to-adapter map

The uOFW tree is useful because it exposes subsystem boundaries in headers and module sources. The following map is a research index, not a claim that these kernel interfaces are safe or available to a user-mode EBOOT:

| uOFW area | Dashboard relevance | Application decision |
|---|---|---|
| `include/threadman_user.h`, ThreadMan user exports | Threads, delays and lifecycle | Use documented PSPSDK user-mode ThreadMan APIs; keep worker threads cooperative and stoppable. |
| `include/iofilemgr_stdio.h`, IoFileMgr sources | Memory Stick and file access | Use normal `sceIo*` APIs first. A custom `PspIoDrvFuncs` driver is a separate future module, not required for dashboard storage. |
| `include/ge_user.h`, GE sources | Graphics command submission | Use PSPSDK GU/GUM interfaces; do not transplant internal GE register writes. |
| `include/dmacman.h`, DMA sources | Transfer acceleration and cache interactions | Keep DMA behind a bounded adapter. Prefer supported SDK interfaces; no raw DMA register programming in the app. |
| `include/syscon.h`, Syscon sources | Battery, LEDs, power and controller-adjacent system functions | Use exported, documented SDK calls where available. Do not expose arbitrary Syscon packets or raw SPI to dashboard plugins. |
| `include/lowio_gpio.h`, GPIO sources | Board-level signals | Research only; no direct GPIO MMIO from the dashboard. |
| `include/mediaman_kernel.h` and related modules | UMD / Media Engine firmware integration | No direct Media Engine boot or firmware patching in the normal application. |
| `include/modulemgr_kernel.h`, export metadata | PRX loading and exports | Keep user-mode app imports separate from kernel PRX development; verify NIDs and attributes against the exact SDK/firmware target. |

uOFW describes itself as an incomplete reverse-engineering effort and its generated API documentation is also incomplete. Therefore, a symbol appearing in uOFW is not automatically a supported PSPSDK API, a stable ABI, or permission to call it from user mode.

## Implementation policy

1. Use PSPSDK as the API authority for application code.
2. Prefer documented SDK functions over raw Sysreg, GPIO, GE, DMA, Syscon or Media Engine register access.
3. Keep user-mode application code separate from kernel modules and custom firmware.
4. Do not copy upstream implementation files merely because a repository is public. Check each repository's license and preserve notices before any source reuse.
5. Do not make firmware, register, or hardware claims based solely on emulator behavior.
6. Record model/firmware-specific assumptions and validate them on target hardware.
7. Do not import archived emulator or firmware code as runtime dependencies merely to claim repository integration.

## First adapter milestone

The `platform/psp/` directory contains a minimal user-mode EBOOT target with controller polling. The root CMake build remains PSP-SDK-independent. Graphics, storage, networking and audio adapters will be added as separate modules after their SDK contracts are checked.


| [PSP-Bootloader](https://github.com/LorianColtof/PSP-Bootloader) | Archived (2022), GPL-3.0 PSP homebrew boot menu for selecting and loading kernel images; configuration-driven entries and optional UART3 support | Historical architecture reference only. Do not add kernel-image booting, kernel modules, or boot-chain execution to the user-mode dashboard. No source reuse without GPL-3.0 compliance review. |

## IPL / boot-chain research boundary

The PSP_IPL_SDK is not interchangeable with PSPSDK. Its own README identifies it as an SDK for PSP IPL code, and its tree contains IPL-specific startup objects, linker scripts, cache code, NAND and Memory Stick routines, Syscon/Sysreg components, and boot-loader examples.

For this application:
- Keep IPL research as a separate documentation and analysis layer.
- Do not add IPL binaries, bootloader payloads, flash installers, NAND writers, or pre-IPL dumpers to the dashboard target.
- Do not reuse GPL-2.0 source without preserving notices and meeting corresponding-source and distribution obligations.
- Prefer non-invasive metadata and read-only diagnostics in the normal application.
- Any future boot-chain tooling must be a separately scoped developer utility with explicit device/model compatibility checks, recovery planning, and user confirmation. It must not run automatically from the dashboard.

The resulting architecture is:

```text
Xbox-PS5-X1 shared UI and portable engine
                 |
        PSP user-mode adapter
          (PSPSDK / EBOOT)
                 |
     documented PSP OS services
                 |
       firmware research layer
              (uOFW)
                 |
        IPL / boot-chain research
          (PSP_IPL_SDK)
```

PPSSPP and kpspemu remain independent emulator references used for compatibility and test design; they are not boot-chain substitutes.
