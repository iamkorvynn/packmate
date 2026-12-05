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

    test('exposes distinct non-empty dbKeys for every mode', () {
      final keys = TravelMode.values.map((m) => m.dbKey).toSet();
      expect(keys.length, TravelMode.values.length);
      expect(keys, containsAll(['flight', 'train', 'road', 'other']));
    });

    test('fromDbKey handles empty string and case mismatch via fallback', () {
      expect(TravelMode.fromDbKey(''), TravelMode.other);
      expect(TravelMode.fromDbKey('FLIGHT'), TravelMode.other);
    });

    test('every mode exposes non-empty label and round-trips through dbKey', () {
      for (final mode in TravelMode.values) {
        expect(mode.label.trim(), isNotEmpty);
        expect(TravelMode.fromDbKey(mode.dbKey), mode);
      }
    });
  });
}
