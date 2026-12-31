# PSP upstream reference integration

This project uses the following public repositories as research and compatibility references. They are not vendored wholesale into the application.

| Reference | Intended use | Integration boundary |
|---|---|---|
| [PSPSDK](https://github.com/pspdev/pspsdk) | Supported user-mode APIs, headers, import libraries, GU/GUM, controller, networking, storage, build system and samples | Primary SDK/toolchain for the native homebrew target. Link against the installed SDK; do not duplicate SDK source into this repository. |
| [uOFW](https://github.com/uofw/uofw) | Reverse-engineered firmware structures and system behavior | Research only. Register maps and undocumented behavior require independent validation. |
| [uPSPD documentation](https://uofw.github.io/upspd/docs/) | Firmware research notes and technical documentation | Research only; treat hardware details as provisional unless independently verified. |
| [ARK-4](https://github.com/PSP-Archive/ARK-4) | Custom-firmware architecture and compatibility research | Archived firmware project; no code is copied into the normal user-mode dashboard. Its repository currently has no declared GitHub license, so do not incorporate its source without resolving permissions. |
| [PPSSPP](https://github.com/hrydgard/ppsspp) | Emulator behavior, HLE implementation, graphics and compatibility cross-checks | Behavioral reference only. PPSSPP is not a hardware specification and emulator success does not prove real-device correctness. |
| [kpspemu](https://github.com/soywiz-archive/kpspemu) | Kotlin emulator architecture and possible test-harness ideas | Archived/moved emulator reference; no runtime dependency. |
| [ghidra-allegrex](https://github.com/kotcrab/ghidra-allegrex) | Allegrex instruction analysis, disassembly and reverse-engineering support | Separate developer tool; Apache-2.0 project, not part of the PSP runtime. |
| [mist](https://github.com/kotcrab/mist) | Allegrex/MIPS disassembly, symbolic execution and recompiler research | GPL-3.0; keep separate from the application unless a deliberate GPL-compatible distribution decision is made. |

## Implementation policy

1. Use PSPSDK as the API authority for application code.
2. Prefer documented SDK functions over raw Sysreg, GPIO, GE, DMA, Syscon or Media Engine register access.
3. Keep user-mode application code separate from kernel modules and custom firmware.
4. Do not copy upstream implementation files merely because a repository is public. Check each repository's license and preserve notices before any source reuse.
5. Do not make firmware, register, or hardware claims based solely on emulator behavior.
6. Record model/firmware-specific assumptions and validate them on target hardware.

## First adapter milestone

The platform/psp directory contains a minimal user-mode EBOOT target with controller polling. The root CMake build remains PSP-SDK-independent. Graphics, storage, networking and audio adapters will be added as separate modules after their SDK contracts are checked.
