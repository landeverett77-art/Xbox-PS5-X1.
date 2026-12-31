import 'dart:async';

/// The two authenticated systems that can temporarily take controller focus.
enum PlatformSessionProvider { playStation, xbox }

/// Every terminal path uses the same ownership-release sequence.
enum SessionEndReason {
  logout,
  expired,
  disconnected,
  cancelled,
  replaced,
  appShutdown,
}

/// Adapter around the app's pre-existing controller/input implementation.
///
/// Implementations should pause event delivery without destroying the legacy
/// controller object, native engine, or its saved configuration.
abstract interface class LegacyControllerPort {
  Future<void> suspendLegacyInput();
  Future<void> resumeLegacyInput();
}

/// Serializes controller ownership between the legacy input path and one
/// authenticated platform session.
///
/// This class deliberately does not perform OAuth or store credentials. The
/// PlayStation and Xbox auth adapters supply a cleanup callback when they
/// acquire a session. PSP pairing can signal a terminal event to this same
/// coordinator, but PSP is not a third identity provider here.
class PlatformSessionHandoff {
  PlatformSessionHandoff(this._legacyController);

  final LegacyControllerPort _legacyController;

  Future<void> _operationTail = Future<void>.value();
  _ActivePlatformSession? _activeSession;
  int _nextSessionId = 0;
  bool _legacyInputSuspended = false;

  PlatformSessionProvider? get activeProvider => _activeSession?.provider;
  bool get hasActiveSession => _activeSession != null;
  bool get isLegacyInputSuspended => _legacyInputSuspended;

  /// Transfers input ownership to [provider] and returns an idempotent lease.
  ///
  /// If another platform session is active, it is closed before the new
  /// provider receives ownership. Legacy input remains suspended during that
  /// replacement, preventing a brief double-input window.
  Future<PlatformSessionLease> beginSession({
    required PlatformSessionProvider provider,
    required Future<void> Function(SessionEndReason reason) closeSession,
  }) {
    return _serialized(() async {
      if (_activeSession != null) {
        try {
          await _finishActiveSession(
            SessionEndReason.replaced,
            restoreLegacy: false,
          );
        } catch (error, stackTrace) {
          try {
            await _restoreLegacyInput();
          } catch (_) {
            // Preserve the original provider-cleanup failure.
          }
          Error.throwWithStackTrace(error, stackTrace);
        }
      }

      if (!_legacyInputSuspended) {
        await _legacyController.suspendLegacyInput();
        _legacyInputSuspended = true;
      }

      final id = ++_nextSessionId;
      _activeSession = _ActivePlatformSession(
        id: id,
        provider: provider,
        closeSession: closeSession,
      );
      return PlatformSessionLease._(this, id, provider);
    });
  }

  /// Ends whichever provider currently owns input.
  ///
  /// Use for app-level expiry/disconnect notifications that are not tied to
  /// a retained [PlatformSessionLease].
  Future<void> endCurrentSession(SessionEndReason reason) {
    return _serialized(() async {
      if (_activeSession == null) {
        await _restoreLegacyInput();
        return;
      }
      await _finishActiveSession(reason, restoreLegacy: true);
    });
  }

  /// Retries legacy restoration if a previous resume operation failed.
  ///
  /// It is never allowed to resume legacy input while a platform session is
  /// still active.
  Future<void> restoreLegacyControl() {
    return _serialized(() async {
      if (_activeSession != null) {
        throw StateError(
          'Cannot restore legacy input while a platform session is active.',
        );
      }
      await _restoreLegacyInput();
    });
  }

  Future<void> _endLease(int id, SessionEndReason reason) {
    return _serialized(() async {
      if (_activeSession?.id != id) return; // stale or already-ended lease
      await _finishActiveSession(reason, restoreLegacy: true);
    });
  }

  Future<void> _finishActiveSession(
    SessionEndReason reason, {
    required bool restoreLegacy,
  }) async {
    final session = _activeSession;
    if (session == null) return;

    // Clear ownership before cleanup so duplicate logout/expiry callbacks
    // cannot close the same provider session twice.
    _activeSession = null;

    Object? cleanupError;
    StackTrace? cleanupStack;
    try {
      await session.closeSession(reason);
    } catch (error, stackTrace) {
      cleanupError = error;
      cleanupStack = stackTrace;
    }

    Object? restoreError;
    StackTrace? restoreStack;
    if (restoreLegacy) {
      try {
        await _restoreLegacyInput();
      } catch (error, stackTrace) {
        restoreError = error;
        restoreStack = stackTrace;
      }
    }

    if (cleanupError != null) {
      Error.throwWithStackTrace(cleanupError, cleanupStack!);
    }
    if (restoreError != null) {
      Error.throwWithStackTrace(restoreError, restoreStack!);
    }
  }

  Future<void> _restoreLegacyInput() async {
    if (!_legacyInputSuspended) return;
    await _legacyController.resumeLegacyInput();
    // Keep the flag set if resume throws so the caller can retry safely.
    _legacyInputSuspended = false;
  }

  Future<T> _serialized<T>(Future<T> Function() operation) {
    final completer = Completer<T>();
    _operationTail = _operationTail.then((_) async {
      try {
        completer.complete(await operation());
      } catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });
    return completer.future;
  }
}

class PlatformSessionLease {
  PlatformSessionLease._(this._owner, this._id, this.provider);

  final PlatformSessionHandoff _owner;
  final int _id;

  final PlatformSessionProvider provider;

  /// Releases this session once. Repeated calls and stale leases are no-ops.
  Future<void> end([
    SessionEndReason reason = SessionEndReason.logout,
  ]) {
    return _owner._endLease(_id, reason);
  }
}

class _ActivePlatformSession {
  const _ActivePlatformSession({
    required this.id,
    required this.provider,
    required this.closeSession,
  });

  final int id;
  final PlatformSessionProvider provider;
  final Future<void> Function(SessionEndReason reason) closeSession;
}
