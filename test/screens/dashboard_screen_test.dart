import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:packmate/database/database_helper.dart';
import 'package:packmate/models/app_settings.dart';
import 'package:packmate/models/packing_item.dart';
import 'package:packmate/models/travel_mode.dart';
import 'package:packmate/models/trip.dart';
import 'package:packmate/screens/dashboard_screen.dart';
import 'package:packmate/screens/trip_detail_screen.dart';
import 'package:packmate/services/app_controller.dart';
import 'package:packmate/services/notification_scheduler.dart';
import 'package:packmate/theme/app_theme.dart';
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

void main() {
  sqfliteFfiInit();

  group('DashboardScreen', () {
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

    testWidgets('shows empty state when no upcoming trips exist', (
      tester,
    ) async {
      await tester.runAsync(() => controller.initialize());

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: DashboardScreen(controller: controller),
        ),
      );

      expect(find.text('No upcoming trips yet'), findsOneWidget);
      expect(find.text('Plan Your First Trip'), findsOneWidget);
    });

    testWidgets('displays next trip summary, countdown, progress, and reminder', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await controller.initialize();
        final trip = await controller.createTrip(
          Trip(
            name: 'Kyoto Winter',
            destination: 'Kyoto, Japan',
            startDate: DateTime(2026, 12, 10),
            travelMode: TravelMode.train,
          ),
        );
        final lists = await controller.packingService.getListsForTrip(trip.id!);
        await controller.addPackingItem(
          PackingItem(
            listId: lists.first.id!,
            tripId: trip.id!,
            name: 'Coat',
            isPacked: true,
          ),
        );
        await controller.addPackingItem(
          PackingItem(
            listId: lists.first.id!,
            tripId: trip.id!,
            name: 'Boots',
            isPacked: false,
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: DashboardScreen(controller: controller),
        ),
      );

      expect(find.text('Kyoto, Japan'), findsOneWidget);
      expect(find.text('Kyoto Winter'), findsOneWidget);
      expect(find.text('In 5 days'), findsOneWidget);
      expect(find.text('1/2 packed'), findsWidgets);
      expect(find.textContaining('Lead-time reminder:'), findsOneWidget);
      expect(find.byType(PackingProgressRing), findsOneWidget);
      expect(find.text('Quick Actions'), findsOneWidget);
      expect(find.byKey(const Key('open_next_trip_button')), findsOneWidget);
      expect(find.byKey(const Key('quick_new_trip_button')), findsOneWidget);
    });

    testWidgets('shows disabled reminders message when reminders are turned off', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await controller.initialize();
        await controller.updateSettings(
          const AppSettings(remindersEnabled: false),
        );
        await controller.createTrip(
          Trip(
            name: 'Lisbon',
            destination: 'Portugal',
            startDate: DateTime(2026, 12, 12),
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: DashboardScreen(controller: controller),
        ),
      );

      expect(find.text('Reminders turned off in Settings'), findsOneWidget);
    });

    testWidgets('shows No upcoming reminder scheduled when reminders enabled but past lead time', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await controller.initialize();
        await controller.createTrip(
          Trip(
            name: 'Same Day',
            destination: 'Austin',
            startDate: DateTime(2026, 12, 5),
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: DashboardScreen(controller: controller),
        ),
      );

      expect(find.text('No upcoming reminder scheduled'), findsOneWidget);
    });

    testWidgets('invokes tab navigation callbacks for All trips, View stats, and Upcoming', (
      tester,
    ) async {
      final navigated = <int>[];
      await tester.runAsync(() async {
        await controller.initialize();
        await controller.createTrip(
          Trip(
            name: 'Rome',
            destination: 'Italy',
            startDate: DateTime(2026, 12, 12),
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: DashboardScreen(
            controller: controller,
            onNavigateToTab: navigated.add,
          ),
        ),
      );

      await tester.tap(find.text('All trips'));
      await tester.drag(find.byType(ListView), const Offset(0, -350));
      await tester.pump();
      await tester.ensureVisible(find.text('View stats'));
      await tester.tap(find.text('View stats'));
      await tester.drag(find.byType(ListView), const Offset(0, -250));
      await tester.pump();
      await tester.ensureVisible(find.text('Check upcoming departures'));
      await tester.tap(find.text('Check upcoming departures'));

      expect(navigated, [1, 3, 2]);
    });

    testWidgets('hides Check upcoming departures card when only ongoing or past trips exist', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await controller.initialize();
        await controller.createTrip(
          Trip(
            name: 'Ongoing Berlin',
            destination: 'Berlin',
            startDate: DateTime(2026, 12, 4),
            endDate: DateTime(2026, 12, 6),
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: DashboardScreen(
            controller: controller,
            onNavigateToTab: (_) {},
          ),
        ),
      );

      expect(find.text('Berlin'), findsOneWidget);
      expect(find.text('Ongoing'), findsWidgets);
      expect(find.text('Check upcoming departures'), findsNothing);
    });

    testWidgets('navigates to TripDetailScreen when Open Packing List is tapped', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await controller.initialize();
        await controller.createTrip(
          Trip(
            name: 'Tokyo Trip',
            destination: 'Tokyo',
            startDate: DateTime(2026, 12, 12),
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: DashboardScreen(controller: controller),
        ),
      );

      await tester.ensureVisible(find.byKey(const Key('open_next_trip_button')));
      await tester.tap(find.byKey(const Key('open_next_trip_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(TripDetailScreen), findsOneWidget);
    });

    testWidgets('shows overview readiness percentage and packed item totals', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await controller.initialize();
        final t = await controller.createTrip(
          Trip(
            name: 'Past',
            destination: 'Paris',
            startDate: DateTime(2026, 11, 10),
            endDate: DateTime(2026, 11, 12),
          ),
        );
        final lists = await controller.packingService.getListsForTrip(t.id!);
        await controller.addPackingItem(
          PackingItem(
            listId: lists.first.id!,
            tripId: t.id!,
            name: 'Camera',
            isPacked: true,
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: DashboardScreen(controller: controller),
        ),
      );

      expect(find.text('No upcoming trips yet'), findsOneWidget);
      expect(find.text('1 total trips'), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
      expect(find.text('1/1 packed'), findsOneWidget);
    });

    testWidgets('shows travel mode, date range, and reminder details in dark theme', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await controller.initialize();
        final t = await controller.createTrip(
          Trip(
            name: 'Winter Rail',
            destination: 'Zurich',
            startDate: DateTime(2026, 12, 12),
            endDate: DateTime(2026, 12, 15),
            travelMode: TravelMode.train,
          ),
        );
        final lists = await controller.packingService.getListsForTrip(t.id!);
        await controller.addPackingItem(
          PackingItem(
            listId: lists.first.id!,
            tripId: t.id!,
            name: 'Coat',
            isPacked: true,
          ),
        );
        await controller.addPackingItem(
          PackingItem(
            listId: lists.first.id!,
            tripId: t.id!,
            name: 'Gloves',
            isPacked: false,
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme(),
          home: DashboardScreen(controller: controller),
        ),
      );

      expect(find.text('Zurich'), findsOneWidget);
      expect(find.text('Winter Rail'), findsOneWidget);
      expect(find.text('Dec 12–15, 2026'), findsOneWidget);
      expect(find.text('Train'), findsOneWidget);
      expect(find.text('In 7 days'), findsOneWidget);
      expect(find.text('1/2 packed'), findsNWidgets(2));
      expect(find.textContaining('Lead-time reminder:'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('navigates to AddEditTripScreen from Plan Trip FAB', (
      tester,
    ) async {
      await tester.runAsync(() => controller.initialize());

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: DashboardScreen(controller: controller),
        ),
      );

      await tester.tap(find.byKey(const Key('dashboard_fab')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('New Trip'), findsOneWidget);
    });
  });
}
