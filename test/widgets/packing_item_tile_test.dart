import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:packmate/models/item_priority.dart';
import 'package:packmate/models/packing_category.dart';
import 'package:packmate/models/packing_item.dart';
import 'package:packmate/theme/app_theme.dart';
import 'package:packmate/widgets/packing_item_tile.dart';

void main() {
  group('PackingItemTile', () {
    testWidgets('renders name, quantity, priority, and invokes callbacks', (
      tester,
    ) async {
      var toggled = false;
      var edited = false;
      var deleted = false;
      final item = PackingItem(
        id: 1,
        listId: 1,
        tripId: 1,
        name: 'Power Adapter',
        category: PackingCategory.tech,
        quantity: 2,
        priority: ItemPriority.essential,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: PackingItemTile(
              item: item,
              onToggle: () => toggled = true,
              onEdit: () => edited = true,
              onDelete: () => deleted = true,
            ),
          ),
        ),
      );

      expect(find.text('Power Adapter'), findsOneWidget);
      expect(find.text('x2'), findsOneWidget);
      expect(find.text('Essential'), findsOneWidget);

      await tester.tap(find.byType(Checkbox));
      expect(toggled, isTrue);

      await tester.tap(find.byIcon(Icons.edit_outlined));
      expect(edited, isTrue);

      await tester.tap(find.byIcon(Icons.delete_outline));
      expect(deleted, isTrue);
    });

    testWidgets('applies strikethrough styling when packed', (tester) async {
      final item = PackingItem(
        id: 2,
        listId: 1,
        tripId: 1,
        name: 'Book',
        priority: ItemPriority.niceToHave,
        isPacked: true,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: PackingItemTile(item: item, onToggle: () {}),
          ),
        ),
      );

      final textWidget = tester.widget<Text>(find.text('Book'));
      expect(textWidget.style?.decoration, TextDecoration.lineThrough);
      expect(find.text('Nice to have'), findsOneWidget);
    });
  });
}
