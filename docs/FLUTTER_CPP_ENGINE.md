# Flutter + Java + shared C++ engine

## Ownership and call paths

- Flutter/Dart owns presentation and the frame scheduler.
- Android Kotlin owns the platform lifecycle bridge.
- JNI creates and destroys the opaque native engine handle.
- Dart FFI calls the C ABI directly for high-frequency ticks.
- The C++ engine API contains no Android, Flutter, or Java types.

The Android JNI bridge and Dart FFI must load the same packaged shared library,
`libengine.so`. Do not call the native destroy function from Dart while the
ticker or any native callback can still access the handle.

## Android integration

The Kotlin package in this foundation is `com.example.app`; change the Android
application namespace and JNI symbol names together if the application package
is changed. `EngineBridge.init()` is idempotent and returns a non-zero opaque
handle. The MethodChannel is `com.example.app/engine_platform`.

CMake builds `engine` as a shared library when `ANDROID` is true. The Android
Gradle module must point `externalNativeBuild` at the repository CMake file and
package the resulting ABI-specific library. This repository foundation does
not yet include a complete Flutter pubspec or Android Gradle wrapper.

## Desktop integration

Windows and Linux should load the platform-specific shared-library filename
through a Dart FFI adapter and use the same C ABI. The current CMake target
keeps the existing portable static core for native tests; desktop shared-library
packaging and platform adapters are a subsequent integration step.

## Lifecycle requirements

1. Request native initialization through the MethodChannel.
2. Open the matching shared library and bind the C ABI.
3. Start the frame ticker only after both operations succeed.
4. Stop the ticker before destroying the native handle.
5. Cancel native event subscriptions/callbacks before destroying any native
   state they can reference.

The initial C ABI provides create, destroy, tick, and API-version functions.
It deliberately does not claim that a command dispatcher or asynchronous event
producer exists yet.
