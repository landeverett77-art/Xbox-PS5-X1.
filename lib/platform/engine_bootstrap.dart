import 'dart:ffi' as ffi;
import 'dart:io';

import 'package:flutter/services.dart';

import '../ffi/engine_bindings.dart';
import '../ffi/engine_loader.dart';

class EngineBootstrap {
  EngineBootstrap._();

  static const MethodChannel _channel =
      MethodChannel('com.example.app/engine_platform');

  static SharedEngineClient? _client;
  static Future<SharedEngineClient>? _initializing;

  static Future<SharedEngineClient> initialize() {
    final existing = _client;
    if (existing != null) return Future.value(existing);
    return _initializing ??= _initialize().whenComplete(() {
      _initializing = null;
    });
  }

  static Future<SharedEngineClient> _initialize() async {
    final bindings = EngineBindings(EngineLibrary.open());
    final ffi.Pointer<ffi.Void> handle;

    if (Platform.isAndroid) {
      final address = await _channel.invokeMethod<int>('initEngine');
      if (address == null || address == 0) {
        throw StateError('Android native engine returned an invalid handle');
      }
      handle = ffi.Pointer<ffi.Void>.fromAddress(address);
    } else {
      handle = bindings.create();
      if (handle == ffi.nullptr) {
        throw StateError('Native engine allocation failed');
      }
    }

    final client = SharedEngineClient(handle, bindings);
    _client = client;
    return client;
  }

  static Future<void> shutdown() async {
    final client = _client;
    if (client == null) return;
    _client = null;

    if (Platform.isAndroid) {
      await _channel.invokeMethod<void>('destroyEngine');
    } else {
      client.bindings.destroy(client.handle);
    }
  }
}
