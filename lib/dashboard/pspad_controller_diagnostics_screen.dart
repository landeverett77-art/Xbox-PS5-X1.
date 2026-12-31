import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Read-only diagnostics for Android game controllers.
class PspadControllerDiagnosticsScreen extends StatefulWidget {
  const PspadControllerDiagnosticsScreen({super.key});

  @override
  State<PspadControllerDiagnosticsScreen> createState() =>
      _PspadControllerDiagnosticsScreenState();
}

class _PspadControllerDiagnosticsScreenState
    extends State<PspadControllerDiagnosticsScreen> {
  static const _methods = MethodChannel('com.example.app/engine_platform');
  static const _events = EventChannel('com.example.app/pspad_controller_events');

  StreamSubscription<dynamic>? _subscription;
  List<Map<Object?, Object?>> _controllers = const [];
  Map<Object?, Object?>? _lastEvent;
  String? _error;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _subscription = _events.receiveBroadcastStream().listen(
      (event) {
        if (!mounted || event is! Map) return;
        setState(() => _lastEvent = Map<Object?, Object?>.from(event));
      },
      onError: (Object error) {
        if (!mounted) return;
        setState(() => _error = 'Controller event stream: $error');
      },
    );
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final values = await _methods.invokeListMethod<Object?>(
        'listPspadControllers',
      );
      if (!mounted) return;
      setState(() {
        _controllers = (values ?? const [])
            .whereType<Map>()
            .map((value) => Map<Object?, Object?>.from(value))
            .toList(growable: false);
        _loading = false;
      });
    } on PlatformException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message ?? error.code;
        _loading = false;
      });
    } on MissingPluginException {
      if (!mounted) return;
      setState(() {
        _error = 'Android controller diagnostics are unavailable here.';
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101820),
      appBar: AppBar(
        title: const Text('Controller diagnostics'),
        backgroundColor: const Color(0xFF174D77),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Refresh devices',
            onPressed: _loading ? null : _refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _panel(
            title: 'Android game controllers',
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _controllers.isEmpty
                    ? const Text(
                        'No gamepad or joystick devices reported by Android. '
                        'Connect a controller and refresh.',
                        style: TextStyle(color: Colors.white70),
                      )
                    : Column(
                        children: [
                          for (final device in _controllers)
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.gamepad,
                                  color: Colors.lightBlueAccent),
                              title: Text(
                                '${device['name'] ?? 'Unknown controller'}',
                                style: const TextStyle(color: Colors.white),
                              ),
                              subtitle: Text(
                                'Device ${device['deviceId']} · '
                                'Vendor ${device['vendorId']} · '
                                'Product ${device['productId']}',
                                style: const TextStyle(color: Colors.white60),
                              ),
                            ),
                        ],
                      ),
          ),
          const SizedBox(height: 12),
          _panel(
            title: 'Live input',
            child: _lastEvent == null
                ? const Text(
                    'Press a controller button or move a stick to inspect '
                    'the latest Android input event.',
                    style: TextStyle(color: Colors.white70),
                  )
                : SelectableText(
                    const JsonEncoder.withIndent('  ').convert(_lastEvent),
                    style: const TextStyle(
                      color: Colors.lightGreenAccent,
                      fontFamily: 'monospace',
                      fontSize: 12,
                    ),
                  ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: Colors.orangeAccent)),
          ],
          const SizedBox(height: 12),
          const Text(
            'Read-only diagnostics. Events are supplied by Android input APIs; '
            'this does not emulate a PSP, expose USB/Bluetooth HID device mode, '
            'or transmit controller input to another device.',
            style: TextStyle(color: Colors.white54, fontSize: 12, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _panel({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      color: const Color(0xFF1D2B3A),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title.toUpperCase(),
              style: const TextStyle(
                color: Colors.lightBlueAccent,
                fontSize: 12,
                letterSpacing: 1.4,
                fontWeight: FontWeight.w600,
              )),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
