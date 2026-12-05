import 'package:flutter_test/flutter_test.dart';
import 'package:packmate/database/database_helper.dart';
import 'package:packmate/database/packing_item_dao.dart';
import 'package:packmate/database/packing_list_dao.dart';
import 'package:packmate/database/trip_dao.dart';
import 'package:packmate/models/item_priority.dart';
import 'package:packmate/models/packing_category.dart';
import 'package:packmate/models/packing_item.dart';
import 'package:packmate/models/packing_list.dart';
import 'package:packmate/models/packing_progress.dart';
import 'package:packmate/models/trip.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('PackingItemDao', () {
    late DatabaseHelper dbHelper;
    late TripDao tripDao;
    late PackingListDao listDao;
    late PackingItemDao itemDao;
    late int tripId;
    late int listId;

    setUp(() async {
      dbHelper = DatabaseHelper(
        databaseFactoryOverride: databaseFactoryFfi,
        pathOverride: inMemoryDatabasePath,
      );
      tripDao = TripDao(dbHelper);
      listDao = PackingListDao(dbHelper);
      itemDao = PackingItemDao(dbHelper);

      final trip = await tripDao.insert(
        Trip(
          name: 'Barcelona',
          destination: 'Spain',
          startDate: DateTime(2026, 12, 22),
        ),
      );
      tripId = trip.id!;
      final list = await listDao.insert(
        PackingList(tripId: tripId, name: 'Main Bag'),
      );
      listId = list.id!;
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('inserts, updates, toggles packed state, and deletes items', () async {
      final inserted = await itemDao.insert(
        PackingItem(
          listId: listId,
          tripId: tripId,
          name: 'Sunglasses',
          category: PackingCategory.other,
          quantity: 1,
          priority: ItemPriority.niceToHave,
        ),
      );
      expect(inserted.id, isNotNull);

      await itemDao.setPacked(inserted.id!, true);
      expect((await itemDao.getById(inserted.id!))?.isPacked, isTrue);

      await itemDao.update(
        inserted.copyWith(name: 'Polarized Sunglasses', quantity: 2),
      );
      final updated = await itemDao.getById(inserted.id!);
      expect(updated?.name, 'Polarized Sunglasses');
      expect(updated?.quantity, 2);

      await itemDao.delete(inserted.id!);
      expect(await itemDao.getById(inserted.id!), isNull);
    });

    test('filters items by category, packed state, and search query', () async {
      await itemDao.insertBatch([
        PackingItem(
          listId: listId,
          tripId: tripId,
          name: 'T-shirts',
          category: PackingCategory.clothes,
          isPacked: true,
        ),
        PackingItem(
          listId: listId,
          tripId: tripId,
          name: 'Jeans',
          category: PackingCategory.clothes,
          isPacked: false,
        ),
        PackingItem(
          listId: listId,
          tripId: tripId,
          name: 'Phone Charger',
          category: PackingCategory.tech,
          isPacked: false,
        ),
      ]);

      final clothes = await itemDao.getForList(
        listId,
        category: PackingCategory.clothes,
      );
      expect(clothes.length, 2);

      final unpackedClothes = await itemDao.getForList(
        listId,
        category: PackingCategory.clothes,
        isPacked: false,
      );
      expect(unpackedClothes.map((i) => i.name), ['Jeans']);

      final tripSearch = await itemDao.getForTrip(tripId, query: 'charger');
      expect(tripSearch.map((i) => i.name), ['Phone Charger']);
    });

    test('computes live list, trip, and overall progress after edits and deletes', () async {
      final secondList = await listDao.insert(
        PackingList(tripId: tripId, name: 'Carry-on'),
      );
      final inserted = await itemDao.insertBatch([
        PackingItem(
          listId: listId,
          tripId: tripId,
          name: 'Shirt',
          category: PackingCategory.clothes,
          isPacked: true,
        ),
        PackingItem(
          listId: listId,
          tripId: tripId,
          name: 'Pants',
          category: PackingCategory.clothes,
          isPacked: false,
        ),
        PackingItem(
          listId: secondList.id!,
          tripId: tripId,
          name: 'Passport',
          category: PackingCategory.documents,
          isPacked: false,
        ),
      ]);

      var listProgress = await itemDao.getListProgress(listId);
      expect(listProgress.packedCount, 1);
      expect(listProgress.totalCount, 2);

      var tripProgress = await itemDao.getTripProgress(tripId);
      expect(tripProgress.packedCount, 1);
      expect(tripProgress.totalCount, 3);

      await itemDao.packAllInCategory(listId, PackingCategory.clothes);
      listProgress = await itemDao.getListProgress(listId);
      expect(listProgress.packedCount, 2);
      expect(listProgress.totalCount, 2);
      expect(listProgress.isComplete, isTrue);

      await itemDao.delete(inserted[0].id!);
      listProgress = await itemDao.getListProgress(listId);
      tripProgress = await itemDao.getTripProgress(tripId);
      expect(listProgress.packedCount, 1);
      expect(listProgress.totalCount, 1);
      expect(tripProgress.packedCount, 1);
      expect(tripProgress.totalCount, 2);

      final catCounts = await itemDao.getPackedCountByCategory();
      expect(catCounts[PackingCategory.clothes], 1);
      expect(catCounts[PackingCategory.documents], isNull);

      final tripMap = await itemDao.getAllTripProgressMap();
      expect(tripMap[tripId]?.packedCount, 1);
      expect(tripMap[tripId]?.totalCount, 2);

      await itemDao.resetList(listId);
      expect((await itemDao.getListProgress(listId)).packedCount, 0);
      expect((await itemDao.getOverallProgress()).packedCount, 0);
    });

    test('insertBatch handles empty list and assigns sequential ids', () async {
      expect(await itemDao.insertBatch(const []), isEmpty);

      final inserted = await itemDao.insertBatch([
        PackingItem(listId: listId, tripId: tripId, name: 'A'),
        PackingItem(listId: listId, tripId: tripId, name: 'B'),
      ]);
      expect(inserted, hasLength(2));
      expect(inserted[0].id, isNotNull);
      expect(inserted[1].id, greaterThan(inserted[0].id!));
    });

    test('getById returns null for unknown id and update throws without id', () async {
      expect(await itemDao.getById(9999), isNull);
      expect(await itemDao.delete(9999), 0);
      await expectLater(
        itemDao.update(
          PackingItem(listId: listId, tripId: tripId, name: 'No ID'),
        ),
        throwsArgumentError,
      );
    });

    test('getForList orders unpacked items before packed items and supports query', () async {
      await itemDao.insertBatch([
        PackingItem(
          listId: listId,
          tripId: tripId,
          name: 'Rain Jacket',
          category: PackingCategory.clothes,
          isPacked: true,
        ),
        PackingItem(
          listId: listId,
          tripId: tripId,
          name: 'Rain Boots',
          category: PackingCategory.clothes,
          isPacked: false,
        ),
      ]);

      final results = await itemDao.getForList(listId, query: '  RAIN ');
      expect(results.map((i) => i.name), ['Rain Boots', 'Rain Jacket']);

      final packedOnly = await itemDao.getForList(
        listId,
        isPacked: true,
        query: 'rain',
      );
      expect(packedOnly.map((i) => i.name), ['Rain Jacket']);
    });

    test('packAllInCategory and resetList do not affect other lists', () async {
      final secondList = await listDao.insert(
        PackingList(tripId: tripId, name: 'Second'),
      );
      await itemDao.insertBatch([
        PackingItem(
          listId: listId,
          tripId: tripId,
          name: 'Shirt',
          category: PackingCategory.clothes,
          isPacked: false,
        ),
        PackingItem(
          listId: secondList.id!,
          tripId: tripId,
          name: 'Socks',
          category: PackingCategory.clothes,
          isPacked: true,
        ),
      ]);

      await itemDao.packAllInCategory(listId, PackingCategory.clothes);
      expect((await itemDao.getListProgress(listId)).packedCount, 1);

      await itemDao.resetList(listId);
      expect((await itemDao.getListProgress(listId)).packedCount, 0);
      expect((await itemDao.getListProgress(secondList.id!)).packedCount, 1);
    });

    test('getForTrip searches across all lists for that trip only', () async {
      final list2 = await listDao.insert(
        PackingList(tripId: tripId, name: 'Daypack'),
      );
      final otherTrip = await tripDao.insert(
        Trip(
          name: 'Lisbon',
          destination: 'Portugal',
          startDate: DateTime(2026, 12, 28),
        ),
      );
      final otherList = await listDao.insert(
        PackingList(tripId: otherTrip.id!, name: 'Main'),
      );

      await itemDao.insertBatch([
        PackingItem(listId: listId, tripId: tripId, name: 'USB Hub'),
        PackingItem(listId: list2.id!, tripId: tripId, name: 'USB Cable'),
        PackingItem(listId: otherList.id!, tripId: otherTrip.id!, name: 'USB Drive'),
      ]);

      final tripMatches = await itemDao.getForTrip(tripId, query: 'usb');
      expect(tripMatches.map((i) => i.name), ['USB Hub', 'USB Cable']);
    });

    test('progress queries return PackingProgress.empty when no items exist', () async {
      expect(await itemDao.getListProgress(listId), PackingProgress.empty);
      expect(await itemDao.getTripProgress(tripId), PackingProgress.empty);
      expect(await itemDao.getOverallProgress(), PackingProgress.empty);
      expect(await itemDao.getAllTripProgressMap(), isEmpty);
      expect(await itemDao.getPackedCountByCategory(), isEmpty);
    });

    test('setPacked updates updatedAt timestamp while keeping item metadata', () async {
      final t1 = DateTime(2026, 12, 1, 8, 0);
      final t2 = DateTime(2026, 12, 2, 14, 30);
      final item = await itemDao.insert(
        PackingItem(
          listId: listId,
          tripId: tripId,
          name: 'Headphones',
          category: PackingCategory.tech,
          quantity: 2,
          priority: ItemPriority.essential,
          createdAt: t1,
          updatedAt: t1,
        ),
      );

      await itemDao.setPacked(item.id!, true, updatedAt: t2);
      final reloaded = await itemDao.getById(item.id!);
      expect(reloaded?.isPacked, isTrue);
      expect(reloaded?.updatedAt, t2);
      expect(reloaded?.quantity, 2);
      expect(reloaded?.priority, ItemPriority.essential);
    });

    test('getPackedCountByCategory counts packed items across multiple trips', () async {
      final trip2 = await tripDao.insert(
        Trip(name: 'Rome', destination: 'Italy', startDate: DateTime(2026, 12, 29)),
      );
      final list2 = await listDao.insert(
        PackingList(tripId: trip2.id!, name: 'Main'),
      );
      await itemDao.insertBatch([
        PackingItem(
          listId: listId,
          tripId: tripId,
          name: 'Aspirin',
          category: PackingCategory.medicines,
          isPacked: true,
        ),
        PackingItem(
          listId: list2.id!,
          tripId: trip2.id!,
          name: 'Bandages',
          category: PackingCategory.medicines,
          isPacked: true,
        ),
        PackingItem(
          listId: list2.id!,
          tripId: trip2.id!,
          name: 'Nuts',
          category: PackingCategory.foodAndSnacks,
          isPacked: false,
        ),
      ]);

      final counts = await itemDao.getPackedCountByCategory();
      expect(counts[PackingCategory.medicines], 2);
      expect(counts.containsKey(PackingCategory.foodAndSnacks), isFalse);
    });

    test('getForTrip returns all items when query is empty', () async {
      await itemDao.insertBatch([
        PackingItem(listId: listId, tripId: tripId, name: 'Visa'),
        PackingItem(listId: listId, tripId: tripId, name: 'Shoes'),
      ]);
      final all = await itemDao.getForTrip(tripId);
      expect(all.map((i) => i.name).toSet(), {'Visa', 'Shoes'});
    });
  });
}
