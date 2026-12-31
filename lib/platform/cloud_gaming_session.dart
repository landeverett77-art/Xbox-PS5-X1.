/// Platform-neutral cloud gaming session model.
///
/// Network, authentication and video transport are supplied by platform
/// adapters. This file intentionally contains no provider credentials,
/// copied protocol implementation, or platform-specific streaming code.
enum CloudGamingProvider {
  xboxCloudGaming,
  xboxRemotePlay,
  geForceNow,
}

enum CloudGamingPhase {
  idle,
  preparing,
  connecting,
  streaming,
  reconnecting,
  stopping,
  stopped,
  failed,
}

enum CloudStreamResolution {
  p720(width: 1280, height: 720),
  p1080(width: 1920, height: 1080),
  p1440(width: 2560, height: 1440);

  const CloudStreamResolution({required this.width, required this.height});

  final int width;
  final int height;
}

enum CloudStreamFrameRate { fps30(30), fps60(60) ;

  const CloudStreamFrameRate(this.value);
  final int value;
}

/// User-selected stream preferences. Adapters must clamp these to the
/// capabilities actually advertised by the selected provider and device.
class CloudStreamPreferences {
  const CloudStreamPreferences({
    this.resolution = CloudStreamResolution.p1080,
    this.frameRate = CloudStreamFrameRate.fps60,
    this.allowHardwareDecoder = true,
  });

  final CloudStreamResolution resolution;
  final CloudStreamFrameRate frameRate;
  final bool allowHardwareDecoder;

  CloudStreamPreferences copyWith({
    CloudStreamResolution? resolution,
    CloudStreamFrameRate? frameRate,
    bool? allowHardwareDecoder,
  }) {
    return CloudStreamPreferences(
      resolution: resolution ?? this.resolution,
      frameRate: frameRate ?? this.frameRate,
      allowHardwareDecoder:
          allowHardwareDecoder ?? this.allowHardwareDecoder,
    );
  }
}

/// Snapshot exposed to Flutter UI. Never put access/refresh tokens in here.
class CloudGamingSessionSnapshot {
  const CloudGamingSessionSnapshot({
    required this.provider,
    required this.phase,
    this.title,
    this.errorCode,
    this.errorMessage,
    this.startedAt,
  });

  final CloudGamingProvider provider;
  final CloudGamingPhase phase;
  final String? title;
  final String? errorCode;
  final String? errorMessage;
  final DateTime? startedAt;

  bool get isActive =>
      phase == CloudGamingPhase.preparing ||
      phase == CloudGamingPhase.connecting ||
      phase == CloudGamingPhase.streaming ||
      phase == CloudGamingPhase.reconnecting ||
      phase == CloudGamingPhase.stopping;

  bool get canAcceptInput => phase == CloudGamingPhase.streaming;
}

/// Enforces legal lifecycle transitions independently of the streaming
/// implementation. A single coordinator prevents two streams claiming input.
class CloudGamingSessionCoordinator {
  CloudGamingSessionSnapshot? _current;

  CloudGamingSessionSnapshot? get current => _current;

  CloudGamingSessionSnapshot begin(CloudGamingProvider provider,
      {String? title}) {
    if (_current?.isActive ?? false) {
      throw StateError('A cloud gaming session is already active.');
    }
    return _set(CloudGamingSessionSnapshot(
      provider: provider,
      phase: CloudGamingPhase.preparing,
      title: title,
    ));
  }

  CloudGamingSessionSnapshot connecting() =>
      _transition(CloudGamingPhase.connecting);

  CloudGamingSessionSnapshot streaming({DateTime? startedAt}) {
    final current = _requireCurrent();
    if (current.phase != CloudGamingPhase.connecting &&
        current.phase != CloudGamingPhase.reconnecting) {
      throw StateError('Streaming can begin only after connecting.');
    }
    return _set(CloudGamingSessionSnapshot(
      provider: current.provider,
      phase: CloudGamingPhase.streaming,
      title: current.title,
      startedAt: current.startedAt ?? startedAt ?? DateTime.now(),
    ));
  }

  CloudGamingSessionSnapshot reconnecting() =>
      _transition(CloudGamingPhase.reconnecting);

  CloudGamingSessionSnapshot stopping() =>
      _transition(CloudGamingPhase.stopping);

  CloudGamingSessionSnapshot stopped() =>
      _transition(CloudGamingPhase.stopped);

  CloudGamingSessionSnapshot fail(String code, String message) {
    final current = _requireCurrent();
    if (!current.isActive) {
      throw StateError('Only an active session can fail.');
    }
    return _set(CloudGamingSessionSnapshot(
      provider: current.provider,
      phase: CloudGamingPhase.failed,
      title: current.title,
      errorCode: code,
      errorMessage: message,
      startedAt: current.startedAt,
    ));
  }

  CloudGamingSessionSnapshot _transition(CloudGamingPhase next) {
    final current = _requireCurrent();
    final allowed = switch (current.phase) {
      CloudGamingPhase.preparing =>
        {CloudGamingPhase.connecting, CloudGamingPhase.stopping},
      CloudGamingPhase.connecting =>
        {CloudGamingPhase.streaming, CloudGamingPhase.reconnecting,
          CloudGamingPhase.stopping},
      CloudGamingPhase.streaming =>
        {CloudGamingPhase.reconnecting, CloudGamingPhase.stopping},
      CloudGamingPhase.reconnecting =>
        {CloudGamingPhase.streaming, CloudGamingPhase.stopping},
      CloudGamingPhase.stopping => {CloudGamingPhase.stopped},
      _ => <CloudGamingPhase>{},
    };
    if (!allowed.contains(next)) {
      throw StateError('Invalid cloud session transition: '
          '${current.phase} -> $next.');
    }
    return _set(CloudGamingSessionSnapshot(
      provider: current.provider,
      phase: next,
      title: current.title,
      startedAt: current.startedAt,
    ));
  }

  CloudGamingSessionSnapshot _requireCurrent() {
    final value = _current;
    if (value == null) throw StateError('No cloud gaming session exists.');
    return value;
  }

  CloudGamingSessionSnapshot _set(CloudGamingSessionSnapshot value) {
    _current = value;
    return value;
  }
}
