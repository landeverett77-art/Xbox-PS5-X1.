# AllyPad controller integration foundation

AllyPad is used as a behavioral reference for the ROG Ally / ROG Xbox Ally wireless-controller workflow. No AllyPad source files are copied into this repository; its repository currently has no declared project license, so this implementation is independent.

## Matrix model

- Button matrix: 16 source-button rows by 16 destination-button columns. Each row is a 16-bit destination mask. Rows can be identity-mapped, disabled, remapped, or fanned out.
- Axis matrix: a 4x4 Q16.16 transform over left-X, left-Y, right-X and right-Y. It supports inversion, scaling, swapping and cross-axis correction with saturation.
- Deadzone stage: independent radial deadzones for each stick, applied after the axis transform. Trigger values are preserved.
- Canonical state: Xbox-style button mask, two 8-bit triggers and four signed 16-bit axes.

## Integration boundary

The native matrix core is portable C++ and does not open hardware or inject input. A Windows device adapter must sample the ROG Ally controller and a separate output adapter must publish the mapped state. UI must report connection and virtual-controller availability only after adapters confirm them.

AllyPad is a Windows x64 application and uses XInput plus ViGEmClient/ViGEmBus for its virtual Xbox 360 path. ViGEmBus is retired and archived. This foundation therefore does not install or silently depend on that driver. Keep transport/output behind an adapter interface so a maintained Windows virtual-HID backend can be selected after compatibility and signing are verified.

## Build and tests

The native controller_matrix_test checks identity mapping, button remapping, axis inversion/swapping, saturation, trigger preservation and radial deadzones.
