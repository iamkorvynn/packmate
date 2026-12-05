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

    test('TemplateItem defaults to quantity 1 and essential priority', () {
      const item = TemplateItem(
        name: 'Passport',
        category: PackingCategory.documents,
      );
      expect(item.quantity, 1);
      expect(item.priority, ItemPriority.essential);

      final ts = DateTime(2026, 12, 5, 10, 30);
      final converted = item.toPackingItem(
        listId: 2,
        tripId: 7,
        timestamp: ts,
      );
      expect(converted.createdAt, ts);
      expect(converted.updatedAt, ts);
      expect(converted.isPacked, isFalse);
    });

    test('PackingTemplate handles empty item list cleanly', () {
      const emptyTemplate = PackingTemplate(
        id: 'empty',
        name: 'Empty',
        description: 'No items',
        items: [],
      );
      expect(emptyTemplate.categories, isEmpty);
    });

    test('toPackingItem preserves niceToHave priority and custom quantity', () {
      const item = TemplateItem(
        name: 'Travel Pillow',
        category: PackingCategory.other,
        quantity: 2,
        priority: ItemPriority.niceToHave,
      );
      final converted = item.toPackingItem(listId: 5, tripId: 8);
      expect(converted.quantity, 2);
      expect(converted.priority, ItemPriority.niceToHave);
      expect(converted.id, isNull);
    });

    test('PackingTemplate preserves item ordering and metadata', () {
      const template = PackingTemplate(
        id: 'biz',
        name: 'Business trip',
        description: 'Work essentials',
        items: [
          TemplateItem(name: 'Laptop', category: PackingCategory.tech),
          TemplateItem(name: 'Blazer', category: PackingCategory.clothes),
        ],
      );
      expect(template.id, 'biz');
      expect(template.name, 'Business trip');
      expect(template.description, 'Work essentials');
      expect(template.items.map((i) => i.name), ['Laptop', 'Blazer']);
    });
  });
}
