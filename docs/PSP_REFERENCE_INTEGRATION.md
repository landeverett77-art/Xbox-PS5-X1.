# PSP upstream reference integration

This project uses the following public repositories as research and compatibility references. They are not vendored wholesale into the application.

| Reference | Intended use | Integration boundary |
|---|---|---|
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
