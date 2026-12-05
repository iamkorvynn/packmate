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
  });
}
