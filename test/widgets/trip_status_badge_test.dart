import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:packmate/models/trip_status.dart';
import 'package:packmate/theme/app_theme.dart';
import 'package:packmate/widgets/trip_status_badge.dart';

void main() {
  group('TripStatusBadge', () {
    testWidgets('renders all trip status labels', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: Row(
              children: [
                for (final status in TripStatus.values)
                  TripStatusBadge(status: status),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Upcoming'), findsOneWidget);
      expect(find.text('Ongoing'), findsOneWidget);
      expect(find.text('Past'), findsOneWidget);
    });

    testWidgets('uses distinct semantic colors for each TripStatus', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: const Scaffold(
            body: Row(
              children: [
                TripStatusBadge(status: TripStatus.upcoming),
                TripStatusBadge(status: TripStatus.ongoing),
                TripStatusBadge(status: TripStatus.past),
              ],
            ),
          ),
        ),
      );

      final upcomingText = tester.widget<Text>(find.text('Upcoming'));
      final ongoingText = tester.widget<Text>(find.text('Ongoing'));
      final pastText = tester.widget<Text>(find.text('Past'));

      expect(upcomingText.style?.color, AppTheme.statusUpcoming);
      expect(ongoingText.style?.color, AppTheme.statusOngoing);
      expect(pastText.style?.color, AppTheme.statusPast);
    });

    testWidgets('renders cleanly in dark theme', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme(),
          home: const Scaffold(
            body: TripStatusBadge(status: TripStatus.ongoing),
          ),
        ),
      );

      expect(find.text('Ongoing'), findsOneWidget);
    });

    testWidgets('renders all status badges together in dark theme without overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme(),
          home: const Scaffold(
            body: Row(
              children: [
                TripStatusBadge(status: TripStatus.upcoming),
                TripStatusBadge(status: TripStatus.ongoing),
                TripStatusBadge(status: TripStatus.past),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Upcoming'), findsOneWidget);
      expect(find.text('Ongoing'), findsOneWidget);
      expect(find.text('Past'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
