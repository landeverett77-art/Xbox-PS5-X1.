# PSP platform target

This directory is a native PSP user-mode application target. It is deliberately isolated from the portable root CMake build and from Android/Windows console adapters.

## Current implementation

- PSPSDK sceCtrl initialization and non-blocking controller polling.
- Analog stick and button-state telemetry.
- A simple on-device debug-screen dashboard.
- START-button exit path.
- Separate PSPSDK Makefile producing EBOOT.PBP.

The adapter does not require custom firmware, a kernel PRX, raw MMIO, Shizuku, a USB dongle, or privileged services.

## Build

Install the PSPDEV toolchain and PSPSDK using their official installation instructions. This target supports both build paths:

### PSPSDK Makefile

Run `make` from this directory with `PSPSDK` and the PSPDEV compiler tools configured.

### PSPDEV CMake

From the repository root, configure and build the PSP subproject with the PSPDEV wrapper:

```sh
psp-cmake -S platform/psp -B build/psp
cmake --build build/psp
```

The PSP-specific `CMakeLists.txt` uses `src/main.c` and `src/psp_input.c`; it does not replace or modify the repository-root CMake project. Both build paths target the existing controller-dashboard prototype. The supplied PSN OAuth networking sample has not yet been added as a source file or wired into this target.

## Boundaries

- PSP is a separate PlayStation device profile, not a new console generation.
- User-mode application code uses PSPSDK-supported imports.
- Kernel PRX, custom firmware integration, Syscon/GPIO, raw DMA, raw GE, and Media Engine boot experiments are not part of this application target.
- Ad-Hoc networking and infrastructure Wi-Fi are separate future adapters; neither is assumed active.
- Hardware behavior must be verified on a real PSP model as well as in PPSSPP where applicable.

## Validation status

The source has been added, but no PSPSDK cross-build or physical-device test has been run in this environment. Do not treat the EBOOT as produced until the PSPDEV toolchain build succeeds.

## IPL SDK is not an application dependency

The separate GPL-2.0 PSP_IPL_SDK repository is for Initial Program Loader and early boot code. It is documented in `docs/PSP_REFERENCE_INTEGRATION.md` as a research-only boot-chain layer. It is not linked into this EBOOT target and is not used for NAND, flash, or firmware writes.
