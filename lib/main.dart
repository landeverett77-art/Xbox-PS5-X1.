import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'ffi/engine_events.dart';
import 'platform/engine_bootstrap.dart';
import 'ffi/engine_bindings.dart';
import 'dashboard/dashboard_screen.dart';

void main() => runApp(const EngineApp());

class EngineApp extends StatelessWidget {
  const EngineApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Shared Native Engine',
      theme: ThemeData(colorSchemeSeed: Colors.blue, useMaterial3: true),
      home: DashboardScreen(
        onEngineTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const EngineScreen()),
        ),
      ),
    );
  }
}

class EngineScreen extends StatefulWidget {
  const EngineScreen({super.key});

  @override
  State<EngineScreen> createState() => _EngineScreenState();
}

class _EngineScreenState extends State<EngineScreen>
    with SingleTickerProviderStateMixin {
  SharedEngineClient? _client;
  EngineEventStream? _events;
  StreamSubscription<(int, String)>? _eventSubscription;
  late final Ticker _ticker;
  Future<void>? _bootTask;
  Future<void>? _shutdownTask;
  Duration _lastTick = Duration.zero;
  String _status = 'Initializing C++ engine...';
  bool _isDisposing = false;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    _bootTask = _bootEngine();
  }

  Future<void> _bootEngine() async {
    try {
      final client = await EngineBootstrap.initialize();

      if (!mounted || _isDisposing) {
        await EngineBootstrap.shutdown();
        return;
      }

      final events = EngineEventStream(client.bindings, client.handle);
      final subscription = events.stream.listen((event) {
        if (!mounted || _isDisposing) return;
        setState(() => _status = 'Event [${event.$1}]: ${event.$2}');
      });

      _client = client;
      _events = events;
      _eventSubscription = subscription;

      setState(() {
        _status =
            'Engine running · handle 0x${client.rawAddress.toRadixString(16)}';
      });
      _lastTick = Duration.zero;
      _ticker.start();
    } catch (error) {
      await EngineBootstrap.shutdown();
      if (mounted && !_isDisposing) {
        setState(() => _status = 'Engine boot failed: $error');
      }
    }
  }

  void _onTick(Duration elapsed) {
    final client = _client;
    if (_isDisposing || client == null) return;

    final deltaSeconds =
        (elapsed - _lastTick).inMicroseconds / Duration.microsecondsPerSecond;
    _lastTick = elapsed;
    client.tick(deltaSeconds);
  }

  Future<void> _shutdownEngine() {
    return _shutdownTask ??= _shutdownEngineInternal();
  }

  Future<void> _shutdownEngineInternal() async {
    // Wait for an in-flight MethodChannel initialization before destroying it.
    await _bootTask;
    await _eventSubscription?.cancel();
    _events?.dispose();
    _events = null;
    _eventSubscription = null;
    _client = null;
    await EngineBootstrap.shutdown();
  }

  @override
  void dispose() {
    _isDisposing = true;
    _ticker.stop();
    _ticker.dispose();
    unawaited(_shutdownEngine());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final client = _client;
    return Scaffold(
      appBar: AppBar(title: const Text('Flutter + Shared C++ Engine')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_status, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              Text(
                client == null
                    ? 'Engine time: —'
                    : 'Engine time: ${client.elapsedSeconds.toStringAsFixed(3)} s',
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: client == null
                    ? null
                    : () {
                        final accepted = client.postDiagnosticEvent(
                          '{"action":"load_config"}',
                          code: 100,
                        );
                        if (accepted && mounted) {
                          setState(() => _status = 'Native event queued...');
                        }
                      },
                child: const Text('Queue native event'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
