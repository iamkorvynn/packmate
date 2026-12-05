import 'package:flutter_test/flutter_test.dart';
import 'package:packmate/models/item_priority.dart';

void main() {
  group('ItemPriority', () {
    test('defines essential and nice-to-have labels', () {
      expect(ItemPriority.essential.label, 'Essential');
      expect(ItemPriority.niceToHave.label, 'Nice to have');
    });

    test('fromDbKey parses known keys and falls back to essential', () {
      for (final priority in ItemPriority.values) {
        expect(ItemPriority.fromDbKey(priority.dbKey), priority);
      }
      expect(ItemPriority.fromDbKey('unknown'), ItemPriority.essential);
      expect(ItemPriority.fromDbKey(null), ItemPriority.essential);
    });

    test('exposes distinct dbKeys and handles blank or uppercase fallback', () {
      final dbKeys = ItemPriority.values.map((p) => p.dbKey).toSet();
      expect(dbKeys.length, 2);
      expect(dbKeys, containsAll(['essential', 'nice_to_have']));
      expect(ItemPriority.fromDbKey(''), ItemPriority.essential);
      expect(ItemPriority.fromDbKey('NICE_TO_HAVE'), ItemPriority.essential);
    });

    test('round-trips every priority via dbKey and has non-empty labels', () {
      for (final p in ItemPriority.values) {
        expect(p.label.trim(), isNotEmpty);
        expect(ItemPriority.fromDbKey(p.dbKey), p);
      }
    });
  });
}
