import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:packmate/models/packing_category.dart';
import 'package:packmate/theme/app_theme.dart';
import 'package:packmate/widgets/packing_category_icon.dart';

void main() {
  group('PackingCategoryIcon', () {
    testWidgets('renders distinct icons for all 7 packing categories', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: Row(
              children: [
                for (final category in PackingCategory.values)
                  PackingCategoryIcon(category: category),
              ],
            ),
          ),
        ),
      );

      final icons = PackingCategory.values.map(packingCategoryIcon).toSet();
      expect(icons.length, PackingCategory.values.length);
      for (final icon in icons) {
        expect(find.byIcon(icon), findsOneWidget);
      }
    });
  });
}
