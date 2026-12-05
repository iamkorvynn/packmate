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
  });
}
