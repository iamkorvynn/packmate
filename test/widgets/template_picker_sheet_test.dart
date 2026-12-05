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

    testWidgets('displays item/category counts and closes without selecting on Close tap', (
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

      expect(find.text('Choose a starter template'), findsOneWidget);
      final weekend = TemplateCatalog.findById('weekend_trip')!;
      expect(
        find.text(
          '${weekend.items.length} items · ${weekend.categories.length} categories',
        ),
        findsOneWidget,
      );

      await tester.tap(find.byTooltip('Close'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(chosen, isNull);
      expect(find.text('Choose a starter template'), findsNothing);
    });

    testWidgets('selects Beach holiday template when tapped', (tester) async {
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
                child: const Text('Open Sheet'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Sheet'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.text('Beach holiday'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(chosen?.id, 'beach_holiday');
      expect(chosen?.items, isNotEmpty);
    });

    testWidgets('renders template picker cleanly in dark theme', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme(),
          home: Scaffold(
            body: TemplatePickerSheet(onSelectTemplate: (_) {}),
          ),
        ),
      );

      expect(find.text('Choose a starter template'), findsOneWidget);
      expect(find.text('Business trip'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
