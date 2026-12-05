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
  });
}
