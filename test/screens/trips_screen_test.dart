import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:packmate/database/database_helper.dart';
import 'package:packmate/models/travel_mode.dart';
import 'package:packmate/models/trip.dart';
import 'package:packmate/screens/add_edit_trip_screen.dart';
import 'package:packmate/screens/trip_detail_screen.dart';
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

    testWidgets('clears search via clear icon button', (tester) async {
      await tester.runAsync(() async {
        await controller.initialize();
        await controller.createTrip(
          Trip(
            name: 'Berlin Trip',
            destination: 'Germany',
            startDate: DateTime(2026, 12, 10),
          ),
        );
        await controller.createTrip(
          Trip(
            name: 'Seoul Trip',
            destination: 'South Korea',
            startDate: DateTime(2026, 12, 15),
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: TripsScreen(controller: controller),
        ),
      );

      await tester.enterText(find.byKey(const Key('trip_search_field')), 'berlin');
      await tester.pump();
      expect(find.text('Berlin Trip'), findsOneWidget);
      expect(find.text('Seoul Trip'), findsNothing);

      await tester.tap(find.byTooltip('Clear search'));
      await tester.pump();
      expect(find.text('Berlin Trip'), findsOneWidget);
      expect(find.text('Seoul Trip'), findsOneWidget);
    });

    testWidgets('filters by Ongoing status and Road/Other travel modes', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await controller.initialize();
        await controller.createTrip(
          Trip(
            name: 'Ongoing Drive',
            destination: 'Austin',
            startDate: DateTime(2026, 12, 4),
            endDate: DateTime(2026, 12, 6),
            travelMode: TravelMode.road,
          ),
        );
        await controller.createTrip(
          Trip(
            name: 'Ferry Crossing',
            destination: 'Helsinki',
            startDate: DateTime(2026, 12, 14),
            travelMode: TravelMode.other,
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: TripsScreen(controller: controller),
        ),
      );

      await tester.tap(find.widgetWithText(ChoiceChip, 'Ongoing'));
      await tester.pump();
      expect(find.text('Ongoing Drive'), findsOneWidget);
      expect(find.text('Ferry Crossing'), findsNothing);

      await tester.tap(find.widgetWithText(ChoiceChip, 'All statuses'));
      await tester.pump();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Other'));
      await tester.pump();
      expect(find.text('Ferry Crossing'), findsOneWidget);
      expect(find.text('Ongoing Drive'), findsNothing);
    });

    testWidgets('deletes trip from card popup menu only after confirmation', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await controller.initialize();
        await controller.createTrip(
          Trip(
            name: 'Prague',
            destination: 'Czechia',
            startDate: DateTime(2026, 12, 12),
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: TripsScreen(controller: controller),
        ),
      );

      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Delete trip'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.text('Cancel'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(controller.trips.length, 1);

      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Delete trip'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Delete'));

      for (var i = 0; i < 30; i++) {
        if (controller.trips.isEmpty) break;
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump();
      }
      expect(controller.trips, isEmpty);
      expect(find.text('No trips planned yet'), findsOneWidget);
    });

    testWidgets('navigates to TripDetailScreen and AddEditTripScreen from TripsScreen', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await controller.initialize();
        await controller.createTrip(
          Trip(
            name: 'Madrid',
            destination: 'Spain',
            startDate: DateTime(2026, 12, 18),
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: TripsScreen(controller: controller),
        ),
      );

      await tester.tap(find.text('Madrid'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(TripDetailScreen), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byType(TripDetailScreen), findsNothing);

      await tester.tap(find.byKey(const Key('add_trip_fab')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.byType(AddEditTripScreen), findsOneWidget);
    });

    testWidgets('filters by TravelMode chip and toggles filter off', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await controller.initialize();
        await controller.createTrip(
          Trip(
            name: 'Road Escape',
            destination: 'Sedona',
            startDate: DateTime(2026, 12, 11),
            travelMode: TravelMode.road,
          ),
        );
        await controller.createTrip(
          Trip(
            name: 'Flight Escape',
            destination: 'Tokyo',
            startDate: DateTime(2026, 12, 16),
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

      await tester.tap(find.widgetWithText(ChoiceChip, 'Road'));
      await tester.pump();
      expect(find.text('Road Escape'), findsOneWidget);
      expect(find.text('Flight Escape'), findsNothing);

      await tester.tap(find.widgetWithText(ChoiceChip, 'Road'));
      await tester.pump();
      expect(find.text('Road Escape'), findsOneWidget);
      expect(find.text('Flight Escape'), findsOneWidget);
    });

    testWidgets('opens AddEditTripScreen when Edit trip menu item is tapped', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await controller.initialize();
        await controller.createTrip(
          Trip(
            name: 'Vienna',
            destination: 'Austria',
            startDate: DateTime(2026, 12, 14),
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: TripsScreen(controller: controller),
        ),
      );

      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Edit trip'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.byType(AddEditTripScreen), findsOneWidget);
      expect(find.text('Edit Trip'), findsOneWidget);
    });
  });
}
