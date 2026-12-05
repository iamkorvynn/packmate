import 'package:flutter_test/flutter_test.dart';
import 'package:packmate/models/item_priority.dart';
import 'package:packmate/models/packing_category.dart';
import 'package:packmate/models/packing_template.dart';

void main() {
  group('PackingTemplate', () {
    test('converts TemplateItem to unpacked PackingItem for a list', () {
      const templateItem = TemplateItem(
        name: 'Sunscreen',
        category: PackingCategory.toiletries,
        quantity: 2,
        priority: ItemPriority.essential,
      );

      final item = templateItem.toPackingItem(listId: 4, tripId: 9);
      expect(item.listId, 4);
      expect(item.tripId, 9);
      expect(item.name, 'Sunscreen');
      expect(item.category, PackingCategory.toiletries);
      expect(item.quantity, 2);
      expect(item.priority, ItemPriority.essential);
      expect(item.isPacked, isFalse);
    });

    test('computes distinct categories across template items', () {
      const template = PackingTemplate(
        id: 'weekend',
        name: 'Weekend trip',
        description: 'Quick getaway essentials',
        items: [
          TemplateItem(name: 'T-shirts', category: PackingCategory.clothes),
          TemplateItem(name: 'Socks', category: PackingCategory.clothes),
          TemplateItem(name: 'Charger', category: PackingCategory.tech),
        ],
      );

      expect(template.categories, {
        PackingCategory.clothes,
        PackingCategory.tech,
      });
    });
  });
}
