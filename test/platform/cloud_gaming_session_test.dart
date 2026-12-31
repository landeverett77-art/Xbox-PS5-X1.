import 'package:flutter_test/flutter_test.dart';
import 'package:xbox_ps5_x1/platform/cloud_gaming_session.dart';

void main() {
  group('CloudGamingSessionCoordinator', () {
    test('tracks a cloud gaming session through streaming and stop', () {
      final coordinator = CloudGamingSessionCoordinator();

      final preparing =
          coordinator.begin(CloudGamingProvider.xboxCloudGaming);
      expect(preparing.phase, CloudGamingPhase.preparing);
      expect(preparing.isActive, isTrue);
      expect(preparing.canAcceptInput, isFalse);

      expect(coordinator.connecting().phase, CloudGamingPhase.connecting);
      final streaming = coordinator.streaming(
        startedAt: DateTime.utc(2026, 12, 31),
      );
      expect(streaming.phase, CloudGamingPhase.streaming);
      expect(streaming.canAcceptInput, isTrue);
      expect(streaming.startedAt, DateTime.utc(2026, 12, 31));

      expect(coordinator.stopping().phase, CloudGamingPhase.stopping);
      final stopped = coordinator.stopped();
      expect(stopped.phase, CloudGamingPhase.stopped);
      expect(stopped.isActive, isFalse);
    });

    test('rejects concurrent provider sessions', () {
      final coordinator = CloudGamingSessionCoordinator();
      coordinator.begin(CloudGamingProvider.xboxCloudGaming);

      expect(
        () => coordinator.begin(CloudGamingProvider.xboxRemotePlay),
        throwsStateError,
      );
    });

    test('supports a GeForce NOW session provider', () {
      final coordinator = CloudGamingSessionCoordinator();
      final snapshot = coordinator.begin(CloudGamingProvider.geForceNow);
      expect(snapshot.provider, CloudGamingProvider.geForceNow);
      expect(snapshot.phase, CloudGamingPhase.preparing);
    });

    test('supports reconnecting and returning to streaming', () {
      final coordinator = CloudGamingSessionCoordinator();
      coordinator.begin(CloudGamingProvider.xboxRemotePlay);
      coordinator.connecting();
      coordinator.streaming();
      expect(
        coordinator.reconnecting().phase,
        CloudGamingPhase.reconnecting,
      );
      expect(coordinator.streaming().phase, CloudGamingPhase.streaming);
    });

    test('records failures without exposing credential fields', () {
      final coordinator = CloudGamingSessionCoordinator();
      coordinator.begin(CloudGamingProvider.xboxCloudGaming);
      final failed = coordinator.fail('network_unavailable', 'Network lost');

      expect(failed.phase, CloudGamingPhase.failed);
      expect(failed.errorCode, 'network_unavailable');
      expect(failed.errorMessage, 'Network lost');
      expect(failed.isActive, isFalse);
    });

    test('rejects illegal lifecycle transitions', () {
      final coordinator = CloudGamingSessionCoordinator();
      coordinator.begin(CloudGamingProvider.xboxCloudGaming);

      expect(() => coordinator.streaming(), throwsStateError);
      expect(() => coordinator.stopped(), throwsStateError);
    });
  });

  group('CloudStreamPreferences', () {
    test('copies only explicitly changed values', () {
      const initial = CloudStreamPreferences();
      final updated = initial.copyWith(
        resolution: CloudStreamResolution.p720,
        frameRate: CloudStreamFrameRate.fps30,
      );

      expect(updated.resolution, CloudStreamResolution.p720);
      expect(updated.frameRate, CloudStreamFrameRate.fps30);
      expect(updated.allowHardwareDecoder, isTrue);
      expect(initial.resolution, CloudStreamResolution.p1080);
    });
  });
}
