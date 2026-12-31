import 'dart:async';
import 'dart:ffi' as ffi;

import 'package:ffi/ffi.dart';

import 'engine_bindings.dart';

typedef _FreeStringDart = void Function(
  ffi.Pointer<ffi.Void>,
  ffi.Pointer<Utf8>,
);
typedef _SetEventCallbackDart = void Function(
  ffi.Pointer<ffi.Void>,
  ffi.Pointer<ffi.NativeFunction<EngineEventNative>>,
  ffi.Pointer<ffi.Void>,
);

class EngineEventStream {
  EngineEventStream(EngineBindings bindings, this._handle)
      : _freeString = bindings.freeString,
        _setCallback = bindings.setEventCallback {
    _nativeCallable = ffi.NativeCallable<EngineEventNative>.listener(
      (int code, ffi.Pointer<Utf8> payloadPointer, ffi.Pointer<ffi.Void> _) {
        if (_disposed) {
          if (payloadPointer != ffi.nullptr) {
            _freeString(_handle, payloadPointer);
          }
          return;
        }

        final message = payloadPointer == ffi.nullptr
            ? ''
            : payloadPointer.toDartString();
        if (payloadPointer != ffi.nullptr) {
          _freeString(_handle, payloadPointer);
        }
        if (!_controller.isClosed) {
          _controller.add((code, message));
        }
      },
    );

    _setCallback(
      _handle,
      _nativeCallable.nativeFunction,
      ffi.nullptr,
    );
  }

  final ffi.Pointer<ffi.Void> _handle;
  final _FreeStringDart _freeString;
  final _SetEventCallbackDart _setCallback;
  final StreamController<(int, String)> _controller =
      StreamController<(int, String)>.broadcast();

  late final ffi.NativeCallable<EngineEventNative> _nativeCallable;
  bool _disposed = false;

  Stream<(int, String)> get stream => _controller.stream;

  void dispose() {
    if (_disposed) return;
    _disposed = true;

    // Native detachment waits for callbacks already executing on worker threads.
    _setCallback(_handle, ffi.nullptr, ffi.nullptr);
    _nativeCallable.close();
    unawaited(_controller.close());
  }
}
