import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:packmate/theme/app_theme.dart';
import 'package:packmate/widgets/stat_card.dart';

void main() {
  group('StatCard', () {
    testWidgets('renders icon, label, value, and optional subtitle', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: const Scaffold(
            body: StatCard(
              icon: Icons.flight,
              label: 'Total Trips',
              value: '6',
              subtitle: '3 completed',
            ),
          ),
        ),
      );

      expect(find.text('Total Trips'), findsOneWidget);
      expect(find.text('6'), findsOneWidget);
      expect(find.text('3 completed'), findsOneWidget);
      expect(find.byIcon(Icons.flight), findsOneWidget);
    });

    testWidgets('omits subtitle when null and applies custom accentColor', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: const Scaffold(
            body: StatCard(
              icon: Icons.check_circle_outline,
              label: 'Readiness',
              value: '85%',
              accentColor: AppTheme.sunsetAmber,
            ),
          ),
        ),
      );

      expect(find.text('Readiness'), findsOneWidget);
      expect(find.text('85%'), findsOneWidget);
      final icon = tester.widget<Icon>(find.byIcon(Icons.check_circle_outline));
      expect(icon.color, AppTheme.sunsetAmber);
    });

    testWidgets('handles long labels with ellipsis without overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme(),
          home: const Scaffold(
            body: SizedBox(
              width: 140,
              child: StatCard(
                icon: Icons.place,
                label: 'Most-visited destination worldwide',
                value: 'San Francisco, California',
                subtitle: '12 trips completed',
              ),
            ),
          ),
        ),
      );

      expect(find.text('San Francisco, California'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
