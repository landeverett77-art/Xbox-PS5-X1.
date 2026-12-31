#!/usr/bin/env dart
import 'dart:io';

/// Starts the Flutter SDK daemon and transparently bridges its stdio protocol.
///
/// Run from the repository root:
///   dart run tool/flutter_daemon_bridge.dart
///
/// The Flutter daemon uses newline-delimited JSON-RPC messages on stdin/stdout.
/// This bridge deliberately leaves messages unchanged so IDEs and other tools
/// can speak the native Flutter daemon protocol.
Future<void> main() async {
  final flutter = Platform.environment['FLUTTER_BIN'] ?? 'flutter';

  Process daemon;
  try {
    daemon = await Process.start(
      flutter,
      const ['daemon'],
      mode: ProcessStartMode.normal,
      runInShell: Platform.isWindows,
    );
  } on ProcessException catch (error) {
    stderr.writeln('Unable to start Flutter daemon: ${error.message}');
    stderr.writeln(
      'Install Flutter and ensure "flutter" is on PATH, or set FLUTTER_BIN.',
    );
    exitCode = 127;
    return;
  }

  // Keep protocol stdout clean: diagnostics go to stderr only.
  final stdoutDone = daemon.stdout.pipe(stdout);
  final stderrDone = daemon.stderr.pipe(stderr);
  final stdinDone = stdin.pipe(daemon.stdin);

  final daemonExit = daemon.exitCode;
  await Future.wait<void>([
    stdoutDone,
    stderrDone,
    stdinDone,
  ]);

  exitCode = await daemonExit;
}
