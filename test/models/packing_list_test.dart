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
  });
}
