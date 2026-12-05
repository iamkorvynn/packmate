import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:packmate/models/packing_progress.dart';
import 'package:packmate/theme/app_theme.dart';
import 'package:packmate/widgets/packing_progress_bar.dart';

void main() {
  group('PackingProgressBar', () {
    testWidgets('shows empty state label when totalCount is 0', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: const Scaffold(
            body: PackingProgressBar(progress: PackingProgress.empty),
          ),
        ),
      );

      expect(find.text('No items yet'), findsOneWidget);
      expect(find.text('0%'), findsOneWidget);
    });

    testWidgets('shows packed/total ratio and percentage', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: const Scaffold(
            body: PackingProgressBar(
              progress: PackingProgress(packedCount: 3, totalCount: 4),
            ),
          ),
        ),
      );

      expect(find.text('3/4 packed'), findsOneWidget);
      expect(find.text('75%'), findsOneWidget);
    });

    testWidgets('hides label when showLabel is false', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: const Scaffold(
            body: PackingProgressBar(
              progress: PackingProgress(packedCount: 2, totalCount: 2),
              showLabel: false,
            ),
          ),
        ),
      );

      expect(find.text('2/2 packed'), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
    });

    testWidgets('uses packedSuccess color when 100% complete', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: const Scaffold(
            body: PackingProgressBar(
              progress: PackingProgress(packedCount: 5, totalCount: 5),
            ),
          ),
        ),
      );

      final bar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(
        (bar.valueColor as AlwaysStoppedAnimation<Color>).value,
        AppTheme.packedSuccess,
      );
      expect(find.text('100%'), findsOneWidget);
      final pctText = tester.widget<Text>(find.text('100%'));
      expect(pctText.style?.color, AppTheme.packedSuccess);
    });

    testWidgets('applies custom bar height and partial value', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: const Scaffold(
            body: PackingProgressBar(
              progress: PackingProgress(packedCount: 1, totalCount: 4),
              height: 14,
            ),
          ),
        ),
      );

      final bar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(bar.minHeight, 14);
      expect(bar.value, 0.25);
    });

    testWidgets('shows 0% ratio when packedCount is 0 of positive total', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: const Scaffold(
            body: PackingProgressBar(
              progress: PackingProgress(packedCount: 0, totalCount: 8),
            ),
          ),
        ),
      );

      expect(find.text('0/8 packed'), findsOneWidget);
      expect(find.text('0%'), findsOneWidget);
    });

    testWidgets('renders partial progress cleanly in dark theme', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme(),
          home: const Scaffold(
            body: PackingProgressBar(
              progress: PackingProgress(packedCount: 2, totalCount: 5),
            ),
          ),
        ),
      );

      expect(find.text('2/5 packed'), findsOneWidget);
      expect(find.text('40%'), findsOneWidget);
    });
  });
}
