import 'package:flutter_test/flutter_test.dart';
import 'package:packmate/database/database_helper.dart';
import 'package:packmate/database/packing_list_dao.dart';
import 'package:packmate/database/trip_dao.dart';
import 'package:packmate/models/packing_list.dart';
import 'package:packmate/models/trip.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('PackingListDao', () {
    late DatabaseHelper dbHelper;
    late TripDao tripDao;
    late PackingListDao listDao;

    setUp(() {
      dbHelper = DatabaseHelper(
        databaseFactoryOverride: databaseFactoryFfi,
        pathOverride: inMemoryDatabasePath,
      );
      tripDao = TripDao(dbHelper);
      listDao = PackingListDao(dbHelper);
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('creates, lists per trip, updates, and deletes packing lists', () async {
      final trip = await tripDao.insert(
        Trip(
          name: 'Oslo',
          destination: 'Norway',
          startDate: DateTime(2026, 12, 18),
        ),
      );

      final mainList = await listDao.insert(
        PackingList(tripId: trip.id!, name: 'Main Suitcase'),
      );
      final carryOn = await listDao.insert(
        PackingList(tripId: trip.id!, name: 'Carry-on'),
      );

      final lists = await listDao.getForTrip(trip.id!);
      expect(lists.map((l) => l.name), ['Main Suitcase', 'Carry-on']);

      await listDao.update(carryOn.copyWith(name: 'Backpack'));
      expect((await listDao.getById(carryOn.id!))?.name, 'Backpack');

      await listDao.delete(mainList.id!);
      final remaining = await listDao.getForTrip(trip.id!);
      expect(remaining.map((l) => l.name), ['Backpack']);
    });

    test('getById returns null for unknown id and empty trip returns empty list', () async {
      expect(await listDao.getById(404), isNull);
      expect(await listDao.getForTrip(404), isEmpty);
      expect(await listDao.delete(404), 0);
    });

    test('update throws ArgumentError when packing list has no id', () async {
      final unsaved = PackingList(tripId: 1, name: 'No ID');
      await expectLater(listDao.update(unsaved), throwsArgumentError);
    });

    test('isolates lists between different trips', () async {
      final tripA = await tripDao.insert(
        Trip(
          name: 'Trip A',
          destination: 'Rome',
          startDate: DateTime(2026, 12, 10),
        ),
      );
      final tripB = await tripDao.insert(
        Trip(
          name: 'Trip B',
          destination: 'Paris',
          startDate: DateTime(2026, 12, 12),
        ),
      );

      await listDao.insert(PackingList(tripId: tripA.id!, name: 'Bag A'));
      await listDao.insert(PackingList(tripId: tripB.id!, name: 'Bag B'));

      expect((await listDao.getForTrip(tripA.id!)).map((l) => l.name), ['Bag A']);
      expect((await listDao.getForTrip(tripB.id!)).map((l) => l.name), ['Bag B']);
    });
  });
}
