import 'package:flutter_test/flutter_test.dart';
import 'package:packmate/database/database_helper.dart';
import 'package:packmate/database/trip_dao.dart';
import 'package:packmate/models/travel_mode.dart';
import 'package:packmate/models/trip.dart';
import 'package:packmate/models/trip_status.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('TripDao', () {
    late DatabaseHelper dbHelper;
    late TripDao dao;

    setUp(() {
      dbHelper = DatabaseHelper(
        databaseFactoryOverride: databaseFactoryFfi,
        pathOverride: inMemoryDatabasePath,
      );
      dao = TripDao(dbHelper);
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('inserts, reads, updates, and deletes trips', () async {
      final inserted = await dao.insert(
        Trip(
          name: 'Kyoto Escape',
          destination: 'Kyoto',
          startDate: DateTime(2026, 12, 15),
          endDate: DateTime(2026, 12, 20),
          travelMode: TravelMode.train,
          notes: 'JR Pass',
        ),
      );
      expect(inserted.id, isNotNull);

      final fetched = await dao.getById(inserted.id!);
      expect(fetched, inserted);

      final updated = inserted.copyWith(name: 'Kyoto Autumn', notes: 'Updated');
      expect(await dao.update(updated), 1);
      expect((await dao.getById(inserted.id!))?.name, 'Kyoto Autumn');

      expect(await dao.delete(inserted.id!), 1);
      expect(await dao.getById(inserted.id!), isNull);
    });

    test('getAll sorts trips by startDate ascending or descending', () async {
      await dao.insert(
        Trip(
          name: 'Later',
          destination: 'Berlin',
          startDate: DateTime(2026, 12, 25),
        ),
      );
      await dao.insert(
        Trip(
          name: 'Sooner',
          destination: 'Munich',
          startDate: DateTime(2026, 12, 10),
        ),
      );

      final asc = await dao.getAll(ascending: true);
      expect(asc.map((t) => t.name), ['Sooner', 'Later']);

      final desc = await dao.getAll(ascending: false);
      expect(desc.map((t) => t.name), ['Later', 'Sooner']);
    });

    test('queryTrips filters by search text, travelMode, and status', () async {
      final now = DateTime(2026, 12, 5, 12, 0);
      await dao.insert(
        Trip(
          name: 'Winter Ski',
          destination: 'Aspen',
          startDate: DateTime(2026, 12, 10),
          travelMode: TravelMode.road,
        ),
      );
      await dao.insert(
        Trip(
          name: 'Client Summit',
          destination: 'Boston',
          startDate: DateTime(2026, 12, 4),
          endDate: DateTime(2026, 12, 6),
          travelMode: TravelMode.flight,
        ),
      );
      await dao.insert(
        Trip(
          name: 'Autumn Break',
          destination: 'Boston Harbor',
          startDate: DateTime(2026, 11, 1),
          endDate: DateTime(2026, 11, 3),
          travelMode: TravelMode.flight,
        ),
      );

      final byDest = await dao.queryTrips(query: 'boston', now: now);
      expect(byDest.length, 2);

      final byModeAndStatus = await dao.queryTrips(
        query: 'boston',
        travelMode: TravelMode.flight,
        status: TripStatus.ongoing,
        now: now,
      );
      expect(byModeAndStatus.map((t) => t.name), ['Client Summit']);

      final pastOnly = await dao.queryTrips(status: TripStatus.past, now: now);
      expect(pastOnly.map((t) => t.name), ['Autumn Break']);
    });

    test('getUpcomingWithinDays returns trips inside 7 and 30 day windows', () async {
      final now = DateTime(2026, 12, 5);
      await dao.insert(
        Trip(
          name: 'Yesterday',
          destination: 'A',
          startDate: DateTime(2026, 12, 4),
        ),
      );
      await dao.insert(
        Trip(
          name: 'Today',
          destination: 'B',
          startDate: DateTime(2026, 12, 5),
        ),
      );
      await dao.insert(
        Trip(
          name: 'Day 7',
          destination: 'C',
          startDate: DateTime(2026, 12, 12),
        ),
      );
      await dao.insert(
        Trip(
          name: 'Day 20',
          destination: 'D',
          startDate: DateTime(2026, 12, 25),
        ),
      );
      await dao.insert(
        Trip(
          name: 'Day 45',
          destination: 'E',
          startDate: DateTime(2027, 1, 19),
        ),
      );

      final within7 = await dao.getUpcomingWithinDays(7, now: now);
      expect(within7.map((t) => t.name), ['Today', 'Day 7']);

      final within30 = await dao.getUpcomingWithinDays(30, now: now);
      expect(within30.map((t) => t.name), ['Today', 'Day 7', 'Day 20']);
    });
  });
}
