import 'package:flutter/foundation.dart';

/// Platform-independent PSPad settings mirrored by the Android frontend.
/// Hardware transport is intentionally handled by a separate Android adapter.
@immutable
class PspadConfig {
  const PspadConfig({
    this.deadzone = 12,
    this.invertLeftY = true,
  });

  final int deadzone;
  final bool invertLeftY;

  PspadConfig copyWith({int? deadzone, bool? invertLeftY}) => PspadConfig(
        deadzone: deadzone ?? this.deadzone,
        invertLeftY: invertLeftY ?? this.invertLeftY,
      );

  Map<String, Object> toMap() => {
        'deadzone': deadzone,
        'invert_ly': invertLeftY ? 1 : 0,
      };

  factory PspadConfig.fromMap(Map<Object?, Object?> map) {
    final rawDeadzone = map['deadzone'];
    final rawInvert = map['invert_ly'];
    final deadzone = rawDeadzone is num ? rawDeadzone.toInt() : 12;
    final invert = rawInvert is num ? rawInvert.toInt() != 0 : true;
    return PspadConfig(
      deadzone: deadzone.clamp(0, 64).toInt(),
      invertLeftY: invert,
    );
  }

  static const buttonLayers = <String, List<String>>{
    'Normal': [
      'D-pad → D-pad',
      'START → Start',
      'SELECT → Back',
      'CROSS → A',
      'CIRCLE → B',
      'SQUARE → X',
      'TRIANGLE → Y',
      'L / R → LT / RT',
    ],
    'Hold NOTE': [
      'D-pad → Right stick',
      'SELECT → Guide',
      'SQUARE → LB',
      'CIRCLE → RB',
      'L / R → L3 / R3',
    ],
  };
}
