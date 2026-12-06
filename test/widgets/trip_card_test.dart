import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:packmate/models/packing_progress.dart';
import 'package:packmate/models/travel_mode.dart';
import 'package:packmate/models/trip.dart';
import 'package:packmate/services/app_controller.dart';
import 'package:packmate/theme/app_theme.dart';
import 'package:packmate/widgets/trip_card.dart';

void main() {
  group('TripCard', () {
    testWidgets('displays trip details, progress, and handles tap', (
      tester,
    ) async {
      var tapped = false;
      final summary = TripSummary(
        trip: Trip(
          id: 1,
          name: 'Kyoto Autumn',
          destination: 'Kyoto, Japan',
          startDate: DateTime(2026, 12, 10),
          endDate: DateTime(2026, 12, 14),
          travelMode: TravelMode.train,
        ),
        progress: const PackingProgress(packedCount: 3, totalCount: 6),
        nextReminder: null,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: TripCard(
              summary: summary,
              now: DateTime(2026, 12, 5),
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      expect(find.text('Kyoto Autumn'), findsOneWidget);
      expect(find.text('Kyoto, Japan'), findsOneWidget);
      expect(find.text('Train'), findsOneWidget);
      expect(find.text('Upcoming'), findsOneWidget);
      expect(find.text('In 5 days'), findsOneWidget);
      expect(find.text('3/6 packed'), findsOneWidget);

      await tester.tap(find.text('Kyoto Autumn'));
      expect(tapped, isTrue);
    });

    testWidgets('shows Needs packing highlight when incomplete and enabled', (
      tester,
    ) async {
      final summary = TripSummary(
        trip: Trip(
          id: 2,
          name: 'Beach Escape',
          destination: 'Maui',
          startDate: DateTime(2026, 12, 7),
        ),
        progress: const PackingProgress(packedCount: 1, totalCount: 4),
        nextReminder: null,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: TripCard(
              summary: summary,
              now: DateTime(2026, 12, 5),
              highlightNeedsPacking: true,
            ),
          ),
        ),
      );

      expect(find.text('Needs packing'), findsOneWidget);
    });

    testWidgets('invokes edit and delete actions from popup menu', (
      tester,
    ) async {
      var edited = false;
      var deleted = false;
      final summary = TripSummary(
        trip: Trip(
          id: 3,
          name: 'Berlin',
          destination: 'Germany',
          startDate: DateTime(2026, 12, 8),
        ),
        progress: PackingProgress.empty,
        nextReminder: null,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: TripCard(
              summary: summary,
              now: DateTime(2026, 12, 5),
              onEdit: () => edited = true,
              onDelete: () => deleted = true,
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Edit trip'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(edited, isTrue);

      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Delete trip'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(deleted, isTrue);
    });

    testWidgets('hides Needs packing warning when trip is 100% packed', (
      tester,
    ) async {
      final summary = TripSummary(
        trip: Trip(
          id: 4,
          name: 'Ready Trip',
          destination: 'Lisbon',
          startDate: DateTime(2026, 12, 7),
        ),
        progress: const PackingProgress(packedCount: 5, totalCount: 5),
        nextReminder: null,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: TripCard(
              summary: summary,
              now: DateTime(2026, 12, 5),
              highlightNeedsPacking: true,
            ),
          ),
        ),
      );

      expect(find.text('Needs packing'), findsNothing);
      expect(find.text('Ready to go'), findsOneWidget);
      expect(find.text('5/5 packed'), findsOneWidget);
      final card = tester.widget<Card>(find.byType(Card));
      expect(card.shape, isNull);
    });

    testWidgets('highlights card border when highlightNeedsPacking is true and incomplete', (
      tester,
    ) async {
      final summary = TripSummary(
        trip: Trip(
          id: 5,
          name: 'Unpacked Trip',
          destination: 'Oslo',
          startDate: DateTime(2026, 12, 6),
        ),
        progress: PackingProgress.empty,
        nextReminder: null,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: TripCard(
              summary: summary,
              now: DateTime(2026, 12, 5),
              highlightNeedsPacking: true,
            ),
          ),
        ),
      );

      expect(find.text('Needs packing'), findsOneWidget);
      expect(find.text('Tomorrow'), findsOneWidget);
      final card = tester.widget<Card>(find.byType(Card));
      expect(card.shape, isA<RoundedRectangleBorder>());
    });

    testWidgets('renders single-day duration and ongoing status accurately', (
      tester,
    ) async {
      final summary = TripSummary(
        trip: Trip(
          id: 6,
          name: 'Day Trip',
          destination: 'Napa',
          startDate: DateTime(2026, 12, 5),
        ),
        progress: const PackingProgress(packedCount: 1, totalCount: 2),
        nextReminder: null,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme(),
          home: Scaffold(
            body: TripCard(
              summary: summary,
              now: DateTime(2026, 12, 5),
            ),
          ),
        ),
      );

      expect(find.text('Ongoing'), findsOneWidget);
      expect(find.text('Today'), findsOneWidget);
      expect(find.text('· 1 day'), findsOneWidget);
    });

    testWidgets('shows only Edit trip menu item when onDelete is null', (
      tester,
    ) async {
      final summary = TripSummary(
        trip: Trip(
          id: 7,
          name: 'Rome',
          destination: 'Italy',
          startDate: DateTime(2026, 12, 10),
        ),
        progress: PackingProgress.empty,
        nextReminder: null,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: TripCard(
              summary: summary,
              now: DateTime(2026, 12, 5),
              onEdit: () {},
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Edit trip'), findsOneWidget);
      expect(find.text('Delete trip'), findsNothing);
    });

    testWidgets('shows only Delete trip menu item when onEdit is null', (
      tester,
    ) async {
      final summary = TripSummary(
        trip: Trip(
          id: 8,
          name: 'Prague',
          destination: 'Czechia',
          startDate: DateTime(2026, 12, 10),
        ),
        progress: PackingProgress.empty,
        nextReminder: null,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: TripCard(
              summary: summary,
              now: DateTime(2026, 12, 5),
              onDelete: () {},
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Delete trip'), findsOneWidget);
      expect(find.text('Edit trip'), findsNothing);
    });

    testWidgets('renders past trip countdown and Past status badge', (
      tester,
    ) async {
      final summary = TripSummary(
        trip: Trip(
          id: 9,
          name: 'Old Paris',
          destination: 'France',
          startDate: DateTime(2026, 11, 20),
          endDate: DateTime(2026, 11, 23),
        ),
        progress: const PackingProgress(packedCount: 4, totalCount: 4),
        nextReminder: null,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: TripCard(
              summary: summary,
              now: DateTime(2026, 12, 5),
            ),
          ),
        ),
      );

      expect(find.text('Past'), findsOneWidget);
      expect(find.text('12 days ago'), findsOneWidget);
      expect(find.text('· 4 days'), findsOneWidget);
      expect(find.byIcon(Icons.more_vert), findsNothing);
    });
  });
}
