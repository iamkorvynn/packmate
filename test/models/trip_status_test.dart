import 'package:flutter_test/flutter_test.dart';
import 'package:packmate/models/trip_status.dart';

void main() {
  group('TripStatus', () {
    test('exposes upcoming, ongoing, and past labels', () {
      expect(TripStatus.values.map((s) => s.label), [
        'Upcoming',
        'Ongoing',
        'Past',
      ]);
    });
  });
}
