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

    test('packingCategoryIcon maps each category to expected Material icon', () {
      expect(packingCategoryIcon(PackingCategory.clothes), Icons.checkroom);
      expect(packingCategoryIcon(PackingCategory.toiletries), Icons.soap);
      expect(packingCategoryIcon(PackingCategory.tech), Icons.devices);
      expect(packingCategoryIcon(PackingCategory.documents), Icons.badge);
      expect(packingCategoryIcon(PackingCategory.medicines), Icons.medical_services);
      expect(packingCategoryIcon(PackingCategory.foodAndSnacks), Icons.fastfood);
      expect(packingCategoryIcon(PackingCategory.other), Icons.inventory_2);
    });

    testWidgets('respects custom icon size and dark theme', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme(),
          home: const Scaffold(
            body: PackingCategoryIcon(
              category: PackingCategory.documents,
              size: 26,
            ),
          ),
        ),
      );

      final iconWidget = tester.widget<Icon>(find.byIcon(Icons.badge));
      expect(iconWidget.size, 26);
    });

    testWidgets('PackingCategoryDot renders category semantic color', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: const Scaffold(
            body: PackingCategoryDot(
              category: PackingCategory.documents,
              size: 12,
            ),
          ),
        ),
      );

      final dot = tester.widget<Container>(find.byType(Container));
      final decoration = dot.decoration! as BoxDecoration;
      expect(decoration.color, AppTheme.categoryDocuments);
    });
  });
}
