import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:packmate/theme/app_theme.dart';
import 'package:packmate/widgets/empty_state_view.dart';

void main() {
  group('EmptyStateView', () {
    testWidgets('renders title, subtitle, and optional CTA button', (
      tester,
    ) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: EmptyStateView(
              icon: Icons.luggage,
              title: 'No trips yet',
              subtitle: 'Plan your first journey to start packing.',
              actionLabel: 'Add Trip',
              onAction: () => tapped = true,
            ),
          ),
        ),
      );

      expect(find.text('No trips yet'), findsOneWidget);
      expect(
        find.text('Plan your first journey to start packing.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Add Trip'));
      expect(tapped, isTrue);
    });

    testWidgets('omits button when actionLabel is null', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: const Scaffold(
            body: EmptyStateView(
              icon: Icons.bar_chart,
              title: 'No stats',
              subtitle: 'Add a trip first.',
            ),
          ),
        ),
      );

      expect(find.byType(FilledButton), findsNothing);
    });

    testWidgets('omits button when actionLabel is provided without onAction', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: const Scaffold(
            body: EmptyStateView(
              icon: Icons.search_off,
              title: 'Nothing found',
              subtitle: 'Try another filter.',
              actionLabel: 'Reset',
            ),
          ),
        ),
      );

      expect(find.byType(FilledButton), findsNothing);
      expect(find.byIcon(Icons.search_off), findsOneWidget);
    });

    testWidgets('renders cleanly in dark theme', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme(),
          home: Scaffold(
            body: EmptyStateView(
              icon: Icons.explore,
              title: 'Empty',
              subtitle: 'Start here',
              actionLabel: 'Go',
              onAction: () {},
            ),
          ),
        ),
      );

      expect(find.text('Go'), findsOneWidget);
    });
  });
}
