import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:packmate/models/travel_mode.dart';
import 'package:packmate/theme/app_theme.dart';
import 'package:packmate/widgets/travel_mode_badge.dart';

void main() {
  group('TravelModeBadge', () {
    testWidgets('renders label and icon for every travel mode', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: Column(
              children: [
                for (final mode in TravelMode.values) TravelModeBadge(mode: mode),
              ],
            ),
          ),
        ),
      );

      for (final mode in TravelMode.values) {
        expect(find.text(mode.label), findsOneWidget);
        expect(find.byIcon(travelModeIcon(mode)), findsOneWidget);
      }
    });

    testWidgets('renders compact variant cleanly', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme(),
          home: const Scaffold(
            body: TravelModeBadge(mode: TravelMode.train, compact: true),
          ),
        ),
      );

      expect(find.text('Train'), findsOneWidget);
      expect(find.byIcon(Icons.train), findsOneWidget);
    });
  });
}
