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

    test('exposes distinct dbKeys matching all 7 categories', () {
      final dbKeys = PackingCategory.values.map((c) => c.dbKey).toSet();
      expect(dbKeys.length, 7);
      expect(dbKeys, containsAll([
        'clothes',
        'toiletries',
        'tech',
        'documents',
        'medicines',
        'food_and_snacks',
        'other',
      ]));
    });

    test('fromDbKey handles blank string and mixed-case input via fallback', () {
      expect(PackingCategory.fromDbKey(''), PackingCategory.other);
      expect(PackingCategory.fromDbKey('CLOTHES'), PackingCategory.other);
    });

    test('every category has non-empty label and dbKey', () {
      for (final category in PackingCategory.values) {
        expect(category.label.trim(), isNotEmpty);
        expect(category.dbKey.trim(), isNotEmpty);
      }
    });
  });
}
