import 'package:flutter_test/flutter_test.dart';
import 'package:packmate/models/packing_category.dart';

void main() {
  group('PackingCategory', () {
    test('defines all 7 required categories with exact labels', () {
      expect(PackingCategory.values.map((c) => c.label), [
        'Clothes',
        'Toiletries',
        'Tech',
        'Documents',
        'Medicines',
        'Food & Snacks',
        'Other',
      ]);
    });

    test('fromDbKey parses known keys and falls back to other', () {
      for (final category in PackingCategory.values) {
        expect(PackingCategory.fromDbKey(category.dbKey), category);
      }
      expect(PackingCategory.fromDbKey('invalid'), PackingCategory.other);
      expect(PackingCategory.fromDbKey(null), PackingCategory.other);
    });
  });
}
