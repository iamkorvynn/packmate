import 'package:flutter_test/flutter_test.dart';
import 'package:packmate/database/database_helper.dart';
import 'package:packmate/database/settings_dao.dart';
import 'package:packmate/models/app_settings.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('SettingsDao', () {
    late DatabaseHelper dbHelper;
    late SettingsDao dao;

    setUp(() {
      dbHelper = DatabaseHelper(
        databaseFactoryOverride: databaseFactoryFfi,
        pathOverride: inMemoryDatabasePath,
      );
      dao = SettingsDao(dbHelper);
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('returns defaults when table is empty', () async {
      final loaded = await dao.load();
      expect(loaded, const AppSettings());
    });

    test('persists and updates settings across reads', () async {
      const custom = AppSettings(
        remindersEnabled: false,
        reminderLeadDays: 7,
        eveningBeforeReminderEnabled: false,
        reminderHour: 10,
        eveningReminderHour: 20,
      );
      await dao.save(custom);
      expect(await dao.load(), custom);

      final updated = custom.copyWith(remindersEnabled: true, reminderLeadDays: 1);
      await dao.save(updated);
      expect(await dao.load(), updated);
    });

    test('sanitizes partial or invalid stored rows via AppSettings defaults', () async {
      final db = await dbHelper.database;
      await db.insert('settings', {'key': AppSettings.keyReminderLeadDays, 'value': '-4'});
      await db.insert('settings', {'key': AppSettings.keyReminderHour, 'value': '25'});

      final loaded = await dao.load();
      expect(loaded.reminderLeadDays, 3);
      expect(loaded.reminderHour, 9);
      expect(loaded.remindersEnabled, isTrue);
    });

    test('save replaces existing values without leaving duplicate rows', () async {
      await dao.save(const AppSettings(reminderLeadDays: 2));
      await dao.save(const AppSettings(reminderLeadDays: 14));

      final db = await dbHelper.database;
      final rows = await db.query('settings');
      expect(rows.length, 5);
      expect((await dao.load()).reminderLeadDays, 14);
    });

    test('load parses string true/false values stored in settings table', () async {
      final db = await dbHelper.database;
      await db.insert('settings', {
        'key': AppSettings.keyRemindersEnabled,
        'value': 'true',
      });
      await db.insert('settings', {
        'key': AppSettings.keyEveningBeforeEnabled,
        'value': 'false',
      });

      final loaded = await dao.load();
      expect(loaded.remindersEnabled, isTrue);
      expect(loaded.eveningBeforeReminderEnabled, isFalse);
    });

    test('save persists custom reminderHour and eveningReminderHour accurately', () async {
      const custom = AppSettings(reminderHour: 6, eveningReminderHour: 22);
      await dao.save(custom);

      final loaded = await dao.load();
      expect(loaded.reminderHour, 6);
      expect(loaded.eveningReminderHour, 22);
    });
  });
}
