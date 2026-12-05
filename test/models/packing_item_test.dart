import 'package:flutter_test/flutter_test.dart';
import 'package:packmate/models/item_priority.dart';
import 'package:packmate/models/packing_category.dart';
import 'package:packmate/models/packing_item.dart';

void main() {
  group('PackingItem', () {
    test('trims name and validates non-blank name and positive quantity', () {
      final valid = PackingItem(
        listId: 1,
        tripId: 1,
        name: '  Passport  ',
        category: PackingCategory.documents,
        quantity: 1,
      );
      expect(valid.name, 'Passport');
      expect(valid.validate(), isNull);

      expect(
        PackingItem(listId: 1, tripId: 1, name: '   ').validate(),
        'Item name is required.',
      );
      expect(
        PackingItem(listId: 1, tripId: 1, name: 'Socks', quantity: 0).validate(),
        'Quantity must be at least 1.',
      );
      expect(
        PackingItem(
          listId: 1,
          tripId: 1,
          name: 'Socks',
          quantity: -2,
        ).validate(),
        'Quantity must be at least 1.',
      );
    });

    test('toMap and fromMap round-trip all properties', () {
      final ts = DateTime(2026, 12, 5, 11, 15);
      final item = PackingItem(
        id: 12,
        listId: 3,
        tripId: 2,
        name: 'USB-C Charger',
        category: PackingCategory.tech,
        quantity: 2,
        priority: ItemPriority.essential,
        isPacked: true,
        createdAt: ts,
        updatedAt: ts,
      );

      final map = item.toMap();
      expect(map['is_packed'], 1);
      final restored = PackingItem.fromMap(map);
      expect(restored, item);
      expect(restored.copyWith(isPacked: false).isPacked, isFalse);
    });

    test('uses default category, quantity, priority, and unpacked state', () {
      final item = PackingItem(
        listId: 1,
        tripId: 2,
        name: 'T-shirt',
      );
      expect(item.id, isNull);
      expect(item.category, PackingCategory.other);
      expect(item.quantity, 1);
      expect(item.priority, ItemPriority.essential);
      expect(item.isPacked, isFalse);
    });

    test('supports value equality, hashCode, and copyWith on all fields', () {
      final a = PackingItem(
        id: 1,
        listId: 2,
        tripId: 3,
        name: 'Adapter',
        category: PackingCategory.tech,
        quantity: 2,
        priority: ItemPriority.niceToHave,
        isPacked: false,
      );
      final b = PackingItem(
        id: 1,
        listId: 2,
        tripId: 3,
        name: 'Adapter',
        category: PackingCategory.tech,
        quantity: 2,
        priority: ItemPriority.niceToHave,
        isPacked: false,
      );
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a == b.copyWith(quantity: 3), isFalse);
      expect(a == b.copyWith(priority: ItemPriority.essential), isFalse);

      final copied = a.copyWith(
        name: 'EU Adapter',
        category: PackingCategory.other,
        quantity: 1,
        isPacked: true,
      );
      expect(copied.name, 'EU Adapter');
      expect(copied.category, PackingCategory.other);
      expect(copied.quantity, 1);
      expect(copied.isPacked, isTrue);
      expect(copied.id, 1);
    });

    test('toMap omits null id and fromMap falls back on unknown enums', () {
      final unsaved = PackingItem(
        listId: 1,
        tripId: 2,
        name: 'Snacks',
      );
      final map = unsaved.toMap();
      expect(map.containsKey('id'), isFalse);
      expect(map['is_packed'], 0);

      final restored = PackingItem.fromMap({
        ...map,
        'category': 'unknown_cat',
        'priority': 'unknown_prio',
      });
      expect(restored.category, PackingCategory.other);
      expect(restored.priority, ItemPriority.essential);
      expect(restored.quantity, 1);
    });

    test('validate accepts empty string failure and quantity = 1 boundary', () {
      expect(
        PackingItem(listId: 1, tripId: 1, name: '').validate(),
        'Item name is required.',
      );
      expect(
        PackingItem(listId: 1, tripId: 1, name: 'Cap', quantity: 1).validate(),
        isNull,
      );
    });
  });
}
