import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:packmate/models/packing_template.dart';
import 'package:packmate/services/template_catalog.dart';
import 'package:packmate/theme/app_theme.dart';
import 'package:packmate/widgets/template_picker_sheet.dart';

void main() {
  group('TemplatePickerSheet', () {
    testWidgets('lists all built-in templates and returns selection on tap', (
      tester,
    ) async {
      PackingTemplate? chosen;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showModalBottomSheet<void>(
                    context: context,
                    builder: (_) => TemplatePickerSheet(
                      onSelectTemplate: (template) => chosen = template,
                    ),
                  );
                },
                child: const Text('Pick Template'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Pick Template'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      for (final template in TemplateCatalog.templates) {
        expect(find.text(template.name), findsOneWidget);
      }

      await tester.tap(find.text('Weekend trip'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(chosen?.id, 'weekend_trip');
    });
  });
}
