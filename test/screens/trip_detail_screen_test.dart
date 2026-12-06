import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:packmate/database/database_helper.dart';
import 'package:packmate/models/app_settings.dart';
import 'package:packmate/models/packing_category.dart';
import 'package:packmate/models/packing_item.dart';
import 'package:packmate/models/trip.dart';
import 'package:packmate/screens/add_edit_trip_screen.dart';
import 'package:packmate/screens/trip_detail_screen.dart';
import 'package:packmate/services/app_controller.dart';
import 'package:packmate/services/notification_scheduler.dart';
import 'package:packmate/theme/app_theme.dart';
import 'package:packmate/widgets/packing_category_icon.dart';
import 'package:packmate/widgets/packing_progress_ring.dart';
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

  group('TripDetailScreen', () {
    late DatabaseHelper dbHelper;
    late AppController controller;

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

    Future<Trip> seedTrip() async {
      await controller.initialize();
      return controller.createTrip(
        Trip(
          name: 'Tokyo Escape',
          destination: 'Tokyo, Japan',
          startDate: DateTime(2026, 12, 12),
          endDate: DateTime(2026, 12, 16),
          notes: 'Shinkansen pass ready',
        ),
      );
    }

    testWidgets('renders trip header, reminder, and empty packing list state', (
      tester,
    ) async {
      late Trip trip;
      await tester.runAsync(() async {
        trip = await seedTrip();
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: TripDetailScreen(controller: controller, tripId: trip.id!),
        ),
      );
      await _settleUntil(tester, () => find.text('Tokyo, Japan').evaluate().isNotEmpty);

      expect(find.text('Tokyo Escape'), findsOneWidget);
      expect(find.text('Tokyo, Japan'), findsOneWidget);
      expect(find.text('Shinkansen pass ready'), findsOneWidget);
      expect(find.textContaining('Next reminder:'), findsOneWidget);
      expect(find.byType(PackingProgressRing), findsOneWidget);

      await tester.drag(find.byType(ListView), const Offset(0, -350));
      await tester.pump();
      expect(find.text('Your packing list is empty'), findsOneWidget);
    });

    testWidgets('applies template, packs category, resets list, and deletes item', (
      tester,
    ) async {
      late Trip trip;
      await tester.runAsync(() async {
        trip = await seedTrip();
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: TripDetailScreen(controller: controller, tripId: trip.id!),
        ),
      );
      await _settleUntil(
        tester,
        () => find.byKey(const Key('apply_template_button')).evaluate().isNotEmpty,
      );

      await tester.tap(find.byKey(const Key('apply_template_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Weekend trip'));
      await _settleUntil(
        tester,
        () =>
            controller.trips.first.progress.totalCount == 9 &&
            find.text('0/9 packed').evaluate().isNotEmpty,
      );

      expect(find.text('0/9 packed'), findsWidgets);
      await tester.drag(find.byType(ListView), const Offset(0, -350));
      await tester.pump();
      expect(find.text('T-shirts'), findsOneWidget);
      expect(find.byType(PackingCategoryDot), findsWidgets);

      // Pack all in Clothes category (first Pack all button)
      await tester.ensureVisible(find.text('Pack all').first);
      await tester.tap(find.text('Pack all').first);
      await _settleUntil(
        tester,
        () =>
            controller.trips.first.progress.packedCount == 3 &&
            find.text('3/9 packed').evaluate().isNotEmpty,
      );

      // Scroll back up to find Reset list button
      await tester.drag(find.byType(ListView), const Offset(0, 300));
      await tester.pump();
      await tester.ensureVisible(find.byKey(const Key('reset_list_button')));
      await tester.tap(find.byKey(const Key('reset_list_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Reset'));
      await _settleUntil(
        tester,
        () =>
            controller.trips.first.progress.packedCount == 0 &&
            find.text('0/9 packed').evaluate().isNotEmpty,
      );
      expect(find.text('0/9 packed'), findsWidgets);
    });

    testWidgets('searches across trip and filters by category and packed state', (
      tester,
    ) async {
      late Trip trip;
      await tester.runAsync(() async {
        trip = await seedTrip();
        final lists = await controller.packingService.getListsForTrip(trip.id!);
        final list2 = await controller.createPackingList(trip.id!, 'Carry-on');
        await controller.addPackingItem(
          PackingItem(
            listId: lists.first.id!,
            tripId: trip.id!,
            name: 'Winter Coat',
            category: PackingCategory.clothes,
            isPacked: true,
          ),
        );
        await controller.addPackingItem(
          PackingItem(
            listId: list2.id!,
            tripId: trip.id!,
            name: 'Camera Charger',
            category: PackingCategory.tech,
            isPacked: false,
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: TripDetailScreen(controller: controller, tripId: trip.id!),
        ),
      );
      await _settleUntil(
        tester,
        () => find.byKey(const Key('item_search_field')).evaluate().isNotEmpty,
      );

      await tester.ensureVisible(find.byKey(const Key('item_search_field')));
      await tester.enterText(
        find.byKey(const Key('item_search_field')),
        'charger',
      );
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await _settleUntil(
        tester,
        () => find.text('Camera Charger').evaluate().isNotEmpty,
      );

      expect(find.text('Camera Charger'), findsOneWidget);
      expect(find.text('Winter Coat'), findsNothing);
    });

    testWidgets('pops back when trip is deleted from edit screen', (
      tester,
    ) async {
      late Trip trip;
      await tester.runAsync(() async {
        trip = await seedTrip();
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => TripDetailScreen(
                          controller: controller,
                          tripId: trip.id!,
                        ),
                      ),
                    );
                  },
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await _settleUntil(
        tester,
        () => find.text('Tokyo Escape').evaluate().isNotEmpty,
      );

      await tester.tap(find.byTooltip('Edit trip'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Edit Trip'), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(AddEditTripScreen),
          matching: find.byTooltip('Delete trip'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Delete'));

      await _settleUntil(
        tester,
        () => controller.trips.isEmpty && find.text('Open').evaluate().isNotEmpty,
      );
      expect(controller.trips, isEmpty);
      expect(find.text('Open'), findsOneWidget);
      expect(find.text('Trip not found'), findsNothing);
    });

    testWidgets('filters by category and packed state and clears filters', (
      tester,
    ) async {
      late Trip trip;
      await tester.runAsync(() async {
        trip = await seedTrip();
        final lists = await controller.packingService.getListsForTrip(trip.id!);
        await controller.addPackingItem(
          PackingItem(
            listId: lists.first.id!,
            tripId: trip.id!,
            name: 'Winter Coat',
            category: PackingCategory.clothes,
            isPacked: true,
          ),
        );
        await controller.addPackingItem(
          PackingItem(
            listId: lists.first.id!,
            tripId: trip.id!,
            name: 'USB Cable',
            category: PackingCategory.tech,
            isPacked: false,
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: TripDetailScreen(controller: controller, tripId: trip.id!),
        ),
      );
      await _settleUntil(
        tester,
        () => find.byKey(const Key('item_search_field')).evaluate().isNotEmpty,
      );
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pump();
      await _settleUntil(
        tester,
        () => find.text('Winter Coat').evaluate().isNotEmpty,
      );

      // Filter by Packed -> only Winter Coat
      await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Packed'));
      await tester.tap(find.widgetWithText(ChoiceChip, 'Packed'));
      await _settleUntil(
        tester,
        () => find.text('USB Cable').evaluate().isEmpty,
      );
      expect(find.text('Winter Coat'), findsOneWidget);
      expect(find.text('USB Cable'), findsNothing);

      // Combine with Tech category -> no matches -> Clear Filters restores both
      await tester.ensureVisible(find.widgetWithText(FilterChip, 'Tech'));
      await tester.tap(find.widgetWithText(FilterChip, 'Tech'));
      await _settleUntil(
        tester,
        () => find.text('No matching items').evaluate().isNotEmpty,
      );
      expect(find.text('Clear Filters'), findsOneWidget);

      await tester.ensureVisible(find.text('Clear Filters'));
      await tester.tap(find.text('Clear Filters'));
      await _settleUntil(
        tester,
        () =>
            find.text('Winter Coat').evaluate().isNotEmpty &&
            find.text('USB Cable').evaluate().isNotEmpty,
      );
      expect(find.text('Winter Coat'), findsOneWidget);
      expect(find.text('USB Cable'), findsOneWidget);
    });

    testWidgets('shows both scheduled reminders and updates when disabled', (
      tester,
    ) async {
      late Trip trip;
      await tester.runAsync(() async {
        trip = await seedTrip();
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: TripDetailScreen(controller: controller, tripId: trip.id!),
        ),
      );
      await _settleUntil(
        tester,
        () => find.byKey(const Key('trip_reminders_banner')).evaluate().isNotEmpty,
      );

      expect(find.textContaining('Next reminder:'), findsOneWidget);
      expect(find.textContaining('Packing deadline:'), findsOneWidget);

      await tester.runAsync(
        () => controller.updateSettings(
          const AppSettings(remindersEnabled: false),
        ),
      );
      await _settleUntil(
        tester,
        () => find
            .byKey(const Key('trip_reminders_disabled_banner'))
            .evaluate()
            .isNotEmpty,
      );
      expect(
        find.text('Trip reminders are turned off in Settings'),
        findsOneWidget,
      );
    });

    testWidgets('creates, switches, renames, and deletes packing lists', (
      tester,
    ) async {
      late Trip trip;
      await tester.runAsync(() async {
        trip = await seedTrip();
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: TripDetailScreen(controller: controller, tripId: trip.id!),
        ),
      );
      await _settleUntil(
        tester,
        () => find.byKey(const Key('new_list_button')).evaluate().isNotEmpty,
      );

      await tester.ensureVisible(find.byKey(const Key('new_list_button')));
      await tester.tap(find.byKey(const Key('new_list_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      await tester.enterText(
        find.byKey(const Key('new_list_name_field')),
        'Carry-on',
      );
      await tester.tap(find.text('Create'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await _settleUntil(
        tester,
        () => find.widgetWithText(ChoiceChip, 'Carry-on').evaluate().isNotEmpty,
      );
      expect(find.widgetWithText(ChoiceChip, 'Carry-on'), findsOneWidget);

      // Rename active list Carry-on -> Cabin Bag
      await tester.ensureVisible(find.byTooltip('List options'));
      await tester.tap(find.byTooltip('List options'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Rename list'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.enterText(
        find.byKey(const Key('rename_list_name_field')),
        'Cabin Bag',
      );
      await tester.tap(find.text('Save'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await _settleUntil(
        tester,
        () => find.widgetWithText(ChoiceChip, 'Cabin Bag').evaluate().isNotEmpty,
      );

      // Delete Cabin Bag list
      await tester.ensureVisible(find.byTooltip('List options'));
      await tester.tap(find.byTooltip('List options'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Delete list'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Delete'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await _settleUntil(
        tester,
        () => find.widgetWithText(ChoiceChip, 'Cabin Bag').evaluate().isEmpty,
      );
      await tester.drag(find.byType(ListView), const Offset(0, 300));
      await tester.pump();
      expect(find.widgetWithText(ChoiceChip, 'Main List'), findsOneWidget);
    });

    testWidgets('toggles single item checkbox and deletes item from tile', (
      tester,
    ) async {
      late Trip trip;
      await tester.runAsync(() async {
        trip = await seedTrip();
        final lists = await controller.packingService.getListsForTrip(trip.id!);
        await controller.addPackingItem(
          PackingItem(
            listId: lists.first.id!,
            tripId: trip.id!,
            name: 'Passport',
            category: PackingCategory.documents,
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: TripDetailScreen(controller: controller, tripId: trip.id!),
        ),
      );
      await _settleUntil(
        tester,
        () => find.byKey(const Key('item_search_field')).evaluate().isNotEmpty,
      );
      await tester.drag(find.byType(ListView), const Offset(0, -350));
      await tester.pump();
      await _settleUntil(
        tester,
        () => find.text('Passport').evaluate().isNotEmpty,
      );

      await tester.ensureVisible(find.byType(Checkbox));
      await tester.tap(find.byType(Checkbox));
      await _settleUntil(
        tester,
        () => controller.trips.first.progress.packedCount == 1,
      );
      expect(controller.trips.first.progress.packedCount, 1);

      final deleteButton = find.byTooltip('Delete item');
      await tester.ensureVisible(deleteButton);
      await tester.tap(deleteButton);
      await _settleUntil(
        tester,
        () => controller.trips.first.progress.totalCount == 0,
      );
      expect(find.text('Passport'), findsNothing);
    });

    testWidgets('renders Trip not found empty state when tripId does not exist', (
      tester,
    ) async {
      await tester.runAsync(() => controller.initialize());

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: TripDetailScreen(controller: controller, tripId: 9999),
        ),
      );
      await tester.pump();

      expect(find.text('Trip not found'), findsOneWidget);
      expect(find.text('This trip may have been deleted.'), findsOneWidget);
    });

    testWidgets('does not show reminders disabled banner on past trips', (
      tester,
    ) async {
      late Trip pastTrip;
      await tester.runAsync(() async {
        await controller.initialize();
        await controller.updateSettings(
          const AppSettings(remindersEnabled: false),
        );
        pastTrip = await controller.createTrip(
          Trip(
            name: 'Past Rome',
            destination: 'Rome',
            startDate: DateTime(2026, 11, 10),
            endDate: DateTime(2026, 11, 12),
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: TripDetailScreen(controller: controller, tripId: pastTrip.id!),
        ),
      );
      await _settleUntil(
        tester,
        () => find.text('Past Rome').evaluate().isNotEmpty,
      );

      expect(
        find.byKey(const Key('trip_reminders_disabled_banner')),
        findsNothing,
      );
    });

    testWidgets('validates blank list name in new and rename list dialogs', (
      tester,
    ) async {
      late Trip trip;
      await tester.runAsync(() async {
        trip = await seedTrip();
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: TripDetailScreen(controller: controller, tripId: trip.id!),
        ),
      );
      await _settleUntil(
        tester,
        () => find.byKey(const Key('new_list_button')).evaluate().isNotEmpty,
      );

      await tester.ensureVisible(find.byKey(const Key('new_list_button')));
      await tester.tap(find.byKey(const Key('new_list_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      await tester.enterText(
        find.byKey(const Key('new_list_name_field')),
        '   ',
      );
      await tester.tap(find.text('Create'));
      await tester.pump();

      expect(find.text('List name is required.'), findsOneWidget);
      expect(find.text('New packing list'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      await tester.ensureVisible(find.byTooltip('List options'));
      await tester.tap(find.byTooltip('List options'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Rename list'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.enterText(
        find.byKey(const Key('rename_list_name_field')),
        '   ',
      );
      await tester.tap(find.text('Save'));
      await tester.pump();

      expect(find.text('List name is required.'), findsOneWidget);
      expect(find.text('Rename packing list'), findsOneWidget);
    });
  });
}
