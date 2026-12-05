import 'package:flutter_test/flutter_test.dart';
import 'package:packmate/database/database_helper.dart';
import 'package:packmate/database/packing_item_dao.dart';
import 'package:packmate/database/packing_list_dao.dart';
import 'package:packmate/database/trip_dao.dart';
import 'package:packmate/models/item_priority.dart';
import 'package:packmate/models/packing_category.dart';
import 'package:packmate/models/packing_item.dart';
import 'package:packmate/models/trip.dart';
import 'package:packmate/services/packing_service.dart';
import 'package:packmate/services/template_catalog.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('PackingService', () {
    late DatabaseHelper dbHelper;
    late TripDao tripDao;
    late PackingListDao listDao;
    late PackingItemDao itemDao;
    late PackingService service;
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
      service = PackingService(listDao: listDao, itemDao: itemDao);

      final trip = await tripDao.insert(
        Trip(
          name: 'Montreal',
          destination: 'Canada',
          startDate: DateTime(2026, 12, 16),
        ),
      );
      tripId = trip.id!;
      final list = await service.createList(tripId, 'Main List');
      listId = list.id!;
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('validates blank list names, blank item names, and quantity < 1', () async {
      await expectLater(service.createList(tripId, '  '), throwsArgumentError);
      await expectLater(
        service.addItem(PackingItem(listId: listId, tripId: tripId, name: ' ')),
        throwsArgumentError,
      );
      await expectLater(
        service.addItem(
          PackingItem(
            listId: listId,
            tripId: tripId,
            name: 'Socks',
            quantity: 0,
          ),
        ),
        throwsArgumentError,
      );
    });

    test('toggles, updates, deletes items and recomputes live progress', () async {
      final a = await service.addItem(
        PackingItem(
          listId: listId,
          tripId: tripId,
          name: 'Passport',
          category: PackingCategory.documents,
          priority: ItemPriority.essential,
        ),
      );
      final b = await service.addItem(
        PackingItem(
          listId: listId,
          tripId: tripId,
          name: 'Coat',
          category: PackingCategory.clothes,
        ),
      );

      final toggled = await service.toggleItemPacked(a);
      expect(toggled.isPacked, isTrue);
      expect((await service.getListProgress(listId)).percent, 50);

      await service.deleteItem(b.id!);
      final progress = await service.getTripProgress(tripId);
      expect(progress.packedCount, 1);
      expect(progress.totalCount, 1);
      expect(progress.isComplete, isTrue);
    });

    test('applies template into list, groups by category, packs all, and resets', () async {
      final template = TemplateCatalog.findById('weekend_trip')!;
      final copied = await service.applyTemplate(
        tripId: tripId,
        listId: listId,
        template: template,
      );
      expect(copied.length, template.items.length);
      expect(copied.every((i) => !i.isPacked), isTrue);

      // Copied items can be edited freely
      final first = copied.first;
      await service.updateItem(first.copyWith(quantity: 5));
      expect((await service.getItemsForList(listId)).first.quantity, 5);

      final items = await service.getItemsForList(listId);
      final grouped = service.groupByCategory(items);
      expect(grouped.containsKey(PackingCategory.clothes), isTrue);
      expect(grouped.containsKey(PackingCategory.medicines), isFalse);

      await service.packAllInCategory(listId, PackingCategory.clothes);
      final clothesAfter = await service.getItemsForList(
        listId,
        category: PackingCategory.clothes,
      );
      expect(clothesAfter.every((i) => i.isPacked), isTrue);

      await service.resetList(listId);
      final progressAfterReset = await service.getListProgress(listId);
      expect(progressAfterReset.packedCount, 0);
      expect(progressAfterReset.totalCount, template.items.length);
    });
  });
}
