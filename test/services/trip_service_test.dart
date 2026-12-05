import 'package:flutter_test/flutter_test.dart';
import 'package:packmate/database/database_helper.dart';
import 'package:packmate/database/packing_list_dao.dart';
import 'package:packmate/database/settings_dao.dart';
import 'package:packmate/database/trip_dao.dart';
import 'package:packmate/models/app_settings.dart';
import 'package:packmate/models/travel_mode.dart';
import 'package:packmate/models/trip.dart';
import 'package:packmate/models/trip_status.dart';
import 'package:packmate/services/notification_scheduler.dart';
import 'package:packmate/services/reminder_service.dart';
import 'package:packmate/services/trip_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _FakeScheduler implements NotificationScheduler {
  final Map<int, DateTime> scheduled = {};
  final List<int> cancelled = [];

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
    cancelled.add(id);
    scheduled.remove(id);
  }

  @override
  Future<void> cancelAll() async {
    scheduled.clear();
  }
}

void main() {
  sqfliteFfiInit();

  group('TripService', () {
    late DatabaseHelper dbHelper;
    late TripDao tripDao;
    late PackingListDao listDao;
    late SettingsDao settingsDao;
    late _FakeScheduler scheduler;
    late TripService service;

    setUp(() {
      dbHelper = DatabaseHelper(
        databaseFactoryOverride: databaseFactoryFfi,
        pathOverride: inMemoryDatabasePath,
      );
      tripDao = TripDao(dbHelper);
      listDao = PackingListDao(dbHelper);
      settingsDao = SettingsDao(dbHelper);
      scheduler = _FakeScheduler();
      service = TripService(
        tripDao: tripDao,
        listDao: listDao,
        settingsDao: settingsDao,
        reminderService: ReminderService(scheduler),
      );
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('rejects invalid trip dates or blank fields on create and update', () async {
      await expectLater(
        service.createTrip(
          Trip(
            name: '  ',
            destination: 'Paris',
            startDate: DateTime(2026, 12, 10),
          ),
        ),
        throwsArgumentError,
      );

      await expectLater(
        service.createTrip(
          Trip(
            name: 'Paris',
            destination: 'France',
            startDate: DateTime(2026, 12, 10),
            endDate: DateTime(2026, 12, 9),
          ),
        ),
        throwsArgumentError,
      );
    });

    test('creates default empty list, schedules reminders, and cancels on delete', () async {
      final now = DateTime(2026, 12, 5, 8, 0);
      final created = await service.createTrip(
        Trip(
          name: 'Seoul',
          destination: 'South Korea',
          startDate: DateTime(2026, 12, 15),
          travelMode: TravelMode.flight,
        ),
        now: now,
      );

      final lists = await listDao.getForTrip(created.id!);
      expect(lists.length, 1);
      expect(lists.first.name, 'Main List');
      expect(
        scheduler.scheduled.containsKey(
          ReminderService.leadNotificationId(created.id!),
        ),
        isTrue,
      );

      await service.deleteTrip(created.id!);
      expect(await service.getTripById(created.id!), isNull);
      expect(await listDao.getForTrip(created.id!), isEmpty);
      expect(
        scheduler.cancelled,
        containsAll([
          ReminderService.leadNotificationId(created.id!),
          ReminderService.eveningNotificationId(created.id!),
        ]),
      );
    });

    test('getUpcomingTrips and getNextTrip skip past trips and sort soonest', () async {
      final now = DateTime(2026, 12, 5, 9, 0);
      await service.createTrip(
        Trip(
          name: 'Past',
          destination: 'Rome',
          startDate: DateTime(2026, 12, 1),
          endDate: DateTime(2026, 12, 3),
        ),
        now: now,
      );
      await service.createTrip(
        Trip(
          name: 'Day 20',
          destination: 'Lisbon',
          startDate: DateTime(2026, 12, 25),
        ),
        now: now,
      );
      await service.createTrip(
        Trip(
          name: 'Day 4',
          destination: 'Vienna',
          startDate: DateTime(2026, 12, 9),
        ),
        now: now,
      );

      final next = await service.getNextTrip(now: now);
      expect(next?.name, 'Day 4');

      final upcoming7 = await service.getUpcomingTrips(7, now: now);
      expect(upcoming7.map((t) => t.name), ['Day 4']);

      final upcoming30 = await service.getUpcomingTrips(30, now: now);
      expect(upcoming30.map((t) => t.name), ['Day 4', 'Day 20']);
    });

    test('updateTrip reschedules reminders when start date changes', () async {
      final now = DateTime(2026, 12, 1, 8, 0);
      final trip = await service.createTrip(
        Trip(
          name: 'Prague',
          destination: 'Czechia',
          startDate: DateTime(2026, 12, 10),
        ),
        now: now,
      );
      final updated = await service.updateTrip(
        trip.copyWith(startDate: DateTime(2026, 12, 14)),
        now: now,
      );
      expect(
        scheduler.scheduled[ReminderService.leadNotificationId(updated.id!)],
        DateTime(2026, 12, 11, 9, 0),
      );
    });

    test('createTrip with createDefaultList=false creates zero lists', () async {
      final created = await service.createTrip(
        Trip(
          name: 'Empty Trip',
          destination: 'Geneva',
          startDate: DateTime(2026, 12, 12),
        ),
        createDefaultList: false,
      );
      expect(await listDao.getForTrip(created.id!), isEmpty);
    });

    test('updateTrip rejects missing id and invalid end date', () async {
      await expectLater(
        service.updateTrip(
          Trip(
            name: 'No Id',
            destination: 'Lima',
            startDate: DateTime(2026, 12, 10),
          ),
        ),
        throwsArgumentError,
      );

      final created = await service.createTrip(
        Trip(
          name: 'Valid',
          destination: 'Lima',
          startDate: DateTime(2026, 12, 10),
        ),
      );
      await expectLater(
        service.updateTrip(
          created.copyWith(endDate: DateTime(2026, 12, 5)),
        ),
        throwsArgumentError,
      );
    });

    test('getNextTrip prioritizes ongoing trip before later upcoming trip', () async {
      final now = DateTime(2026, 12, 5, 10, 0);
      await service.createTrip(
        Trip(
          name: 'Ongoing',
          destination: 'Chicago',
          startDate: DateTime(2026, 12, 3),
          endDate: DateTime(2026, 12, 6),
        ),
        now: now,
      );
      await service.createTrip(
        Trip(
          name: 'Upcoming',
          destination: 'Miami',
          startDate: DateTime(2026, 12, 8),
        ),
        now: now,
      );

      final next = await service.getNextTrip(now: now);
      expect(next?.name, 'Ongoing');
    });

    test('getNextTrip returns null when only past trips exist', () async {
      final now = DateTime(2026, 12, 5, 10, 0);
      await service.createTrip(
        Trip(
          name: 'Old',
          destination: 'Oslo',
          startDate: DateTime(2026, 11, 1),
          endDate: DateTime(2026, 11, 3),
        ),
        now: now,
      );
      expect(await service.getNextTrip(now: now), isNull);
    });

    test('getTrips passes through search, mode, status, and descending order', () async {
      final now = DateTime(2026, 12, 5, 10, 0);
      await service.createTrip(
        Trip(
          name: 'Road 1',
          destination: 'Austin',
          startDate: DateTime(2026, 12, 10),
          travelMode: TravelMode.road,
        ),
        now: now,
      );
      await service.createTrip(
        Trip(
          name: 'Road 2',
          destination: 'Austin',
          startDate: DateTime(2026, 12, 20),
          travelMode: TravelMode.road,
        ),
        now: now,
      );

      final desc = await service.getTrips(
        query: 'austin',
        travelMode: TravelMode.road,
        status: TripStatus.upcoming,
        ascending: false,
        now: now,
      );
      expect(desc.map((t) => t.name), ['Road 2', 'Road 1']);
    });

    test('createTrip rejects blank destination', () async {
      await expectLater(
        service.createTrip(
          Trip(
            name: 'Valid Name',
            destination: '   ',
            startDate: DateTime(2026, 12, 10),
          ),
        ),
        throwsArgumentError,
      );
    });

    test('createTrip skips scheduling reminders when settings disable them', () async {
      await settingsDao.save(const AppSettings(remindersEnabled: false));
      final now = DateTime(2026, 12, 5, 8, 0);
      await service.createTrip(
        Trip(
          name: 'Quiet Trip',
          destination: 'Lisbon',
          startDate: DateTime(2026, 12, 15),
        ),
        now: now,
      );
      expect(scheduler.scheduled, isEmpty);
    });

    test('updateTrip preserves createdAt while updating updatedAt', () async {
      final t1 = DateTime(2026, 12, 1, 9, 0);
      final t2 = DateTime(2026, 12, 3, 15, 0);
      final created = await service.createTrip(
        Trip(
          name: 'Original',
          destination: 'Bern',
          startDate: DateTime(2026, 12, 20),
        ),
        now: t1,
      );
      final updated = await service.updateTrip(
        created.copyWith(name: 'Updated'),
        now: t2,
      );
      expect(updated.createdAt, t1);
      expect(updated.updatedAt, t2);
      final reloaded = await service.getTripById(created.id!);
      expect(reloaded?.name, 'Updated');
      expect(reloaded?.updatedAt, t2);
    });

    test('getUpcomingTrips includes trips starting today and exactly at window end', () async {
      final now = DateTime(2026, 12, 5, 11, 0);
      await service.createTrip(
        Trip(name: 'Today', destination: 'A', startDate: DateTime(2026, 12, 5)),
        now: now,
      );
      await service.createTrip(
        Trip(name: 'Day 7', destination: 'B', startDate: DateTime(2026, 12, 12)),
        now: now,
      );
      await service.createTrip(
        Trip(name: 'Day 8', destination: 'C', startDate: DateTime(2026, 12, 13)),
        now: now,
      );

      final upcoming7 = await service.getUpcomingTrips(7, now: now);
      expect(upcoming7.map((t) => t.name), ['Today', 'Day 7']);
    });
  });
}
