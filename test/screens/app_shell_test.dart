import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:packmate/database/database_helper.dart';
import 'package:packmate/models/trip.dart';
import 'package:packmate/screens/app_shell.dart';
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

  group('AppShell', () {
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

    testWidgets('switches across all 5 navigation tabs', (tester) async {
      await tester.runAsync(() => controller.initialize());

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: AppShell(controller: controller),
        ),
      );

      expect(find.text('PackMate'), findsOneWidget);

      await tester.tap(find.text('Trips'));
      await tester.pump();
      expect(find.text('No trips planned yet'), findsOneWidget);

      await tester.tap(find.text('Upcoming'));
      await tester.pump();
      expect(find.text('Next 7 days'), findsOneWidget);

      await tester.tap(find.text('Stats'));
      await tester.pump();
      expect(find.text('No stats yet'), findsOneWidget);

      await tester.tap(find.text('Settings'));
      await tester.pump();
      expect(find.text('Trip Reminders'), findsOneWidget);
    });

    testWidgets('supports custom initialIndex for opening directly on a tab', (
      tester,
    ) async {
      await tester.runAsync(() => controller.initialize());

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: AppShell(controller: controller, initialIndex: 4),
        ),
      );

      final navBar = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(navBar.selectedIndex, 4);
      expect(find.text('Trip Reminders'), findsOneWidget);
    });

    testWidgets('navigates tabs via Dashboard quick links when trips exist', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await controller.initialize();
        await controller.createTrip(
          Trip(
            name: 'Kyoto',
            destination: 'Japan',
            startDate: DateTime(2026, 12, 10),
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: AppShell(controller: controller),
        ),
      );

      await tester.tap(find.text('All trips'));
      await tester.pump();
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        1,
      );

      await tester.tap(find.text('Dashboard'));
      await tester.pump();
      await tester.drag(find.byType(ListView).first, const Offset(0, -300));
      await tester.pump();
      await tester.tap(find.text('View stats'));
      await tester.pump();
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        3,
      );
    });

    testWidgets('preserves Trips search query across tab switches via IndexedStack', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await controller.initialize();
        await controller.createTrip(
          Trip(
            name: 'Tokyo Trip',
            destination: 'Japan',
            startDate: DateTime(2026, 12, 10),
          ),
        );
        await controller.createTrip(
          Trip(
            name: 'Paris Trip',
            destination: 'France',
            startDate: DateTime(2026, 12, 15),
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: AppShell(controller: controller, initialIndex: 1),
        ),
      );

      await tester.enterText(
        find.byKey(const Key('trip_search_field')),
        'tokyo',
      );
      await tester.pump();
      expect(find.text('Tokyo Trip'), findsOneWidget);
      expect(find.text('Paris Trip'), findsNothing);

      await tester.tap(find.text('Stats'));
      await tester.pump();
      await tester.tap(find.text('Trips'));
      await tester.pump();

      expect(find.text('Tokyo Trip'), findsOneWidget);
      expect(find.text('Paris Trip'), findsNothing);
    });
  });
}
