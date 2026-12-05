import 'package:flutter_test/flutter_test.dart';
import 'package:packmate/models/app_settings.dart';

void main() {
  group('AppSettings', () {
    test('provides expected default values', () {
      const defaults = AppSettings();
      expect(defaults.remindersEnabled, isTrue);
      expect(defaults.reminderLeadDays, 3);
      expect(defaults.eveningBeforeReminderEnabled, isTrue);
      expect(defaults.reminderHour, 9);
      expect(defaults.eveningReminderHour, 19);
    });

    test('toSettingsMap and fromSettingsMap round-trip and sanitize', () {
      const custom = AppSettings(
        remindersEnabled: false,
        reminderLeadDays: 7,
        eveningBeforeReminderEnabled: false,
        reminderHour: 8,
        eveningReminderHour: 20,
      );
      final restored = AppSettings.fromSettingsMap(custom.toSettingsMap());
      expect(restored, custom);

      final sanitized = AppSettings.fromSettingsMap({
        AppSettings.keyReminderLeadDays: '0',
        AppSettings.keyReminderHour: '99',
        AppSettings.keyEveningReminderHour: '-1',
      });
      expect(sanitized.reminderLeadDays, 3);
      expect(sanitized.reminderHour, 9);
      expect(sanitized.eveningReminderHour, 19);
    });
  });
}
