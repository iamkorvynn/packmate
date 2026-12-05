import 'package:flutter_test/flutter_test.dart';
import 'package:packmate/models/packing_list.dart';

void main() {
  group('PackingList', () {
    test('trims name and validates non-blank name', () {
      final valid = PackingList(tripId: 1, name: '  Carry-on  ');
      expect(valid.name, 'Carry-on');
      expect(valid.validate(), isNull);

      final invalid = PackingList(tripId: 1, name: '   ');
      expect(invalid.validate(), 'List name is required.');
    });

    test('toMap and fromMap round-trip fields accurately', () {
      final ts = DateTime(2026, 12, 5, 10, 0);
      final list = PackingList(
        id: 7,
        tripId: 2,
        name: 'Checked Bag',
        createdAt: ts,
        updatedAt: ts,
      );
      final restored = PackingList.fromMap(list.toMap());
      expect(restored, list);
      expect(restored.copyWith(name: 'Daypack').name, 'Daypack');
    });

    test('supports equality and hashCode independent of timestamps', () {
      final a = PackingList(
        id: 1,
        tripId: 4,
        name: 'Backpack',
        createdAt: DateTime(2026, 12, 1),
        updatedAt: DateTime(2026, 12, 1),
      );
      final b = PackingList(
        id: 1,
        tripId: 4,
        name: 'Backpack',
        createdAt: DateTime(2026, 12, 5),
        updatedAt: DateTime(2026, 12, 5),
      );
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a == b.copyWith(name: 'Suitcase'), isFalse);
      expect(a == b.copyWith(tripId: 5), isFalse);
    });

    test('toMap omits null id and validate rejects empty string', () {
      final unsaved = PackingList(tripId: 2, name: 'Main List');
      final map = unsaved.toMap();
      expect(map.containsKey('id'), isFalse);
      expect(map['trip_id'], 2);
      expect(map['name'], 'Main List');
      expect(PackingList(tripId: 2, name: '').validate(), 'List name is required.');
    });

    test('copyWith preserves id and tripId when updating name', () {
      final list = PackingList(id: 9, tripId: 3, name: 'Carry-on');
      final renamed = list.copyWith(name: '  Cabin Bag  ');
      expect(renamed.id, 9);
      expect(renamed.tripId, 3);
      expect(renamed.name, 'Cabin Bag');
    });
  });
}
