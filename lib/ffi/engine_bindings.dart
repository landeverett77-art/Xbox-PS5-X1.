import 'dart:ffi' as ffi;

import 'package:ffi/ffi.dart';

typedef EngineEventNative = ffi.Void Function(
  ffi.Int32,
  ffi.Pointer<Utf8>,
  ffi.Pointer<ffi.Void>,
);

typedef _EngineCreateNative = ffi.Pointer<ffi.Void> Function();
typedef _EngineCreateDart = ffi.Pointer<ffi.Void> Function();

typedef _EngineDestroyNative = ffi.Void Function(ffi.Pointer<ffi.Void>);
typedef _EngineDestroyDart = void Function(ffi.Pointer<ffi.Void>);

typedef _EngineTickNative = ffi.Void Function(
  ffi.Pointer<ffi.Void>,
  ffi.Double,
);
typedef _EngineTickDart = void Function(ffi.Pointer<ffi.Void>, double);

typedef _ElapsedNative = ffi.Double Function(ffi.Pointer<ffi.Void>);
typedef _ElapsedDart = double Function(ffi.Pointer<ffi.Void>);

typedef _SetEventCallbackNative = ffi.Void Function(
  ffi.Pointer<ffi.Void>,
  ffi.Pointer<ffi.NativeFunction<EngineEventNative>>,
  ffi.Pointer<ffi.Void>,
);
typedef _SetEventCallbackDart = void Function(
  ffi.Pointer<ffi.Void>,
  ffi.Pointer<ffi.NativeFunction<EngineEventNative>>,
  ffi.Pointer<ffi.Void>,
);

typedef _PostEventNative = ffi.Int32 Function(
  ffi.Pointer<ffi.Void>,
  ffi.Int32,
  ffi.Pointer<Utf8>,
);
typedef _PostEventDart = int Function(
  ffi.Pointer<ffi.Void>,
  int,
  ffi.Pointer<Utf8>,
);

typedef _FreeStringNative = ffi.Void Function(
  ffi.Pointer<ffi.Void>,
  ffi.Pointer<Utf8>,
);
typedef _FreeStringDart = void Function(
  ffi.Pointer<ffi.Void>,
  ffi.Pointer<Utf8>,
);

class EngineBindings {
  EngineBindings(this.library)
      : create = library.lookupFunction<_EngineCreateNative, _EngineCreateDart>(
          'engine_create',
        ),
        destroy =
            library.lookupFunction<_EngineDestroyNative, _EngineDestroyDart>(
          'engine_destroy',
        ),
        tick = library.lookupFunction<_EngineTickNative, _EngineTickDart>(
          'engine_tick',
        ),
        elapsedSeconds =
            library.lookupFunction<_ElapsedNative, _ElapsedDart>(
          'engine_elapsed_seconds',
        ),
        setEventCallback = library.lookupFunction<
            _SetEventCallbackNative,
            _SetEventCallbackDart>('engine_set_event_callback'),
        postEvent = library.lookupFunction<_PostEventNative, _PostEventDart>(
          'engine_post_event',
        ),
        freeString =
            library.lookupFunction<_FreeStringNative, _FreeStringDart>(
          'engine_free_string',
        );

  final ffi.DynamicLibrary library;
  final _EngineCreateDart create;
  final _EngineDestroyDart destroy;
  final _EngineTickDart tick;
  final _ElapsedDart elapsedSeconds;
  final _SetEventCallbackDart setEventCallback;
  final _PostEventDart postEvent;
  final _FreeStringDart freeString;
}

class SharedEngineClient {
  SharedEngineClient(this.handle, this.bindings);

  final ffi.Pointer<ffi.Void> handle;
  final EngineBindings bindings;

  int get rawAddress => handle.address;

  void tick(double deltaSeconds) {
    bindings.tick(handle, deltaSeconds);
  }

  double get elapsedSeconds => bindings.elapsedSeconds(handle);

  bool postDiagnosticEvent(String message, {int code = 1}) {
    final nativeMessage = message.toNativeUtf8();
    try {
      return bindings.postEvent(handle, code, nativeMessage) == 1;
    } finally {
      malloc.free(nativeMessage);
    }
  }
}
