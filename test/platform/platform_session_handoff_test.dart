import 'package:flutter_test/flutter_test.dart';
import 'package:xbox_ps5_x1/platform/platform_session_handoff.dart';

class FakeLegacyController implements LegacyControllerPort {
  int suspendCalls = 0;
  int resumeCalls = 0;
  bool failResume = false;

  @override
  Future<void> suspendLegacyInput() async {
    suspendCalls++;
  }

  @override
  Future<void> resumeLegacyInput() async {
    resumeCalls++;
    if (failResume) throw StateError('legacy resume failed');
  }
}

void main() {
  group('PlatformSessionHandoff', () {
    test('logout closes provider before restoring legacy input', () async {
      final legacy = FakeLegacyController();
      final handoff = PlatformSessionHandoff(legacy);
      final events = <String>[];

      final lease = await handoff.beginSession(
        provider: PlatformSessionProvider.playStation,
        closeSession: (reason) async => events.add('close:$reason'),
      );

      expect(handoff.activeProvider, PlatformSessionProvider.playStation);
      expect(legacy.suspendCalls, 1);
      expect(legacy.resumeCalls, 0);

      await lease.end();

      expect(events, ['close:SessionEndReason.logout']);
      expect(legacy.resumeCalls, 1);
      expect(handoff.hasActiveSession, isFalse);
      expect(handoff.isLegacyInputSuspended, isFalse);
    });

    test('replacement keeps legacy input suspended between providers', () async {
      final legacy = FakeLegacyController();
      final handoff = PlatformSessionHandoff(legacy);
      final closed = <SessionEndReason>[];

      final oldLease = await handoff.beginSession(
        provider: PlatformSessionProvider.playStation,
        closeSession: (reason) async => closed.add(reason),
      );
      final newLease = await handoff.beginSession(
        provider: PlatformSessionProvider.xbox,
        closeSession: (reason) async => closed.add(reason),
      );

      expect(closed, [SessionEndReason.replaced]);
      expect(legacy.suspendCalls, 1);
      expect(legacy.resumeCalls, 0);
      expect(handoff.activeProvider, PlatformSessionProvider.xbox);

      // An old lease cannot end the newer provider's session.
      await oldLease.end();
      expect(handoff.activeProvider, PlatformSessionProvider.xbox);

      await newLease.end(SessionEndReason.disconnected);
      expect(closed, [
        SessionEndReason.replaced,
        SessionEndReason.disconnected,
      ]);
      expect(legacy.resumeCalls, 1);
      expect(handoff.hasActiveSession, isFalse);
    });

    test('duplicate terminal callbacks close and resume only once', () async {
      final legacy = FakeLegacyController();
      final handoff = PlatformSessionHandoff(legacy);
      var closeCalls = 0;

      final lease = await handoff.beginSession(
        provider: PlatformSessionProvider.xbox,
        closeSession: (_) async {\n          closeCalls++;\n        },
      );

      await Future.wait([
        lease.end(SessionEndReason.expired),
        lease.end(SessionEndReason.expired),
        handoff.endCurrentSession(SessionEndReason.expired),
      ]);

      expect(closeCalls, 1);
      expect(legacy.resumeCalls, 1);
      expect(handoff.hasActiveSession, isFalse);
    });

    test('legacy restoration is attempted even when provider cleanup fails',
        () async {
      final legacy = FakeLegacyController();
      final handoff = PlatformSessionHandoff(legacy);
      final lease = await handoff.beginSession(
        provider: PlatformSessionProvider.playStation,
        closeSession: (_) async => throw StateError('provider cleanup failed'),
      );

      await expectLater(lease.end(), throwsA(isA<StateError>()));

      expect(handoff.hasActiveSession, isFalse);
      expect(handoff.isLegacyInputSuspended, isFalse);
      expect(legacy.resumeCalls, 1);
    });

    test('failed legacy restoration can be retried', () async {
      final legacy = FakeLegacyController()..failResume = true;
      final handoff = PlatformSessionHandoff(legacy);
      final lease = await handoff.beginSession(
        provider: PlatformSessionProvider.xbox,
        closeSession: (_) async {},
      );

      await expectLater(
        lease.end(SessionEndReason.cancelled),
        throwsA(isA<StateError>()),
      );
      expect(handoff.isLegacyInputSuspended, isTrue);

      legacy.failResume = false;
      await handoff.restoreLegacyControl();

      expect(handoff.isLegacyInputSuspended, isFalse);
      expect(legacy.resumeCalls, 2);
    });
  });
}
