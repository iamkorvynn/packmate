import 'package:flutter_test/flutter_test.dart';
import 'package:packmate/models/travel_mode.dart';
import 'package:packmate/models/trip.dart';
import 'package:packmate/models/trip_status.dart';

void main() {
  group('Trip', () {
    test('normalizes dates and treats null endDate as single-day trip', () {
      final trip = Trip(
        name: '  Day Hike  ',
        destination: '  Blue Ridge ',
        startDate: DateTime(2026, 12, 10, 14, 30),
        notes: '  Bring water  ',
      );

      expect(trip.name, 'Day Hike');
      expect(trip.destination, 'Blue Ridge');
      expect(trip.notes, 'Bring water');
      expect(trip.startDate, DateTime(2026, 12, 10));
      expect(trip.endDate, isNull);
      expect(trip.effectiveEndDate, DateTime(2026, 12, 10));
      expect(trip.durationDays, 1);
    });

    test('computes statusAt accurately for upcoming, ongoing, and past', () {
      final now = DateTime(2026, 12, 5, 19, 0);

      final upcoming = Trip(
        name: 'Tokyo',
        destination: 'Japan',
        startDate: DateTime(2026, 12, 6),
        endDate: DateTime(2026, 12, 12),
      );
      expect(upcoming.statusAt(now), TripStatus.upcoming);
      expect(upcoming.daysUntil(now), 1);

      final singleDayOngoing = Trip(
        name: 'Errand',
        destination: 'Austin',
        startDate: DateTime(2026, 12, 5),
      );
      expect(singleDayOngoing.statusAt(now), TripStatus.ongoing);
      expect(singleDayOngoing.daysUntil(now), 0);

      final multiDayOngoing = Trip(
        name: 'Conference',
        destination: 'Chicago',
        startDate: DateTime(2026, 12, 3),
        endDate: DateTime(2026, 12, 5),
      );
      expect(multiDayOngoing.statusAt(now), TripStatus.ongoing);

      final past = Trip(
        name: 'Paris',
        destination: 'France',
        startDate: DateTime(2026, 11, 20),
        endDate: DateTime(2026, 11, 25),
      );
      expect(past.statusAt(now), TripStatus.past);
    });

    test('validate enforces required fields and endDate >= startDate', () {
      expect(
        Trip(
          name: '   ',
          destination: 'Rome',
          startDate: DateTime(2026, 12, 10),
        ).validate(),
        'Trip name is required.',
      );
      expect(
        Trip(
          name: 'Trip',
          destination: ' ',
          startDate: DateTime(2026, 12, 10),
        ).validate(),
        'Destination is required.',
      );
      expect(
        Trip(
          name: 'Trip',
          destination: 'Rome',
          startDate: DateTime(2026, 12, 10),
          endDate: DateTime(2026, 12, 9),
        ).validate(),
        'End date cannot be before start date.',
      );
      expect(
        Trip(
          name: 'Trip',
          destination: 'Rome',
          startDate: DateTime(2026, 12, 10),
          endDate: DateTime(2026, 12, 10),
        ).validate(),
        isNull,
      );
    });

    test('toMap and fromMap round-trip all fields including null endDate', () {
      final created = DateTime(2026, 12, 5, 8, 0);
      final updated = DateTime(2026, 12, 5, 9, 30);
      final trip = Trip(
        id: 42,
        name: 'Alps Rail',
        destination: 'Zurich',
        startDate: DateTime(2026, 12, 20),
        endDate: DateTime(2026, 12, 24),
        travelMode: TravelMode.train,
        notes: 'Window seat',
        createdAt: created,
        updatedAt: updated,
      );

      final map = trip.toMap();
      final restored = Trip.fromMap(map);
      expect(restored, trip);
      expect(restored.durationDays, 5);

      final singleDay = trip.copyWith(clearEndDate: true);
      final restoredSingle = Trip.fromMap(singleDay.toMap());
      expect(restoredSingle.endDate, isNull);
      expect(restoredSingle.durationDays, 1);
    });
  });
}
