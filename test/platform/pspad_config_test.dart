import 'package:flutter_test/flutter_test.dart';
import 'package:xbox_ps5_x1/platform/pspad_config.dart';

void main() {
  group('PspadConfig', () {
    test('defaults match PSPad local INI defaults', () {
      const config = PspadConfig();
      expect(config.deadzone, 12);
      expect(config.invertLeftY, isTrue);
    });

    test('round trips Android preference map', () {
      const config = PspadConfig(deadzone: 24, invertLeftY: false);
      expect(PspadConfig.fromMap(config.toMap()).deadzone, 24);
      expect(PspadConfig.fromMap(config.toMap()).invertLeftY, isFalse);
    });

    test('clamps persisted deadzone to supported range', () {
      final config = PspadConfig.fromMap({
        'deadzone': 99,
        'invert_ly': 1,
      });
      expect(config.deadzone, 64);
    });
  });
}
