import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:packmate/theme/app_theme.dart';
import 'package:packmate/widgets/confirmation_dialog.dart';

void main() {
  group('showConfirmationDialog', () {
    testWidgets('returns true when confirm is tapped and false on cancel', (
      tester,
    ) async {
      bool? latestResult;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  latestResult = await showConfirmationDialog(
                    context: context,
                    title: 'Delete trip?',
                    message: 'This cannot be undone.',
                    confirmLabel: 'Delete',
                    destructive: true,
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('Delete trip?'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pump(const Duration(milliseconds: 250));
      expect(latestResult, isFalse);

      await tester.tap(find.text('Open'));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.tap(find.text('Delete'));
      await tester.pump(const Duration(milliseconds: 250));
      expect(latestResult, isTrue);
    });
  });
}
