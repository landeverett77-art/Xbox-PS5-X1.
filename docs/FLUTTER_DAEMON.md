# Flutter Daemon integration

The repository includes a transparent stdio bridge for the Flutter SDK daemon:

```sh
dart run tool/flutter_daemon_bridge.dart
```

The bridge starts `flutter daemon` as a child process and forwards stdin, stdout,
and stderr without rewriting the newline-delimited JSON-RPC messages. Protocol
output remains on stdout; startup errors and daemon diagnostics remain on stderr.

## Requirements

- Flutter SDK installed and available as `flutter` on PATH.
- Dart SDK available to run the bridge.
- Alternatively, set `FLUTTER_BIN` to the Flutter executable path.

## Intended use

Use this as local development infrastructure for device discovery and IDE/tool
integration. The daemon is a host-side development process; it is not packaged
into or launched by the Android application.

This bridge is intentionally transport-only. It does not invent daemon methods,
automatically install applications, or bypass Android device authorization.
