import 'package:flutter_test/flutter_test.dart';
import 'package:packmate/models/travel_mode.dart';

void main() {
  group('TravelMode', () {
    test('exposes expected modes and labels', () {
      expect(TravelMode.values.map((e) => e.label), [
        'Flight',
        'Train',
        'Road',
        'Other',
      ]);
    });

    test('fromDbKey parses known keys and falls back to other', () {
      for (final mode in TravelMode.values) {
        expect(TravelMode.fromDbKey(mode.dbKey), mode);
      }
      expect(TravelMode.fromDbKey('unknown'), TravelMode.other);
      expect(TravelMode.fromDbKey(null), TravelMode.other);
    });
  });
}
