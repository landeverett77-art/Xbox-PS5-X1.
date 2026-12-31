import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../platform/pspad_config.dart';

class PspadSettingsScreen extends StatefulWidget {
  const PspadSettingsScreen({super.key});

  @override
  State<PspadSettingsScreen> createState() => _PspadSettingsScreenState();
}

class _PspadSettingsScreenState extends State<PspadSettingsScreen> {
  static const _channel = MethodChannel('com.example.app/engine_platform');
  PspadConfig _config = const PspadConfig();
  bool _loading = true;
  bool _saving = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final values = await _channel.invokeMapMethod<Object?, Object?>(
        'getPspadConfig',
      );
      if (!mounted) return;
      setState(() {
        _config = values == null
            ? const PspadConfig()
            : PspadConfig.fromMap(values);
        _loading = false;
      });
    } on PlatformException catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _message = 'Could not load saved settings: ${error.message}';
      });
    } on MissingPluginException {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _message = 'Android settings bridge is unavailable on this platform.';
      });
    }
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _message = null;
    });
    try {
      await _channel.invokeMethod<void>('savePspadConfig', _config.toMap());
      if (!mounted) return;
      setState(() => _message = 'Settings saved on this Android device.');
    } on PlatformException catch (error) {
      if (!mounted) return;
      setState(() => _message = 'Save failed: ${error.message}');
    } on MissingPluginException {
      if (!mounted) return;
      setState(() => _message = 'Android settings bridge is unavailable.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101820),
      appBar: AppBar(
        title: const Text('PSPad controller settings'),
        backgroundColor: const Color(0xFF174D77),
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(18),
              children: [
                _section(
                  title: 'Analog response',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Deadzone: ${_config.deadzone}',
                          style: const TextStyle(color: Colors.white)),
                      Slider(
                        value: _config.deadzone.toDouble(),
                        min: 0,
                        max: 64,
                        divisions: 64,
                        label: _config.deadzone.toString(),
                        onChanged: (value) => setState(() {
                          _config = _config.copyWith(deadzone: value.round());
                        }),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Invert left-stick Y',
                            style: TextStyle(color: Colors.white)),
                        subtitle: const Text('Reverse vertical axis direction',
                            style: TextStyle(color: Colors.white60)),
                        value: _config.invertLeftY,
                        onChanged: (value) => setState(() {
                          _config = _config.copyWith(invertLeftY: value);
                        }),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                for (final entry in PspadConfig.buttonLayers.entries)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _section(
                      title: entry.key,
                      child: Column(
                        children: [
                          for (final mapping in entry.value)
                            ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.gamepad,
                                  color: Colors.white70),
                              title: Text(mapping,
                                  style: const TextStyle(color: Colors.white)),
                            ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 6),
                FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save),
                  label: Text(_saving ? 'Saving…' : 'Save settings'),
                ),
                if (_message != null) ...[
                  const SizedBox(height: 12),
                  Text(_message!,
                      style: const TextStyle(color: Colors.white70)),
                ],
                const SizedBox(height: 12),
                const Text(
                  'Local configuration only. This screen does not claim a live PSP, USB, or Bluetooth controller connection.',
                  style: TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ],
            ),
    );
  }

  Widget _section({required String title, required Widget child}) {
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
                letterSpacing: 1.5,
                fontWeight: FontWeight.w600,
              )),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}
