import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:packmate/database/database_helper.dart';
import 'package:packmate/models/packing_item.dart';
import 'package:packmate/models/trip.dart';
import 'package:packmate/screens/trip_detail_screen.dart';
import 'package:packmate/screens/upcoming_screen.dart';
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

void main() {
  sqfliteFfiInit();

  group('UpcomingScreen', () {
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

    testWidgets('toggles 7-day and 30-day windows and highlights incomplete trips', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await controller.initialize();
        final readyTrip = await controller.createTrip(
          Trip(
            name: 'Weekend Ski',
            destination: 'Tahoe',
            startDate: DateTime(2026, 12, 8),
          ),
        );
        final lists = await controller.packingService.getListsForTrip(
          readyTrip.id!,
        );
        await controller.addPackingItem(
          PackingItem(
            listId: lists.first.id!,
            tripId: readyTrip.id!,
            name: 'Goggles',
            isPacked: true,
          ),
        );

        await controller.createTrip(
          Trip(
            name: 'Holiday Beach',
            destination: 'Cancun',
            startDate: DateTime(2026, 12, 24),
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: UpcomingScreen(controller: controller),
        ),
      );

      expect(find.text('Upcoming Trips'), findsOneWidget);
      expect(find.text('1 planned'), findsOneWidget);
      expect(find.text('Weekend Ski'), findsOneWidget);
      expect(find.text('Holiday Beach'), findsNothing);
      expect(find.textContaining('packed and ready!'), findsOneWidget);

      await tester.tap(find.text('Next 30 days'));
      await tester.pump();

      expect(find.text('Weekend Ski'), findsOneWidget);
      expect(find.text('Holiday Beach'), findsOneWidget);
      expect(find.text('Needs packing'), findsOneWidget);
      expect(find.textContaining('1 of 2 upcoming trips need packing'), findsOneWidget);
    });

    testWidgets('shows empty state for both 7-day and 30-day windows', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await controller.initialize();
        await controller.createTrip(
          Trip(
            name: 'Far Future',
            destination: 'Sydney',
            startDate: DateTime(2027, 3, 1),
          ),
        );
        await controller.createTrip(
          Trip(
            name: 'Yesterday',
            destination: 'Boston',
            startDate: DateTime(2026, 12, 1),
            endDate: DateTime(2026, 12, 4),
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: UpcomingScreen(controller: controller),
        ),
      );

      expect(find.text('Nothing in the next 7 days'), findsOneWidget);
      await tester.tap(find.text('Next 30 days'));
      await tester.pump();
      expect(find.text('Nothing in the next 30 days'), findsOneWidget);
    });

    testWidgets('sorts trips soonest first and uses singular banner grammar', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await controller.initialize();
        await controller.createTrip(
          Trip(
            name: 'Day 6 Trip',
            destination: 'Paris',
            startDate: DateTime(2026, 12, 11),
          ),
        );
        await controller.createTrip(
          Trip(
            name: 'Today Trip',
            destination: 'Austin',
            startDate: DateTime(2026, 12, 5),
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: UpcomingScreen(controller: controller),
        ),
      );

      expect(
        find.text('2 of 2 upcoming trips need packing'),
        findsOneWidget,
      );
      final todayY = tester.getTopLeft(find.text('Today Trip')).dy;
      final day6Y = tester.getTopLeft(find.text('Day 6 Trip')).dy;
      expect(todayY, lessThan(day6Y));
    });

    testWidgets('uses singular ready/needs-packing grammar for 1 trip and navigates to detail', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await controller.initialize();
        await controller.createTrip(
          Trip(
            name: 'Solo Trip',
            destination: 'Denver',
            startDate: DateTime(2026, 12, 7),
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: UpcomingScreen(controller: controller),
        ),
      );

      expect(find.text('1 of 1 upcoming trip needs packing'), findsOneWidget);

      await tester.tap(find.text('Solo Trip'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.byType(TripDetailScreen), findsOneWidget);
    });

    testWidgets('excludes ongoing trips started before today while keeping today trip', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await controller.initialize();
        await controller.createTrip(
          Trip(
            name: 'Ongoing Started Earlier',
            destination: 'Chicago',
            startDate: DateTime(2026, 12, 3),
            endDate: DateTime(2026, 12, 7),
          ),
        );
        await controller.createTrip(
          Trip(
            name: 'Departs Today',
            destination: 'Seattle',
            startDate: DateTime(2026, 12, 5),
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: UpcomingScreen(controller: controller),
        ),
      );

      expect(find.text('Ongoing Started Earlier'), findsNothing);
      expect(find.text('Departs Today'), findsOneWidget);
    });

    testWidgets('updates readiness banner live when upcoming item is packed', (
      tester,
    ) async {
      late PackingItem item;
      await tester.runAsync(() async {
        await controller.initialize();
        final trip = await controller.createTrip(
          Trip(
            name: 'Quick Hop',
            destination: 'Portland',
            startDate: DateTime(2026, 12, 7),
          ),
        );
        final lists = await controller.packingService.getListsForTrip(trip.id!);
        item = await controller.addPackingItem(
          PackingItem(
            listId: lists.first.id!,
            tripId: trip.id!,
            name: 'Jacket',
            isPacked: false,
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme(),
          home: UpcomingScreen(controller: controller),
        ),
      );

      expect(find.text('1 of 1 upcoming trip needs packing'), findsOneWidget);

      await tester.runAsync(() => controller.toggleItemPacked(item));
      await tester.pump();

      expect(find.text('All 1 upcoming trip is packed and ready!'), findsOneWidget);
      expect(find.text('Needs packing'), findsNothing);
    });
  });
}
