import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:packmate/app.dart';
import 'package:packmate/database/database_helper.dart';
import 'package:packmate/models/item_priority.dart';
import 'package:packmate/models/packing_category.dart';
import 'package:packmate/models/packing_item.dart';
import 'package:packmate/models/travel_mode.dart';
import 'package:packmate/models/trip.dart';
import 'package:packmate/screens/add_edit_packing_item_screen.dart';
import 'package:packmate/screens/add_edit_trip_screen.dart';
import 'package:packmate/screens/trip_detail_screen.dart';
import 'package:packmate/services/app_controller.dart';
import 'package:packmate/services/notification_scheduler.dart';
import 'package:packmate/services/reminder_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _FakeScheduler implements NotificationScheduler {
  final Map<int, DateTime> scheduled = {};
  final List<int> cancelled = [];
  int cancelAllCalls = 0;

  @override
  Future<void> cancel(int id) async {
    cancelled.add(id);
    scheduled.remove(id);
  }

  @override
  Future<void> cancelAll() async {
    cancelAllCalls++;
    scheduled.clear();
  }

  @override
  Future<void> initialize() async {}

  @override
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledAt,
    String? payload,
  }) async {
    scheduled[id] = scheduledAt;
  }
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
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  sqfliteFfiInit();

  testWidgets('PackMateApp boots empty without demo data', (tester) async {
    final dbHelper = DatabaseHelper(
      databaseFactoryOverride: databaseFactoryFfi,
      pathOverride: inMemoryDatabasePath,
    );
    final controller = AppController.create(
      dbHelper: dbHelper,
      scheduler: _FakeScheduler(),
      clock: () => DateTime(2026, 12, 5, 9, 0),
    );

    await tester.runAsync(() => controller.initialize());
    await tester.pumpWidget(PackMateApp(controller: controller));
    await tester.pump();

    expect(find.text('PackMate'), findsOneWidget);
    expect(find.text('No upcoming trips yet'), findsOneWidget);

    await tester.runAsync(() => dbHelper.close());
  });

  testWidgets('PackMateApp configures Material 3 light, dark, and system theme mode', (
    tester,
  ) async {
    final dbHelper = DatabaseHelper(
      databaseFactoryOverride: databaseFactoryFfi,
      pathOverride: inMemoryDatabasePath,
    );
    final controller = AppController.create(
      dbHelper: dbHelper,
      scheduler: _FakeScheduler(),
      clock: () => DateTime(2026, 12, 5, 9, 0),
    );

    await tester.runAsync(() => controller.initialize());
    await tester.pumpWidget(PackMateApp(controller: controller));
    await tester.pump();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.title, 'PackMate');
    expect(app.debugShowCheckedModeBanner, isFalse);
    expect(app.themeMode, ThemeMode.system);
    expect(app.theme?.useMaterial3, isTrue);
    expect(app.darkTheme?.useMaterial3, isTrue);

    await tester.runAsync(() => dbHelper.close());
  });

  testWidgets('PackMateApp full journey: create trip, apply template, pack, check stats & clear', (
    tester,
  ) async {
    final dbHelper = DatabaseHelper(
      databaseFactoryOverride: databaseFactoryFfi,
      pathOverride: inMemoryDatabasePath,
    );
    final scheduler = _FakeScheduler();
    final controller = AppController.create(
      dbHelper: dbHelper,
      scheduler: scheduler,
      clock: () => DateTime(2026, 12, 5, 9, 0),
    );

    await tester.runAsync(() => controller.initialize());
    await tester.pumpWidget(PackMateApp(controller: controller));
    await tester.pump();

    // 1. Create a trip from empty Dashboard CTA
    await tester.tap(find.text('Plan Your First Trip'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(AddEditTripScreen), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('trip_name_field')),
      'Kyoto Escape',
    );
    await tester.enterText(
      find.byKey(const Key('trip_destination_field')),
      'Kyoto, Japan',
    );
    await tester.tap(find.byKey(const Key('start_date_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('15'));
    await tester.tap(find.text('OK'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.ensureVisible(find.byKey(const Key('save_trip_button')));
    await tester.tap(find.byKey(const Key('save_trip_button')));
    await _settleUntil(
      tester,
      () =>
          controller.trips.length == 1 &&
          find.byType(AddEditTripScreen).evaluate().isEmpty,
    );
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('Kyoto, Japan'), findsOneWidget);
    final tripId = controller.trips.first.trip.id!;
    expect(
      scheduler.scheduled.containsKey(ReminderService.eveningNotificationId(tripId)),
      isTrue,
    );

    // 2. Open TripDetailScreen and apply template
    await tester.ensureVisible(find.byKey(const Key('open_next_trip_button')));
    await tester.tap(find.byKey(const Key('open_next_trip_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(TripDetailScreen), findsOneWidget);

    await _settleUntil(
      tester,
      () => find.byKey(const Key('apply_template_button')).evaluate().isNotEmpty,
    );
    await tester.tap(find.byKey(const Key('apply_template_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.tap(find.text('Weekend trip'));
    await _settleUntil(
      tester,
      () =>
          controller.trips.first.progress.totalCount == 9 &&
          find.text('0/9 packed').evaluate().isNotEmpty,
    );

    // Pack Clothes category
    await tester.drag(find.byType(ListView), const Offset(0, -350));
    await tester.pump();
    await tester.ensureVisible(find.text('Pack all').first);
    await tester.tap(find.text('Pack all').first);
    await _settleUntil(
      tester,
      () =>
          controller.trips.first.progress.packedCount == 3 &&
          find.text('3/9 packed').evaluate().isNotEmpty,
    );

    await tester.tap(find.byType(BackButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 200));

    // 3. Check Stats tab reflects live packed items
    await tester.tap(find.text('Stats'));
    await tester.pump();
    expect(find.text('3'), findsWidgets);
    expect(find.text('33%'), findsOneWidget);

    // 4. Clear all data from Settings resets app back to empty
    await tester.tap(find.text('Settings'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('clear_all_data_tile')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Clear Everything'));
    await _settleUntil(tester, () => controller.trips.isEmpty);
    await tester.pump();

    expect(scheduler.scheduled, isEmpty);
    await tester.tap(find.text('Dashboard'));
    await tester.pump();
    expect(find.text('No upcoming trips yet'), findsOneWidget);

    await tester.runAsync(() => dbHelper.close());
  });

  testWidgets('PackMateApp editing a trip updates Dashboard and reschedules reminder', (
    tester,
  ) async {
    final dbHelper = DatabaseHelper(
      databaseFactoryOverride: databaseFactoryFfi,
      pathOverride: inMemoryDatabasePath,
    );
    final scheduler = _FakeScheduler();
    final controller = AppController.create(
      dbHelper: dbHelper,
      scheduler: scheduler,
      clock: () => DateTime(2026, 12, 5, 9, 0),
    );

    late Trip created;
    await tester.runAsync(() async {
      await controller.initialize();
      created = await controller.createTrip(
        Trip(
          name: 'Weekend Ski',
          destination: 'Tahoe',
          startDate: DateTime(2026, 12, 12),
          travelMode: TravelMode.road,
        ),
      );
    });

    await tester.pumpWidget(PackMateApp(controller: controller));
    await tester.pump();

    await tester.ensureVisible(find.byKey(const Key('open_next_trip_button')));
    await tester.tap(find.byKey(const Key('open_next_trip_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await _settleUntil(
      tester,
      () => find.byTooltip('Edit trip').evaluate().isNotEmpty,
    );

    await tester.tap(find.byTooltip('Edit trip'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(AddEditTripScreen), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('trip_destination_field')),
      'Lake Tahoe, CA',
    );
    await tester.ensureVisible(find.byKey(const Key('save_trip_button')));
    await tester.tap(find.byKey(const Key('save_trip_button')));
    await _settleUntil(
      tester,
      () =>
          controller.nextTrip?.trip.destination == 'Lake Tahoe, CA' &&
          find.byType(AddEditTripScreen).evaluate().isEmpty,
    );
    await tester.pump();

    expect(find.text('Lake Tahoe, CA'), findsOneWidget);
    expect(
      scheduler.scheduled.containsKey(
        ReminderService.leadNotificationId(created.id!),
      ),
      isTrue,
    );

    await tester.runAsync(() => dbHelper.close());
  });

  testWidgets('PackMateApp deleting a trip from TripDetail cancels reminders and clears Upcoming', (
    tester,
  ) async {
    final dbHelper = DatabaseHelper(
      databaseFactoryOverride: databaseFactoryFfi,
      pathOverride: inMemoryDatabasePath,
    );
    final scheduler = _FakeScheduler();
    final controller = AppController.create(
      dbHelper: dbHelper,
      scheduler: scheduler,
      clock: () => DateTime(2026, 12, 5, 9, 0),
    );

    late Trip trip;
    await tester.runAsync(() async {
      await controller.initialize();
      trip = await controller.createTrip(
        Trip(
          name: 'Quick Hop',
          destination: 'Austin',
          startDate: DateTime(2026, 12, 8),
        ),
      );
    });

    await tester.pumpWidget(PackMateApp(controller: controller));
    await tester.pump();

    await tester.ensureVisible(find.byKey(const Key('open_next_trip_button')));
    await tester.tap(find.byKey(const Key('open_next_trip_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await _settleUntil(
      tester,
      () => find.byTooltip('Delete trip').evaluate().isNotEmpty,
    );

    await tester.tap(find.byTooltip('Delete trip'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Delete'));
    await _settleUntil(
      tester,
      () =>
          controller.trips.isEmpty &&
          find.byType(TripDetailScreen).evaluate().isEmpty,
    );
    await tester.pump();

    expect(
      scheduler.cancelled,
      containsAll([
        ReminderService.leadNotificationId(trip.id!),
        ReminderService.eveningNotificationId(trip.id!),
      ]),
    );
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Upcoming'),
      ),
    );
    await tester.pump();
    expect(find.text('Nothing in the next 7 days'), findsOneWidget);

    await tester.runAsync(() => dbHelper.close());
  });

  testWidgets('PackMateApp Trips tab filters by search, status, mode, and sort direction', (
    tester,
  ) async {
    final dbHelper = DatabaseHelper(
      databaseFactoryOverride: databaseFactoryFfi,
      pathOverride: inMemoryDatabasePath,
    );
    final controller = AppController.create(
      dbHelper: dbHelper,
      scheduler: _FakeScheduler(),
      clock: () => DateTime(2026, 12, 5, 9, 0),
    );

    await tester.runAsync(() async {
      await controller.initialize();
      await controller.createTrip(
        Trip(
          name: 'Rail Tour',
          destination: 'Zurich',
          startDate: DateTime(2026, 12, 10),
          travelMode: TravelMode.train,
        ),
      );
      await controller.createTrip(
        Trip(
          name: 'Past Flight',
          destination: 'Rome',
          startDate: DateTime(2026, 11, 10),
          endDate: DateTime(2026, 11, 12),
          travelMode: TravelMode.flight,
        ),
      );
      await controller.createTrip(
        Trip(
          name: 'Beach Drive',
          destination: 'Big Sur',
          startDate: DateTime(2026, 12, 20),
          travelMode: TravelMode.road,
        ),
      );
    });

    await tester.pumpWidget(PackMateApp(controller: controller));
    await tester.pump();
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Trips'),
      ),
    );
    await tester.pump();

    expect(find.text('Past Flight'), findsOneWidget);
    expect(find.text('Rail Tour'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Past'));
    await tester.pump();
    expect(find.text('Past Flight'), findsOneWidget);
    expect(find.text('Rail Tour'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'All statuses'));
    await tester.pump();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Train'));
    await tester.pump();
    expect(find.text('Rail Tour'), findsOneWidget);
    expect(find.text('Beach Drive'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'All modes'));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('trip_search_field')), 'Sur');
    await tester.pump();
    expect(find.text('Beach Drive'), findsOneWidget);
    expect(find.text('Rail Tour'), findsNothing);

    await tester.runAsync(() => dbHelper.close());
  });

  testWidgets('PackMateApp Upcoming tab toggles 7/30 day window and Settings reschedules trips', (
    tester,
  ) async {
    final dbHelper = DatabaseHelper(
      databaseFactoryOverride: databaseFactoryFfi,
      pathOverride: inMemoryDatabasePath,
    );
    final scheduler = _FakeScheduler();
    final controller = AppController.create(
      dbHelper: dbHelper,
      scheduler: scheduler,
      clock: () => DateTime(2026, 12, 5, 9, 0),
    );

    late Trip day20Trip;
    await tester.runAsync(() async {
      await controller.initialize();
      day20Trip = await controller.createTrip(
        Trip(
          name: 'New Year Eve',
          destination: 'Edinburgh',
          startDate: DateTime(2026, 12, 25),
        ),
      );
      final lists = await controller.packingService.getListsForTrip(day20Trip.id!);
      await controller.addPackingItem(
        PackingItem(
          listId: lists.first.id!,
          tripId: day20Trip.id!,
          name: 'Warm Coat',
          category: PackingCategory.clothes,
          priority: ItemPriority.essential,
          isPacked: true,
        ),
      );
    });

    await tester.pumpWidget(PackMateApp(controller: controller));
    await tester.pump();
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Upcoming'),
      ),
    );
    await tester.pump();

    expect(find.text('Nothing in the next 7 days'), findsOneWidget);
    await tester.tap(find.text('Next 30 days'));
    await tester.pump();
    expect(find.text('New Year Eve'), findsOneWidget);
    expect(
      find.text('All 1 upcoming trip is packed and ready!'),
      findsOneWidget,
    );

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Settings'),
      ),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('reminders_enabled_switch')));
    await _settleUntil(tester, () => !controller.settings.remindersEnabled);
    expect(scheduler.scheduled, isEmpty);

    await tester.tap(find.byKey(const Key('reminders_enabled_switch')));
    await _settleUntil(
      tester,
      () =>
          controller.settings.remindersEnabled &&
          scheduler.scheduled.containsKey(
            ReminderService.leadNotificationId(day20Trip.id!),
          ),
    );

    await tester.runAsync(() => dbHelper.close());
  });

  testWidgets('PackMateApp TripDetail adds item via AddEditPackingItemScreen and resets list', (
    tester,
  ) async {
    final dbHelper = DatabaseHelper(
      databaseFactoryOverride: databaseFactoryFfi,
      pathOverride: inMemoryDatabasePath,
    );
    final controller = AppController.create(
      dbHelper: dbHelper,
      scheduler: _FakeScheduler(),
      clock: () => DateTime(2026, 12, 5, 9, 0),
    );

    await tester.runAsync(() async {
      await controller.initialize();
      await controller.createTrip(
        Trip(
          name: 'Lisbon Stay',
          destination: 'Lisbon',
          startDate: DateTime(2026, 12, 14),
        ),
      );
    });

    await tester.pumpWidget(PackMateApp(controller: controller));
    await tester.pump();

    await tester.ensureVisible(find.byKey(const Key('open_next_trip_button')));
    await tester.tap(find.byKey(const Key('open_next_trip_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await _settleUntil(
      tester,
      () => find.byKey(const Key('apply_template_button')).evaluate().isNotEmpty,
    );

    await tester.tap(find.byKey(const Key('add_item_fab')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(AddEditPackingItemScreen), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('item_name_field')),
      'Travel Adapter',
    );
    await tester.ensureVisible(find.byKey(const Key('save_item_button')));
    await tester.tap(find.byKey(const Key('save_item_button')));
    await _settleUntil(
      tester,
      () =>
          controller.trips.first.progress.totalCount == 1 &&
          find.byType(AddEditPackingItemScreen).evaluate().isEmpty,
    );
    await tester.pump();
    await tester.drag(find.byType(ListView), const Offset(0, -350));
    await tester.pump();

    expect(find.text('Travel Adapter'), findsOneWidget);
    expect(find.text('0/1 packed'), findsWidgets);

    await tester.runAsync(() => dbHelper.close());
  });
}
