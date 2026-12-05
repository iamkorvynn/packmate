import 'package:flutter_test/flutter_test.dart';
import 'package:packmate/database/database_helper.dart';
import 'package:packmate/database/packing_item_dao.dart';
import 'package:packmate/database/packing_list_dao.dart';
import 'package:packmate/database/trip_dao.dart';
import 'package:packmate/models/packing_category.dart';
import 'package:packmate/models/packing_item.dart';
import 'package:packmate/models/packing_list.dart';
import 'package:packmate/models/trip.dart';
import 'package:packmate/models/trip_status.dart';
import 'package:packmate/services/stats_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('StatsService', () {
    late DatabaseHelper dbHelper;
    late TripDao tripDao;
    late PackingListDao listDao;
    late PackingItemDao itemDao;
    late StatsService service;

    setUp(() {
      dbHelper = DatabaseHelper(
        databaseFactoryOverride: databaseFactoryFfi,
        pathOverride: inMemoryDatabasePath,
      );
      tripDao = TripDao(dbHelper);
      listDao = PackingListDao(dbHelper);
      itemDao = PackingItemDao(dbHelper);
      service = StatsService(tripDao: tripDao, itemDao: itemDao);
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('returns empty stats when database has no trips or items', () async {
      final stats = await service.computeStats(now: DateTime(2026, 12, 5));
      expect(stats.totalTrips, 0);
      expect(stats.completedTrips, 0);
      expect(stats.upcomingTrips, 0);
      expect(stats.ongoingTrips, 0);
      expect(stats.totalItemsPacked, 0);
      expect(stats.overallCompletionPercent, 0);
      expect(stats.mostVisitedDestination, isNull);
      expect(stats.itemsPackedByCategory, isEmpty);
      expect(stats.monthlyTripCounts, isEmpty);
    });

    test('computes trip status counts, packing percent, and category totals', () async {
      final now = DateTime(2026, 12, 5, 12, 0);
      final pastTrip = await tripDao.insert(
        Trip(
          name: 'Past Tokyo',
          destination: 'Tokyo',
          startDate: DateTime(2026, 11, 10),
          endDate: DateTime(2026, 11, 15),
        ),
      );
      final ongoingTrip = await tripDao.insert(
        Trip(
          name: 'Current NYC',
          destination: 'New York',
          startDate: DateTime(2026, 12, 4),
          endDate: DateTime(2026, 12, 6),
        ),
      );
      final upcomingTrip = await tripDao.insert(
        Trip(
          name: 'Next Tokyo',
          destination: 'tokyo',
          startDate: DateTime(2026, 12, 20),
        ),
      );

      final list1 = await listDao.insert(
        PackingList(tripId: pastTrip.id!, name: 'Main'),
      );
      final list2 = await listDao.insert(
        PackingList(tripId: ongoingTrip.id!, name: 'Main'),
      );
      await listDao.insert(
        PackingList(tripId: upcomingTrip.id!, name: 'Main'),
      );

      await itemDao.insertBatch([
        PackingItem(
          listId: list1.id!,
          tripId: pastTrip.id!,
          name: 'Jacket',
          category: PackingCategory.clothes,
          isPacked: true,
        ),
        PackingItem(
          listId: list1.id!,
          tripId: pastTrip.id!,
          name: 'Shoes',
          category: PackingCategory.clothes,
          isPacked: true,
        ),
        PackingItem(
          listId: list2.id!,
          tripId: ongoingTrip.id!,
          name: 'Laptop',
          category: PackingCategory.tech,
          isPacked: true,
        ),
        PackingItem(
          listId: list2.id!,
          tripId: ongoingTrip.id!,
          name: 'Passport',
          category: PackingCategory.documents,
          isPacked: false,
        ),
      ]);

      final stats = await service.computeStats(now: now);
      expect(stats.totalTrips, 3);
      expect(stats.completedTrips, 1);
      expect(stats.ongoingTrips, 1);
      expect(stats.upcomingTrips, 1);
      expect(stats.totalItems, 4);
      expect(stats.totalItemsPacked, 3);
      expect(stats.overallCompletionPercent, 75);
      expect(stats.mostVisitedDestination, 'Tokyo');
      expect(stats.mostVisitedDestinationCount, 2);
      expect(stats.itemsPackedByCategory[PackingCategory.clothes], 2);
      expect(stats.itemsPackedByCategory[PackingCategory.tech], 1);
      expect(stats.monthlyTripCounts.length, 2);
      expect(stats.monthlyTripCounts[0].monthStart, DateTime(2026, 11, 1));
      expect(stats.monthlyTripCounts[0].tripCount, 1);
      expect(stats.monthlyTripCounts[1].monthStart, DateTime(2026, 12, 1));
      expect(stats.monthlyTripCounts[1].tripCount, 2);
    });

    test('breaks destination ties alphabetically and updates live on delete', () async {
      final now = DateTime(2026, 12, 5);
      final zurich = await tripDao.insert(
        Trip(
          name: 'Trip Z',
          destination: 'Zurich',
          startDate: DateTime(2026, 12, 10),
        ),
      );
      await tripDao.insert(
        Trip(
          name: 'Trip B',
          destination: 'Berlin',
          startDate: DateTime(2027, 1, 5),
        ),
      );

      var stats = await service.computeStats(now: now);
      expect(stats.mostVisitedDestination, 'Berlin');
      expect(stats.mostVisitedDestinationCount, 1);

      await tripDao.delete(zurich.id!);
      stats = await service.computeStats(now: now);
      expect(stats.totalTrips, 1);
      expect(stats.monthlyTripCounts.length, 1);
      expect(stats.monthlyTripCounts.first.monthStart, DateTime(2027, 1, 1));
    });

    test('computes 0% completion when trips have only unpacked items', () async {
      final now = DateTime(2026, 12, 5);
      final trip = await tripDao.insert(
        Trip(
          name: 'Seoul',
          destination: 'South Korea',
          startDate: DateTime(2026, 12, 20),
        ),
      );
      final list = await listDao.insert(
        PackingList(tripId: trip.id!, name: 'Main'),
      );
      await itemDao.insert(
        PackingItem(
          listId: list.id!,
          tripId: trip.id!,
          name: 'Adapter',
          category: PackingCategory.tech,
          isPacked: false,
        ),
      );

      final stats = await service.computeStats(now: now);
      expect(stats.totalItems, 1);
      expect(stats.totalItemsPacked, 0);
      expect(stats.overallCompletionPercent, 0);
      expect(stats.itemsPackedByCategory, isEmpty);
    });

    test('aggregates multiple trips in the same month chronologically across years', () async {
      final now = DateTime(2026, 12, 5);
      await tripDao.insert(
        Trip(name: 'Jan 27', destination: 'A', startDate: DateTime(2027, 1, 10)),
      );
      await tripDao.insert(
        Trip(name: 'Dec 26 A', destination: 'B', startDate: DateTime(2026, 12, 1)),
      );
      await tripDao.insert(
        Trip(name: 'Dec 26 B', destination: 'C', startDate: DateTime(2026, 12, 28)),
      );

      final stats = await service.computeStats(now: now);
      expect(stats.monthlyTripCounts.length, 2);
      expect(stats.monthlyTripCounts[0].monthLabel, 'December 2026');
      expect(stats.monthlyTripCounts[0].tripCount, 2);
      expect(stats.monthlyTripCounts[1].monthLabel, 'January 2027');
      expect(stats.monthlyTripCounts[1].tripCount, 1);
    });

    test('countByStatus tallies upcoming, ongoing, and past trips cleanly', () {
      final now = DateTime(2026, 12, 5, 10, 0);
      final counts = StatsService.countByStatus([
        Trip(name: 'P', destination: 'A', startDate: DateTime(2026, 11, 1)),
        Trip(name: 'O', destination: 'B', startDate: DateTime(2026, 12, 5)),
        Trip(name: 'U1', destination: 'C', startDate: DateTime(2026, 12, 8)),
        Trip(name: 'U2', destination: 'D', startDate: DateTime(2026, 12, 12)),
      ], now: now);
      expect(counts[TripStatus.past], 1);
      expect(counts[TripStatus.ongoing], 1);
      expect(counts[TripStatus.upcoming], 2);
    });

    test('normalizes destination whitespace and casing when counting most visited', () async {
      final now = DateTime(2026, 12, 5);
      await tripDao.insert(
        Trip(name: 'T1', destination: '  Paris ', startDate: DateTime(2026, 12, 10)),
      );
      await tripDao.insert(
        Trip(name: 'T2', destination: 'paris', startDate: DateTime(2026, 12, 18)),
      );
      await tripDao.insert(
        Trip(name: 'T3', destination: 'London', startDate: DateTime(2026, 12, 24)),
      );

      final stats = await service.computeStats(now: now);
      expect(stats.mostVisitedDestination, 'Paris');
      expect(stats.mostVisitedDestinationCount, 2);
    });

    test('countByStatus returns zero counts for empty trip list', () {
      final counts = StatsService.countByStatus(const [], now: DateTime(2026, 12, 5));
      expect(counts[TripStatus.past], 0);
      expect(counts[TripStatus.ongoing], 0);
      expect(counts[TripStatus.upcoming], 0);
    });

    test('aggregates packed items across multiple lists on the same trip', () async {
      final now = DateTime(2026, 12, 5);
      final trip = await tripDao.insert(
        Trip(name: 'Multi', destination: 'Rome', startDate: DateTime(2026, 12, 12)),
      );
      final listA = await listDao.insert(PackingList(tripId: trip.id!, name: 'Carry-on'));
      final listB = await listDao.insert(PackingList(tripId: trip.id!, name: 'Checked'));

      await itemDao.insertBatch([
        PackingItem(
          listId: listA.id!,
          tripId: trip.id!,
          name: 'Passport',
          category: PackingCategory.documents,
          isPacked: true,
        ),
        PackingItem(
          listId: listB.id!,
          tripId: trip.id!,
          name: 'Boots',
          category: PackingCategory.clothes,
          isPacked: true,
        ),
        PackingItem(
          listId: listB.id!,
          tripId: trip.id!,
          name: 'Charger',
          category: PackingCategory.tech,
          isPacked: false,
        ),
      ]);

      final stats = await service.computeStats(now: now);
      expect(stats.totalItems, 3);
      expect(stats.totalItemsPacked, 2);
      expect(stats.overallCompletionPercent, 67);
    });

    test('reports 100% completion across multiple trips and categories', () async {
      final now = DateTime(2026, 12, 5);
      final t1 = await tripDao.insert(
        Trip(name: 'T1', destination: 'Oslo', startDate: DateTime(2026, 12, 10)),
      );
      final t2 = await tripDao.insert(
        Trip(name: 'T2', destination: 'Oslo', startDate: DateTime(2026, 12, 20)),
      );
      final l1 = await listDao.insert(PackingList(tripId: t1.id!, name: 'Main'));
      final l2 = await listDao.insert(PackingList(tripId: t2.id!, name: 'Main'));

      await itemDao.insertBatch([
        PackingItem(
          listId: l1.id!,
          tripId: t1.id!,
          name: 'First Aid',
          category: PackingCategory.medicines,
          isPacked: true,
        ),
        PackingItem(
          listId: l2.id!,
          tripId: t2.id!,
          name: 'Trail Mix',
          category: PackingCategory.foodAndSnacks,
          isPacked: true,
        ),
      ]);

      final stats = await service.computeStats(now: now);
      expect(stats.overallCompletionPercent, 100);
      expect(stats.itemsPackedByCategory[PackingCategory.medicines], 1);
      expect(stats.itemsPackedByCategory[PackingCategory.foodAndSnacks], 1);
    });
  });
}
