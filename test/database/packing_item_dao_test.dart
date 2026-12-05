import 'package:flutter_test/flutter_test.dart';
import 'package:packmate/database/database_helper.dart';
import 'package:packmate/database/packing_item_dao.dart';
import 'package:packmate/database/packing_list_dao.dart';
import 'package:packmate/database/trip_dao.dart';
import 'package:packmate/models/item_priority.dart';
import 'package:packmate/models/packing_category.dart';
import 'package:packmate/models/packing_item.dart';
import 'package:packmate/models/packing_list.dart';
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
  });
}
