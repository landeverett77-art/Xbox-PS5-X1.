import 'dart:ffi' as ffi;
import 'dart:io';

class EngineLibrary {
  EngineLibrary._();

  static ffi.DynamicLibrary? _instance;

  static ffi.DynamicLibrary open() {
    final loaded = _instance;
    if (loaded != null) return loaded;

    if (Platform.isAndroid || Platform.isLinux) {
      _instance = ffi.DynamicLibrary.open('libengine.so');
    } else if (Platform.isWindows) {
      _instance = ffi.DynamicLibrary.open('engine.dll');
    } else if (Platform.isMacOS || Platform.isIOS) {
      _instance = ffi.DynamicLibrary.process();
    } else {
      throw UnsupportedError(
        'Unsupported platform: ${Platform.operatingSystem}',
      );
    }
    return _instance!;
  }
}
