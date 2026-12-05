import 'package:flutter_test/flutter_test.dart';
import 'package:packmate/database/database_helper.dart';
import 'package:packmate/database/database_schema.dart';
import 'package:packmate/models/item_priority.dart';
import 'package:packmate/models/packing_category.dart';
import 'package:packmate/models/packing_item.dart';
import 'package:packmate/models/packing_list.dart';
import 'package:packmate/models/trip.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('DatabaseHelper', () {
    late DatabaseHelper helper;

    setUp(() {
      helper = DatabaseHelper(
        databaseFactoryOverride: databaseFactoryFfi,
        pathOverride: inMemoryDatabasePath,
      );
    });

    tearDown(() async {
      await helper.close();
    });

    test('starts completely empty with no seeded demo data', () async {
      final db = await helper.database;
      final trips = await db.query(DatabaseSchema.tableTrips);
      final lists = await db.query(DatabaseSchema.tablePackingLists);
      final items = await db.query(DatabaseSchema.tablePackingItems);
      final settings = await db.query(DatabaseSchema.tableSettings);

      expect(trips, isEmpty);
      expect(lists, isEmpty);
      expect(items, isEmpty);
      expect(settings, isEmpty);
    });

    test('cascades deletes from trip to packing lists and items', () async {
      final db = await helper.database;
      final tripId = await db.insert(
        DatabaseSchema.tableTrips,
        Trip(
          name: 'Seoul',
          destination: 'South Korea',
          startDate: DateTime(2026, 12, 15),
        ).toMap(),
      );
      final listId = await db.insert(
        DatabaseSchema.tablePackingLists,
        PackingList(tripId: tripId, name: 'Main').toMap(),
      );
      await db.insert(
        DatabaseSchema.tablePackingItems,
        PackingItem(
          listId: listId,
          tripId: tripId,
          name: 'Adapter',
          category: PackingCategory.tech,
          priority: ItemPriority.essential,
        ).toMap(),
      );

      await db.delete(
        DatabaseSchema.tableTrips,
        where: 'id = ?',
        whereArgs: [tripId],
      );

      expect(await db.query(DatabaseSchema.tablePackingLists), isEmpty);
      expect(await db.query(DatabaseSchema.tablePackingItems), isEmpty);
    });

    test('clearAllData removes rows across all tables', () async {
      final db = await helper.database;
      final tripId = await db.insert(
        DatabaseSchema.tableTrips,
        Trip(
          name: 'Lisbon',
          destination: 'Portugal',
          startDate: DateTime(2026, 12, 20),
        ).toMap(),
      );
      final listId = await db.insert(
        DatabaseSchema.tablePackingLists,
        PackingList(tripId: tripId, name: 'Carry-on').toMap(),
      );
      await db.insert(
        DatabaseSchema.tablePackingItems,
        PackingItem(listId: listId, tripId: tripId, name: 'Passport').toMap(),
      );
      await db.insert(DatabaseSchema.tableSettings, {
        'key': 'reminders_enabled',
        'value': '0',
      });

      await helper.clearAllData();

      expect(await db.query(DatabaseSchema.tableTrips), isEmpty);
      expect(await db.query(DatabaseSchema.tablePackingLists), isEmpty);
      expect(await db.query(DatabaseSchema.tablePackingItems), isEmpty);
      expect(await db.query(DatabaseSchema.tableSettings), isEmpty);
    });
  });
}
