import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:packmate/models/packing_progress.dart';
import 'package:packmate/theme/app_theme.dart';
import 'package:packmate/widgets/packing_progress_ring.dart';

void main() {
  group('PackingProgressRing', () {
    testWidgets('displays 0% when progress is empty', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: const Scaffold(
            body: PackingProgressRing(progress: PackingProgress.empty),
          ),
        ),
      );

      expect(find.text('0%'), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);
    });

    testWidgets('displays percentage and optional subtitle', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: const Scaffold(
            body: PackingProgressRing(
              progress: PackingProgress(packedCount: 12, totalCount: 20),
              size: 96,
              subtitle: 'packed',
            ),
          ),
        ),
      );

      expect(find.text('60%'), findsOneWidget);
      expect(find.text('packed'), findsOneWidget);
    });

    testWidgets('uses packedSuccess color when 100% complete in dark theme', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme(),
          home: const Scaffold(
            body: PackingProgressRing(
              progress: PackingProgress(packedCount: 5, totalCount: 5),
            ),
          ),
        ),
      );

      final pctText = tester.widget<Text>(find.text('100%'));
      expect(pctText.style?.color, AppTheme.packedSuccess);
    });
  });
}
