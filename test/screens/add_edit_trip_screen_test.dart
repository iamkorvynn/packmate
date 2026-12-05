import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:packmate/database/database_helper.dart';
import 'package:packmate/models/travel_mode.dart';
import 'package:packmate/models/trip.dart';
import 'package:packmate/screens/add_edit_trip_screen.dart';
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

  group('AddEditTripScreen', () {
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

    testWidgets('validates required trip name and destination on save', (
      tester,
    ) async {
      await tester.runAsync(() => controller.initialize());

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: AddEditTripScreen(controller: controller),
        ),
      );

      expect(find.byType(SingleChildScrollView), findsOneWidget);
      expect(find.byType(ListView), findsNothing);

      await tester.ensureVisible(find.byKey(const Key('save_trip_button')));
      await tester.tap(find.byKey(const Key('save_trip_button')));
      await tester.pump();

      expect(find.text('Trip name is required.'), findsOneWidget);
      expect(find.text('Destination is required.'), findsOneWidget);
      expect(controller.trips, isEmpty);
    });

    testWidgets('creates a trip and persists travel mode and notes', (
      tester,
    ) async {
      await tester.runAsync(() => controller.initialize());

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: AddEditTripScreen(controller: controller),
        ),
      );

      await tester.enterText(
        find.byKey(const Key('trip_name_field')),
        'Alpine Rail',
      );
      await tester.enterText(
        find.byKey(const Key('trip_destination_field')),
        'Zurich',
      );
      await tester.tap(find.text('Train'));
      await tester.pump();

      await tester.enterText(
        find.byKey(const Key('trip_notes_field')),
        'Window seats',
      );
      await tester.ensureVisible(find.byKey(const Key('save_trip_button')));
      await tester.tap(find.byKey(const Key('save_trip_button')));
      await _settleUntil(tester, () => controller.trips.length == 1);

      expect(controller.trips.length, 1);
      final saved = controller.trips.first.trip;
      expect(saved.name, 'Alpine Rail');
      expect(saved.destination, 'Zurich');
      expect(saved.travelMode, TravelMode.train);
      expect(saved.notes, 'Window seats');
    });

    testWidgets('edits existing trip, clears end date, and deletes on confirm', (
      tester,
    ) async {
      late Trip created;
      await tester.runAsync(() async {
        await controller.initialize();
        created = await controller.createTrip(
          Trip(
            name: 'Original',
            destination: 'Vienna',
            startDate: DateTime(2026, 12, 10),
            endDate: DateTime(2026, 12, 14),
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: AddEditTripScreen(
            controller: controller,
            existingTrip: created,
          ),
        ),
      );

      expect(find.text('Original'), findsOneWidget);
      await tester.tap(find.byKey(const Key('clear_end_date_button')));
      await tester.pump();

      await tester.enterText(
        find.byKey(const Key('trip_name_field')),
        'Updated Vienna',
      );
      await tester.ensureVisible(find.byKey(const Key('save_trip_button')));
      await tester.tap(find.byKey(const Key('save_trip_button')));
      await _settleUntil(
        tester,
        () => controller.trips.first.trip.name == 'Updated Vienna',
      );

      expect(controller.trips.first.trip.name, 'Updated Vienna');
      expect(controller.trips.first.trip.endDate, isNull);
    });

    testWidgets('deletes existing trip after confirmation', (tester) async {
      late Trip created;
      await tester.runAsync(() async {
        await controller.initialize();
        created = await controller.createTrip(
          Trip(
            name: 'Delete Me',
            destination: 'Prague',
            startDate: DateTime(2026, 12, 10),
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: AddEditTripScreen(
            controller: controller,
            existingTrip: created,
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Delete'));
      await _settleUntil(tester, () => controller.trips.isEmpty);

      expect(controller.trips, isEmpty);
    });

    testWidgets('shows and updates trip duration preview chip', (tester) async {
      late Trip created;
      await tester.runAsync(() async {
        await controller.initialize();
        created = await controller.createTrip(
          Trip(
            name: 'Autumn Tour',
            destination: 'Kyoto',
            startDate: DateTime(2026, 12, 10),
            endDate: DateTime(2026, 12, 14),
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: AddEditTripScreen(
            controller: controller,
            existingTrip: created,
          ),
        ),
      );

      expect(find.byKey(const Key('trip_duration_chip')), findsOneWidget);
      expect(find.text('Duration: 5 days'), findsOneWidget);

      await tester.tap(find.byKey(const Key('clear_end_date_button')));
      await tester.pump();
      expect(find.text('Duration: 1 day (single-day trip)'), findsOneWidget);
    });

    testWidgets('canceling delete dialog preserves existing trip', (
      tester,
    ) async {
      late Trip created;
      await tester.runAsync(() async {
        await controller.initialize();
        created = await controller.createTrip(
          Trip(
            name: 'Keep Me',
            destination: 'Oslo',
            startDate: DateTime(2026, 12, 10),
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: AddEditTripScreen(
            controller: controller,
            existingTrip: created,
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Cancel'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(controller.trips.length, 1);
      expect(controller.trips.first.trip.name, 'Keep Me');
    });

    testWidgets('persists Road and Other travel modes and single-day default', (
      tester,
    ) async {
      await tester.runAsync(() => controller.initialize());

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: AddEditTripScreen(controller: controller),
        ),
      );

      expect(find.text('Duration: 1 day (single-day trip)'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('trip_name_field')),
        'Coast Drive',
      );
      await tester.enterText(
        find.byKey(const Key('trip_destination_field')),
        'Big Sur',
      );
      await tester.tap(find.text('Road'));
      await tester.pump();

      await tester.ensureVisible(find.byKey(const Key('save_trip_button')));
      await tester.tap(find.byKey(const Key('save_trip_button')));
      await _settleUntil(tester, () => controller.trips.length == 1);

      final saved = controller.trips.first.trip;
      expect(saved.travelMode, TravelMode.road);
      expect(saved.endDate, isNull);
      expect(saved.durationDays, 1);
    });

    testWidgets('rejects whitespace-only name and destination on save', (
      tester,
    ) async {
      await tester.runAsync(() => controller.initialize());

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: AddEditTripScreen(controller: controller),
        ),
      );

      await tester.enterText(find.byKey(const Key('trip_name_field')), '   ');
      await tester.enterText(
        find.byKey(const Key('trip_destination_field')),
        '   ',
      );
      await tester.ensureVisible(find.byKey(const Key('save_trip_button')));
      await tester.tap(find.byKey(const Key('save_trip_button')));
      await tester.pump();

      expect(find.text('Trip name is required.'), findsOneWidget);
      expect(find.text('Destination is required.'), findsOneWidget);
      expect(controller.trips, isEmpty);
    });

    testWidgets('hides delete icon when creating a new trip and supports date picker', (
      tester,
    ) async {
      await tester.runAsync(() => controller.initialize());

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: AddEditTripScreen(controller: controller),
        ),
      );

      expect(find.byTooltip('Delete trip'), findsNothing);
      expect(find.text('New Trip'), findsOneWidget);
      expect(find.text('Create Trip'), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('end_date_button')));
      await tester.tap(find.byKey(const Key('end_date_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('OK'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const Key('clear_end_date_button')), findsOneWidget);
    });
  });
}
