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

    testWidgets('tapping row body invokes onToggle and hides optional action buttons', (
      tester,
    ) async {
      var toggleCount = 0;
      final item = PackingItem(
        id: 3,
        listId: 1,
        tripId: 1,
        name: 'Passport',
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: PackingItemTile(
              item: item,
              onToggle: () => toggleCount++,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.edit_outlined), findsNothing);
      expect(find.byIcon(Icons.delete_outline), findsNothing);

      await tester.tap(find.text('Passport'));
      expect(toggleCount, 1);
    });

    testWidgets('unpacked item has no strikethrough and renders in dark theme', (
      tester,
    ) async {
      final item = PackingItem(
        id: 4,
        listId: 1,
        tripId: 1,
        name: 'Toothbrush',
        quantity: 1,
        isPacked: false,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme(),
          home: Scaffold(
            body: PackingItemTile(
              item: item,
              onToggle: () {},
              onEdit: () {},
              onDelete: () {},
            ),
          ),
        ),
      );

      final textWidget = tester.widget<Text>(find.text('Toothbrush'));
      expect(textWidget.style?.decoration, isNot(TextDecoration.lineThrough));
      expect(find.text('x1'), findsOneWidget);
      expect(find.byTooltip('Edit item'), findsOneWidget);
      expect(find.byTooltip('Delete item'), findsOneWidget);
    });

    testWidgets('Checkbox reflects isPacked boolean state', (tester) async {
      final packed = PackingItem(
        id: 5,
        listId: 1,
        tripId: 1,
        name: 'Charger',
        isPacked: true,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: PackingItemTile(item: packed, onToggle: () {}),
          ),
        ),
      );

      expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
    });

    testWidgets('shows edit icon without delete icon when only onEdit is set', (
      tester,
    ) async {
      final item = PackingItem(
        id: 6,
        listId: 1,
        tripId: 1,
        name: 'Adapter',
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: PackingItemTile(
              item: item,
              onToggle: () {},
              onEdit: () {},
            ),
          ),
        ),
      );

      expect(find.byTooltip('Edit item'), findsOneWidget);
      expect(find.byTooltip('Delete item'), findsNothing);
    });
  });
}
