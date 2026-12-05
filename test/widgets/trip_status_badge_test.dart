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
  });
}
