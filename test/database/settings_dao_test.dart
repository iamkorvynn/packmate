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
  });
}
