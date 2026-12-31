# Flutter and shared native engine integration

The Flutter/Dart layer owns presentation and frame scheduling. The shared C++
library is built once per target platform and exposes a stable C ABI for Dart
FFI. Android creates and destroys its engine handle through the Java/JNI
lifecycle bridge; Windows and Linux create and destroy handles directly through
the same C ABI.

## Android

Configure the Android app's Gradle external-native-build entry to use the
repository-root `CMakeLists.txt`. The root CMake project builds the shared
`engine` target and includes `native/android/engine_jni.cpp` when
`ANDROID` is true. The Android NDK packages `libengine.so` with the app.
Keep the Kotlin package and JNI symbol prefix aligned at
`com.example.app.EngineBridge`.

## Linux

In the generated Flutter Linux runner's `runner/CMakeLists.txt`, after
`${BINARY_NAME}` is declared, add:

```cmake
add_subdirectory(
  ${CMAKE_CURRENT_SOURCE_DIR}/../engine
  ${CMAKE_CURRENT_BINARY_DIR}/engine
)
target_link_libraries(${BINARY_NAME} PRIVATE engine)
install(
  TARGETS engine
  LIBRARY DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
  COMPONENT Runtime
)
```

The `linux/engine/CMakeLists.txt` helper adds the repository-root native
project without enabling its standalone test executables.

## Windows

Use the corresponding `windows/engine/CMakeLists.txt` helper from the
generated Flutter Windows runner. Link the `engine` target to the runner and
install its runtime DLL beside the Flutter application:

```cmake
add_subdirectory(
  ${CMAKE_CURRENT_SOURCE_DIR}/../engine
  ${CMAKE_CURRENT_BINARY_DIR}/engine
)
target_link_libraries(${BINARY_NAME} PRIVATE engine)
install(
  TARGETS engine
  RUNTIME DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
  COMPONENT Runtime
)
```

## Ownership and threading

- Android's MethodChannel is used only for engine creation and destruction.
- Dart FFI performs frame ticks and event registration without a per-frame JNI
  round trip.
- Native event payloads are allocated by C++ and must be released exactly once
  with `engine_free_string`.
- Detaching the event callback blocks until native callback invocations already
  in progress have returned.
- The engine must be detached and its event stream disposed before the platform
  adapter destroys the native handle.
- The two-slot resource staging helper returns owned snapshots. It prioritizes
  race-free ownership; it is not advertised as lock-free zero-copy GPU memory.
