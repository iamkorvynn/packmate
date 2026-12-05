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
  });
}
