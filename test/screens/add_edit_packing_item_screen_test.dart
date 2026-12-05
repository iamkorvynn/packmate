import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:packmate/database/database_helper.dart';
import 'package:packmate/models/item_priority.dart';
import 'package:packmate/models/packing_category.dart';
import 'package:packmate/models/packing_item.dart';
import 'package:packmate/models/packing_list.dart';
import 'package:packmate/models/trip.dart';
import 'package:packmate/screens/add_edit_packing_item_screen.dart';
import 'package:packmate/services/app_controller.dart';
import 'package:packmate/services/notification_scheduler.dart';
import 'package:packmate/theme/app_theme.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _FakeScheduler implements NotificationScheduler {
  @override
  Future<void> cancel(int id) async {}

  @override
  Future<void> cancelAll() async {}

  @override
  Future<void> initialize() async {}

  @override
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledAt,
    String? payload,
  }) async {}
}

Future<void> _settleUntil(
  WidgetTester tester,
  bool Function() condition,
) async {
  for (var i = 0; i < 40; i++) {
    if (condition()) return;
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
  }
}

void main() {
  sqfliteFfiInit();

  group('AddEditPackingItemScreen', () {
    late DatabaseHelper dbHelper;
    late AppController controller;
    late int tripId;
    late List<PackingList> lists;

    setUp(() {
      dbHelper = DatabaseHelper(
        databaseFactoryOverride: databaseFactoryFfi,
        pathOverride: inMemoryDatabasePath,
      );
      controller = AppController.create(
        dbHelper: dbHelper,
        scheduler: _FakeScheduler(),
        clock: () => DateTime(2026, 12, 5, 9, 0),
      );
    });

    tearDown(() async {
      await dbHelper.close();
    });

    Future<void> seedTrip() async {
      await controller.initialize();
      final trip = await controller.createTrip(
        Trip(
          name: 'Seoul',
          destination: 'South Korea',
          startDate: DateTime(2026, 12, 12),
        ),
      );
      tripId = trip.id!;
      lists = await controller.packingService.getListsForTrip(tripId);
    }

    testWidgets('validates blank item name and quantity < 1', (tester) async {
      await tester.runAsync(seedTrip);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: AddEditPackingItemScreen(
            controller: controller,
            tripId: tripId,
            lists: lists,
            initialListId: lists.first.id!,
          ),
        ),
      );

      expect(find.byType(SingleChildScrollView), findsOneWidget);
      expect(find.byType(ListView), findsNothing);

      await tester.enterText(find.byKey(const Key('item_quantity_field')), '0');
      await tester.ensureVisible(find.byKey(const Key('save_item_button')));
      await tester.tap(find.byKey(const Key('save_item_button')));
      await tester.pump();

      expect(find.text('Item name is required.'), findsOneWidget);
      expect(find.text('Quantity must be at least 1.'), findsOneWidget);
    });

    testWidgets('adds new item with quantity stepper, category, and priority', (
      tester,
    ) async {
      await tester.runAsync(seedTrip);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: AddEditPackingItemScreen(
            controller: controller,
            tripId: tripId,
            lists: lists,
            initialListId: lists.first.id!,
          ),
        ),
      );

      await tester.enterText(
        find.byKey(const Key('item_name_field')),
        'Power Bank',
      );
      await tester.tap(find.text('Tech'));
      await tester.pump();

      await tester.tap(find.byKey(const Key('qty_increment_button')));
      await tester.pump();

      await tester.tap(find.text('Nice to have'));
      await tester.pump();

      await tester.ensureVisible(find.byKey(const Key('save_item_button')));
      await tester.tap(find.byKey(const Key('save_item_button')));
      await _settleUntil(
        tester,
        () => controller.trips.first.progress.totalCount == 1,
      );

      late List<PackingItem> items;
      await tester.runAsync(() async {
        items = await controller.packingService.getItemsForList(
          lists.first.id!,
        );
      });
      expect(items.length, 1);
      expect(items.first.name, 'Power Bank');
      expect(items.first.category, PackingCategory.tech);
      expect(items.first.quantity, 2);
      expect(items.first.priority, ItemPriority.niceToHave);
    });

    testWidgets('edits existing item and updates quantity', (tester) async {
      late PackingItem existing;
      await tester.runAsync(() async {
        await seedTrip();
        existing = await controller.addPackingItem(
          PackingItem(
            listId: lists.first.id!,
            tripId: tripId,
            name: 'Socks',
            category: PackingCategory.clothes,
            quantity: 3,
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: AddEditPackingItemScreen(
            controller: controller,
            tripId: tripId,
            lists: lists,
            initialListId: lists.first.id!,
            existingItem: existing,
          ),
        ),
      );

      await tester.enterText(find.byKey(const Key('item_name_field')), 'Wool Socks');
      await tester.tap(find.byKey(const Key('qty_decrement_button')));
      await tester.pump();

      await tester.ensureVisible(find.byKey(const Key('save_item_button')));
      await tester.tap(find.byKey(const Key('save_item_button')));

      PackingItem? updated;
      for (var i = 0; i < 30; i++) {
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 50));
          updated = await controller.packingService.itemDao.getById(existing.id!);
        });
        await tester.pump();
        if (updated?.name == 'Wool Socks') break;
      }

      expect(updated?.name, 'Wool Socks');
      expect(updated?.quantity, 2);
    });

    testWidgets('hides delete button when adding and deletes after confirmation when editing', (
      tester,
    ) async {
      late PackingItem existing;
      await tester.runAsync(() async {
        await seedTrip();
        existing = await controller.addPackingItem(
          PackingItem(
            listId: lists.first.id!,
            tripId: tripId,
            name: 'Travel Pillow',
            category: PackingCategory.other,
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: AddEditPackingItemScreen(
            controller: controller,
            tripId: tripId,
            lists: lists,
            initialListId: lists.first.id!,
          ),
        ),
      );
      expect(find.byKey(const Key('delete_item_button')), findsNothing);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: AddEditPackingItemScreen(
            controller: controller,
            tripId: tripId,
            lists: lists,
            initialListId: lists.first.id!,
            existingItem: existing,
          ),
        ),
      );

      expect(find.byKey(const Key('delete_item_button')), findsOneWidget);
      await tester.tap(find.byKey(const Key('delete_item_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Delete item?'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(controller.trips.first.progress.totalCount, 1);

      await tester.tap(find.byKey(const Key('delete_item_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Delete'));
      await _settleUntil(
        tester,
        () => controller.trips.first.progress.totalCount == 0,
      );
      expect(controller.trips.first.progress.totalCount, 0);
    });

    testWidgets('clamps quantity decrement at 1 and rejects non-numeric quantity', (
      tester,
    ) async {
      await tester.runAsync(seedTrip);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: AddEditPackingItemScreen(
            controller: controller,
            tripId: tripId,
            lists: lists,
            initialListId: lists.first.id!,
          ),
        ),
      );

      expect(find.byKey(const Key('item_list_dropdown')), findsNothing);
      await tester.tap(find.byKey(const Key('qty_decrement_button')));
      await tester.pump();
      expect(find.text('1'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('item_name_field')),
        'Passport',
      );
      await tester.enterText(
        find.byKey(const Key('item_quantity_field')),
        'abc',
      );
      await tester.ensureVisible(find.byKey(const Key('save_item_button')));
      await tester.tap(find.byKey(const Key('save_item_button')));
      await tester.pump();

      expect(find.text('Quantity must be at least 1.'), findsOneWidget);
    });

    testWidgets('shows packing list dropdown when multiple lists exist and saves to chosen list', (
      tester,
    ) async {
      late PackingList secondList;
      await tester.runAsync(() async {
        await seedTrip();
        secondList = await controller.createPackingList(tripId, 'Carry-on');
        lists = await controller.packingService.getListsForTrip(tripId);
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: AddEditPackingItemScreen(
            controller: controller,
            tripId: tripId,
            lists: lists,
            initialListId: lists.first.id!,
          ),
        ),
      );

      expect(find.byKey(const Key('item_list_dropdown')), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('item_name_field')),
        'Headphones',
      );
      await tester.tap(find.byKey(const Key('item_list_dropdown')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Carry-on').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.ensureVisible(find.byKey(const Key('save_item_button')));
      await tester.tap(find.byKey(const Key('save_item_button')));
      await _settleUntil(
        tester,
        () => controller.trips.first.progress.totalCount == 1,
      );

      late List<PackingItem> carryOnItems;
      await tester.runAsync(() async {
        carryOnItems = await controller.packingService.getItemsForList(
          secondList.id!,
        );
      });
      expect(carryOnItems.length, 1);
      expect(carryOnItems.first.name, 'Headphones');
    });

    testWidgets('editing item preserves packed status while updating category and priority', (
      tester,
    ) async {
      late PackingItem existing;
      await tester.runAsync(() async {
        await seedTrip();
        existing = await controller.addPackingItem(
          PackingItem(
            listId: lists.first.id!,
            tripId: tripId,
            name: 'Trail Mix',
            category: PackingCategory.other,
            priority: ItemPriority.essential,
            isPacked: true,
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: AddEditPackingItemScreen(
            controller: controller,
            tripId: tripId,
            lists: lists,
            initialListId: lists.first.id!,
            existingItem: existing,
          ),
        ),
      );

      expect(find.text('Edit Item'), findsOneWidget);
      await tester.tap(find.text('Food & Snacks'));
      await tester.pump();
      await tester.tap(find.text('Nice to have'));
      await tester.pump();

      await tester.ensureVisible(find.byKey(const Key('save_item_button')));
      await tester.tap(find.byKey(const Key('save_item_button')));

      PackingItem? updated;
      for (var i = 0; i < 30; i++) {
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 50));
          updated = await controller.packingService.itemDao.getById(existing.id!);
        });
        await tester.pump();
        if (updated?.category == PackingCategory.foodAndSnacks) break;
      }

      expect(updated?.category, PackingCategory.foodAndSnacks);
      expect(updated?.priority, ItemPriority.niceToHave);
      expect(updated?.isPacked, isTrue);
    });
  });
}
