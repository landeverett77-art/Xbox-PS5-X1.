# PSPad local controller frontend

This directory contains local PSP-side configuration for the experimental
Xbox 360 controller frontend. It does not implement Sony OAuth or PSN account
access.

## Local settings

Copy `pspad.ini` to:

```text
ms0:/PSP/GAME/PSPad/pspad.ini
```

Supported settings:

- `deadzone`: integer from 0 through 64 (default 12).
- `invert_ly`: 0 or 1 (default 1).

Invalid or missing values should leave the initialized defaults unchanged.

## Shared keymap

The shared `PadKeymapConfig` structure and default bindings are declared in
`../include/psp_keymap.h` and initialized by
`../src/psp_keymap.c`.

Call `psp_keymap_init_defaults(&cfg)` before applying INI overrides, then call
`psp_keymap_validate(&cfg)` before passing the configuration to another
component.

The default layout is:

- Normal layer: D-pad, Start/Select, Cross/Circle/Square/Triangle, L/R triggers.
- Hold NOTE: D-pad controls the right stick; Select maps Guide; Circle/Square
  map RB/LB; L/R triggers map L3/R3.
- Analog settings: deadzone 12, inverted left-stick Y.

## Driver integration status

The frontend-to-driver `x360SetKeymap` call is intentionally not wired into
this user-mode target yet. A C declaration alone does not create a PSP PRX
import. The kernel-driver export NID, import stub/library, firmware/loader
requirements, and safe user-memory copy contract must be verified before
enabling that call. The existing user-mode PSP dashboard remains independent.

The current PSP build targets compile the shared keymap module, but a PSPDEV
toolchain build and physical PSP/USB-host test have not yet been verified.
