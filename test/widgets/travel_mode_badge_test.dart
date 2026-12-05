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

    test('travelModeIcon returns distinct icons for every travel mode', () {
      final icons = TravelMode.values.map(travelModeIcon).toSet();
      expect(icons.length, TravelMode.values.length);
      expect(travelModeIcon(TravelMode.flight), Icons.flight_takeoff);
      expect(travelModeIcon(TravelMode.train), Icons.train);
      expect(travelModeIcon(TravelMode.road), Icons.directions_car);
      expect(travelModeIcon(TravelMode.other), Icons.explore);
    });

    testWidgets('renders all modes in dark theme compact layout', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme(),
          home: Scaffold(
            body: Wrap(
              children: [
                for (final mode in TravelMode.values)
                  TravelModeBadge(mode: mode, compact: true),
              ],
            ),
          ),
        ),
      );

      for (final mode in TravelMode.values) {
        expect(find.text(mode.label), findsOneWidget);
      }
    });
  });
}
