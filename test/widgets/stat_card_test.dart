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
  });
}
