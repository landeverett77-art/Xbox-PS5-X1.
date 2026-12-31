# PSPad Android port

## Implemented

The Flutter Android app now includes a PSPad settings screen backed by Android
SharedPreferences through the existing `com.example.app/engine_platform`
MethodChannel.

Persisted values:

- `deadzone`: integer 0..64, default 12.
- `invert_ly`: integer 0 or 1, default 1.

The Flutter model is platform-independent and mirrors the PSP INI defaults.
The screen displays the normal and NOTE-shifted PSP mapping reference.

## Platform boundary

This port currently implements Android-side configuration and persistence.
It does not claim to emulate a PSP, create an Xbox 360 USB gadget, or expose
Android as a USB/Bluetooth HID device.

The PSP kernel PRX, PSP controller sampling APIs, and PSP-specific driver
interface remain in the PSP target. Android controller input must use Android
input APIs, and any outbound USB/Bluetooth device-mode transport requires
separate capability checks for the target Android device and OS build.

## Next implementation stages

1. Add Android game-controller discovery and input diagnostics using supported
   Android input events.
2. Apply the saved deadzone and Y-axis inversion to Android analog input.
3. Add an explicit, testable action mapper for buttons, triggers, and axes.
4. Decide and validate the outbound transport separately (host-mode USB,
   supported Bluetooth APIs, or a companion-PC connection).
5. Preserve the existing native engine and controller ownership handoff.

No USB gadget, HID device-mode, root, kernel, or privileged-service dependency
is introduced by this settings port.
