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

    test('renames and deletes packing lists and rejects invalid list edits', () async {
      final second = await service.createList(tripId, 'Carry-on');
      final renamed = await service.renameList(second, '  Cabin Bag  ');
      expect(renamed.name, 'Cabin Bag');

      final lists = await service.getListsForTrip(tripId);
      expect(lists.map((l) => l.name), ['Main List', 'Cabin Bag']);

      await expectLater(
        service.renameList(renamed, '   '),
        throwsArgumentError,
      );
      await service.deleteList(renamed.id!);
      expect((await service.getListsForTrip(tripId)).length, 1);
    });

    test('throws ArgumentError when updating or toggling items without id', () async {
      final unsaved = PackingItem(listId: listId, tripId: tripId, name: 'Hat');
      await expectLater(service.updateItem(unsaved), throwsArgumentError);
      await expectLater(service.toggleItemPacked(unsaved), throwsArgumentError);
    });

    test('updateItem rejects blank name or quantity < 1', () async {
      final item = await service.addItem(
        PackingItem(listId: listId, tripId: tripId, name: 'Gloves'),
      );
      await expectLater(
        service.updateItem(item.copyWith(name: ' ')),
        throwsArgumentError,
      );
      await expectLater(
        service.updateItem(item.copyWith(quantity: 0)),
        throwsArgumentError,
      );
    });

    test('toggleItemPacked toggles both packed -> unpacked -> packed', () async {
      final item = await service.addItem(
        PackingItem(listId: listId, tripId: tripId, name: 'Book'),
      );
      final packed = await service.toggleItemPacked(item);
      expect(packed.isPacked, isTrue);
      final unpacked = await service.toggleItemPacked(packed);
      expect(unpacked.isPacked, isFalse);
    });

    test('applyTemplate creates a list named after template when trip has none', () async {
      await service.deleteList(listId);
      expect(await service.getListsForTrip(tripId), isEmpty);

      final template = TemplateCatalog.findById('road_trip')!;
      final items = await service.applyTemplate(
        tripId: tripId,
        template: template,
      );
      expect(items.length, template.items.length);

      final lists = await service.getListsForTrip(tripId);
      expect(lists.length, 1);
      expect(lists.first.name, 'Road trip');
    });

    test('groupByCategory preserves canonical PackingCategory order', () {
      final items = [
        PackingItem(
          listId: listId,
          tripId: tripId,
          name: 'Snack',
          category: PackingCategory.foodAndSnacks,
        ),
        PackingItem(
          listId: listId,
          tripId: tripId,
          name: 'Shirt',
          category: PackingCategory.clothes,
        ),
        PackingItem(
          listId: listId,
          tripId: tripId,
          name: 'Passport',
          category: PackingCategory.documents,
        ),
      ];
      final grouped = service.groupByCategory(items);
      expect(grouped.keys.toList(), [
        PackingCategory.clothes,
        PackingCategory.documents,
        PackingCategory.foodAndSnacks,
      ]);
    });

    test('getItemsForTrip searches across all lists for the same trip', () async {
      final cabin = await service.createList(tripId, 'Cabin Bag');
      await service.addItem(
        PackingItem(listId: listId, tripId: tripId, name: 'Travel Pillow'),
      );
      await service.addItem(
        PackingItem(listId: cabin.id!, tripId: tripId, name: 'Travel Adapter'),
      );
      await service.addItem(
        PackingItem(listId: cabin.id!, tripId: tripId, name: 'Toothbrush'),
      );

      final matches = await service.getItemsForTrip(tripId, query: 'travel');
      expect(matches.map((i) => i.name).toSet(), {
        'Travel Pillow',
        'Travel Adapter',
      });
    });

    test('getItemsForList combines category, isPacked, and query filters', () async {
      await service.addItem(
        PackingItem(
          listId: listId,
          tripId: tripId,
          name: 'USB-C Cable',
          category: PackingCategory.tech,
          isPacked: false,
        ),
      );
      await service.addItem(
        PackingItem(
          listId: listId,
          tripId: tripId,
          name: 'USB-C Charger',
          category: PackingCategory.tech,
          isPacked: true,
        ),
      );
      await service.addItem(
        PackingItem(
          listId: listId,
          tripId: tripId,
          name: 'USB Fan',
          category: PackingCategory.other,
          isPacked: false,
        ),
      );

      final filtered = await service.getItemsForList(
        listId,
        category: PackingCategory.tech,
        isPacked: false,
        query: 'usb',
      );
      expect(filtered.map((i) => i.name), ['USB-C Cable']);
    });

    test('getAllTripProgressMap aggregates progress per trip independently', () async {
      final secondTrip = await tripDao.insert(
        Trip(
          name: 'Vienna',
          destination: 'Austria',
          startDate: DateTime(2026, 12, 22),
        ),
      );
      final secondList = await service.createList(secondTrip.id!, 'Carry-on');

      await service.addItem(
        PackingItem(listId: listId, tripId: tripId, name: 'Coat', isPacked: true),
      );
      await service.addItem(
        PackingItem(listId: listId, tripId: tripId, name: 'Boots', isPacked: false),
      );
      await service.addItem(
        PackingItem(
          listId: secondList.id!,
          tripId: secondTrip.id!,
          name: 'Passport',
          isPacked: true,
        ),
      );

      final map = await service.getAllTripProgressMap();
      expect(map[tripId]?.packedCount, 1);
      expect(map[tripId]?.totalCount, 2);
      expect(map[secondTrip.id!]?.packedCount, 1);
      expect(map[secondTrip.id!]?.totalCount, 1);
      expect(map[secondTrip.id!]?.isComplete, isTrue);
    });

    test('packAllInCategory and resetList stay scoped to target list and category', () async {
      final otherList = await service.createList(tripId, 'Daypack');
      await service.addItem(
        PackingItem(
          listId: listId,
          tripId: tripId,
          name: 'T-shirt',
          category: PackingCategory.clothes,
        ),
      );
      await service.addItem(
        PackingItem(
          listId: listId,
          tripId: tripId,
          name: 'Charger',
          category: PackingCategory.tech,
        ),
      );
      await service.addItem(
        PackingItem(
          listId: otherList.id!,
          tripId: tripId,
          name: 'Sunglasses',
          category: PackingCategory.clothes,
          isPacked: true,
        ),
      );

      await service.packAllInCategory(listId, PackingCategory.clothes);
      final mainClothes = await service.getItemsForList(
        listId,
        category: PackingCategory.clothes,
      );
      final mainTech = await service.getItemsForList(
        listId,
        category: PackingCategory.tech,
      );
      expect(mainClothes.single.isPacked, isTrue);
      expect(mainTech.single.isPacked, isFalse);

      await service.resetList(listId);
      final mainAfterReset = await service.getItemsForList(listId);
      final otherAfterReset = await service.getItemsForList(otherList.id!);
      expect(mainAfterReset.every((i) => !i.isPacked), isTrue);
      expect(otherAfterReset.single.isPacked, isTrue);
    });

    test('applyTemplate appends into existing list without wiping custom items', () async {
      await service.addItem(
        PackingItem(listId: listId, tripId: tripId, name: 'Custom Camera'),
      );
      final template = TemplateCatalog.findById('beach_holiday')!;
      await service.applyTemplate(
        tripId: tripId,
        listId: listId,
        template: template,
      );

      final items = await service.getItemsForList(listId);
      expect(items.length, template.items.length + 1);
      expect(items.any((i) => i.name == 'Custom Camera'), isTrue);
    });

    test('renameList throws ArgumentError when list id is null', () async {
      final unsaved = PackingList(tripId: tripId, name: 'Unsaved');
      await expectLater(
        service.renameList(unsaved, 'Renamed'),
        throwsArgumentError,
      );
    });
  });
}
