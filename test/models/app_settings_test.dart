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

    test('supportedLeadDays includes expected options in ascending order', () {
      expect(AppSettings.supportedLeadDays, [1, 2, 3, 5, 7, 14]);
    });

    test('copyWith updates individual settings while preserving others', () {
      const base = AppSettings();
      final updated = base.copyWith(
        remindersEnabled: false,
        reminderLeadDays: 5,
      );
      expect(updated.remindersEnabled, isFalse);
      expect(updated.reminderLeadDays, 5);
      expect(updated.eveningBeforeReminderEnabled, isTrue);
      expect(updated.reminderHour, 9);
      expect(updated.eveningReminderHour, 19);
    });

    test('fromSettingsMap handles empty map, boundary hours, and non-numeric values', () {
      final fromEmpty = AppSettings.fromSettingsMap(const {});
      expect(fromEmpty, const AppSettings());

      final boundaries = AppSettings.fromSettingsMap({
        AppSettings.keyRemindersEnabled: '0',
        AppSettings.keyEveningBeforeEnabled: 'false',
        AppSettings.keyReminderLeadDays: 'abc',
        AppSettings.keyReminderHour: '0',
        AppSettings.keyEveningReminderHour: '23',
      });
      expect(boundaries.remindersEnabled, isFalse);
      expect(boundaries.eveningBeforeReminderEnabled, isFalse);
      expect(boundaries.reminderLeadDays, 3);
      expect(boundaries.reminderHour, 0);
      expect(boundaries.eveningReminderHour, 23);
    });

    test('supports value equality and hashCode across all fields', () {
      const a = AppSettings(reminderLeadDays: 7, reminderHour: 10);
      const b = AppSettings(reminderLeadDays: 7, reminderHour: 10);
      const c = AppSettings(reminderLeadDays: 5, reminderHour: 10);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a == c, isFalse);
    });

    test('toSettingsMap serializes all expected string keys and values', () {
      const settings = AppSettings(
        remindersEnabled: true,
        reminderLeadDays: 14,
        eveningBeforeReminderEnabled: false,
        reminderHour: 7,
        eveningReminderHour: 21,
      );
      final map = settings.toSettingsMap();
      expect(map[AppSettings.keyRemindersEnabled], '1');
      expect(map[AppSettings.keyReminderLeadDays], '14');
      expect(map[AppSettings.keyEveningBeforeEnabled], '0');
      expect(map[AppSettings.keyReminderHour], '7');
      expect(map[AppSettings.keyEveningReminderHour], '21');
    });

    test('fromSettingsMap accepts string 1/true and clamps negative lead days', () {
      final parsed = AppSettings.fromSettingsMap({
        AppSettings.keyRemindersEnabled: '1',
        AppSettings.keyEveningBeforeEnabled: 'true',
        AppSettings.keyReminderLeadDays: '-3',
      });
      expect(parsed.remindersEnabled, isTrue);
      expect(parsed.eveningBeforeReminderEnabled, isTrue);
      expect(parsed.reminderLeadDays, 3);
    });
  });
}
