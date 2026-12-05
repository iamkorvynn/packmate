import 'package:flutter_test/flutter_test.dart';
import 'package:packmate/database/database_helper.dart';
import 'package:packmate/database/settings_dao.dart';
import 'package:packmate/database/trip_dao.dart';
import 'package:packmate/models/app_settings.dart';
import 'package:packmate/models/trip.dart';
import 'package:packmate/services/notification_scheduler.dart';
import 'package:packmate/services/reminder_service.dart';
import 'package:packmate/services/settings_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _FakeScheduler implements NotificationScheduler {
  final Map<int, DateTime> scheduled = {};
  int cancelAllCount = 0;

  @override
  Future<void> initialize() async {}

  @override
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledAt,
    String? payload,
  }) async {
    scheduled[id] = scheduledAt;
  }

  @override
  Future<void> cancel(int id) async {
    scheduled.remove(id);
  }

  @override
  Future<void> cancelAll() async {
    cancelAllCount++;
    scheduled.clear();
  }
}

void main() {
  sqfliteFfiInit();

  group('SettingsService', () {
    late DatabaseHelper dbHelper;
    late SettingsDao settingsDao;
    late TripDao tripDao;
    late _FakeScheduler scheduler;
    late SettingsService service;

    setUp(() {
      dbHelper = DatabaseHelper(
        databaseFactoryOverride: databaseFactoryFfi,
        pathOverride: inMemoryDatabasePath,
      );
      settingsDao = SettingsDao(dbHelper);
      tripDao = TripDao(dbHelper);
      scheduler = _FakeScheduler();
      service = SettingsService(
        dbHelper: dbHelper,
        settingsDao: settingsDao,
        tripDao: tripDao,
        reminderService: ReminderService(scheduler),
      );
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('updateSettings persists changes and reschedules trip reminders', () async {
      final now = DateTime(2026, 12, 1, 8, 0);
      final trip = await tripDao.insert(
        Trip(
          name: 'Osaka',
          destination: 'Japan',
          startDate: DateTime(2026, 12, 15),
        ),
      );

      const updated = AppSettings(
        remindersEnabled: true,
        reminderLeadDays: 5,
        eveningBeforeReminderEnabled: false,
      );
      await service.updateSettings(updated, now: now);

      expect(await service.loadSettings(), updated);
      expect(
        scheduler.scheduled[ReminderService.leadNotificationId(trip.id!)],
        DateTime(2026, 12, 10, 9, 0),
      );
      expect(
        scheduler.scheduled.containsKey(
          ReminderService.eveningNotificationId(trip.id!),
        ),
        isFalse,
      );
    });

    test('clearAllData cancels reminders and wipes database', () async {
      final now = DateTime(2026, 12, 1, 8, 0);
      await tripDao.insert(
        Trip(
          name: 'Lima',
          destination: 'Peru',
          startDate: DateTime(2026, 12, 20),
        ),
      );
      await service.updateSettings(
        const AppSettings(reminderLeadDays: 7),
        now: now,
      );

      await service.clearAllData();

      expect(scheduler.scheduled, isEmpty);
      expect(await tripDao.getAll(), isEmpty);
      expect(await service.loadSettings(), const AppSettings());
    });

    test('loadSettings returns defaults before any settings are saved', () async {
      expect(await service.loadSettings(), const AppSettings());
    });

    test('updateSettings with remindersEnabled=false cancels all without rescheduling', () async {
      final now = DateTime(2026, 12, 1, 8, 0);
      await tripDao.insert(
        Trip(
          name: 'Oslo',
          destination: 'Norway',
          startDate: DateTime(2026, 12, 15),
        ),
      );
      await service.updateSettings(
        const AppSettings(remindersEnabled: true, reminderLeadDays: 3),
        now: now,
      );
      expect(scheduler.scheduled, isNotEmpty);

      await service.updateSettings(
        const AppSettings(remindersEnabled: false),
        now: now,
      );
      expect(scheduler.cancelAllCount, 2);
      expect(scheduler.scheduled, isEmpty);
      expect((await service.loadSettings()).remindersEnabled, isFalse);
    });

    test('updateSettings reschedules only future trips across mixed dates', () async {
      final now = DateTime(2026, 12, 5, 8, 0);
      final pastTrip = await tripDao.insert(
        Trip(
          name: 'Past',
          destination: 'Milan',
          startDate: DateTime(2026, 12, 1),
        ),
      );
      final futureTrip = await tripDao.insert(
        Trip(
          name: 'Future',
          destination: 'Nice',
          startDate: DateTime(2026, 12, 20),
        ),
      );

      await service.updateSettings(
        const AppSettings(
          remindersEnabled: true,
          reminderLeadDays: 7,
          eveningBeforeReminderEnabled: true,
        ),
        now: now,
      );

      expect(
        scheduler.scheduled.containsKey(
          ReminderService.leadNotificationId(pastTrip.id!),
        ),
        isFalse,
      );
      expect(
        scheduler.scheduled[ReminderService.leadNotificationId(futureTrip.id!)],
        DateTime(2026, 12, 13, 9, 0),
      );
      expect(
        scheduler.scheduled[
            ReminderService.eveningNotificationId(futureTrip.id!)],
        DateTime(2026, 12, 19, 19, 0),
      );
    });

    test('toggling eveningBeforeReminderEnabled preserves lead-time schedule', () async {
      final now = DateTime(2026, 12, 1, 8, 0);
      final trip = await tripDao.insert(
        Trip(
          name: 'Prague',
          destination: 'Czechia',
          startDate: DateTime(2026, 12, 15),
        ),
      );

      await service.updateSettings(
        const AppSettings(
          remindersEnabled: true,
          reminderLeadDays: 3,
          eveningBeforeReminderEnabled: true,
        ),
        now: now,
      );
      expect(scheduler.scheduled.length, 2);

      await service.updateSettings(
        const AppSettings(
          remindersEnabled: true,
          reminderLeadDays: 3,
          eveningBeforeReminderEnabled: false,
        ),
        now: now,
      );
      expect(
        scheduler.scheduled.keys,
        [ReminderService.leadNotificationId(trip.id!)],
      );
    });

    test('clearAllData cancels reminders even when no trips exist', () async {
      await service.clearAllData();
      expect(scheduler.cancelAllCount, 1);
      expect(await service.loadSettings(), const AppSettings());
    });
  });
}
