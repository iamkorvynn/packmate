import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:packmate/database/database_helper.dart';
import 'package:packmate/models/travel_mode.dart';
import 'package:packmate/models/trip.dart';
import 'package:packmate/screens/trips_screen.dart';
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

  group('TripsScreen', () {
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

    testWidgets('shows empty state when no trips exist', (tester) async {
      await tester.runAsync(() => controller.initialize());

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: TripsScreen(controller: controller),
        ),
      );

      expect(find.text('No trips planned yet'), findsOneWidget);
    });

    testWidgets('filters by search query, status, and travel mode and reverses sort', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await controller.initialize();
        await controller.createTrip(
          Trip(
            name: 'Kyoto Rail',
            destination: 'Kyoto',
            startDate: DateTime(2026, 12, 12),
            travelMode: TravelMode.train,
          ),
        );
        await controller.createTrip(
          Trip(
            name: 'Paris Flight',
            destination: 'Paris',
            startDate: DateTime(2026, 11, 10),
            endDate: DateTime(2026, 11, 12),
            travelMode: TravelMode.flight,
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: TripsScreen(controller: controller),
        ),
      );

      expect(find.text('Kyoto Rail'), findsOneWidget);
      expect(find.text('Paris Flight'), findsOneWidget);

      // Filter by status Past
      await tester.tap(find.widgetWithText(ChoiceChip, 'Past'));
      await tester.pump();
      expect(find.text('Paris Flight'), findsOneWidget);
      expect(find.text('Kyoto Rail'), findsNothing);

      // Reset to All statuses, filter by Train
      await tester.tap(find.widgetWithText(ChoiceChip, 'All statuses'));
      await tester.pump();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Train'));
      await tester.pump();
      expect(find.text('Kyoto Rail'), findsOneWidget);
      expect(find.text('Paris Flight'), findsNothing);

      // Reset to All modes, search for paris
      await tester.tap(find.widgetWithText(ChoiceChip, 'All modes'));
      await tester.pump();
      await tester.enterText(
        find.byKey(const Key('trip_search_field')),
        'paris',
      );
      await tester.pump();
      expect(find.text('Paris Flight'), findsOneWidget);
      expect(find.text('Kyoto Rail'), findsNothing);

      // Clear filters restores both; sort reverses order
      await tester.enterText(find.byKey(const Key('trip_search_field')), 'zzz');
      await tester.pump();
      expect(find.text('No matching trips'), findsOneWidget);
      await tester.tap(find.text('Clear Filters'));
      await tester.pump();
      expect(find.text('Kyoto Rail'), findsOneWidget);
      expect(find.text('Paris Flight'), findsOneWidget);

      await tester.tap(find.byKey(const Key('sort_trips_button')));
      await tester.pump();
      final firstCardY = tester.getTopLeft(find.text('Kyoto Rail')).dy;
      final secondCardY = tester.getTopLeft(find.text('Paris Flight')).dy;
      expect(firstCardY, lessThan(secondCardY));
    });
  });
}
