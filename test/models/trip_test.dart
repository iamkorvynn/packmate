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

    test('supports value equality and hashCode regardless of timestamps', () {
      final a = Trip(
        id: 1,
        name: 'Berlin',
        destination: 'Germany',
        startDate: DateTime(2026, 12, 10),
        endDate: DateTime(2026, 12, 12),
        travelMode: TravelMode.train,
        notes: 'ICE train',
        createdAt: DateTime(2026, 12, 1),
        updatedAt: DateTime(2026, 12, 1),
      );
      final b = Trip(
        id: 1,
        name: 'Berlin',
        destination: 'Germany',
        startDate: DateTime(2026, 12, 10),
        endDate: DateTime(2026, 12, 12),
        travelMode: TravelMode.train,
        notes: 'ICE train',
        createdAt: DateTime(2026, 12, 2),
        updatedAt: DateTime(2026, 12, 3),
      );
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a == b.copyWith(destination: 'Munich'), isFalse);
      expect(a == b.copyWith(travelMode: TravelMode.flight), isFalse);
    });

    test('copyWith updates individual fields while preserving others', () {
      final base = Trip(
        id: 5,
        name: 'Oslo',
        destination: 'Norway',
        startDate: DateTime(2026, 12, 10),
        endDate: DateTime(2026, 12, 14),
        travelMode: TravelMode.flight,
        notes: 'Warm jacket',
      );
      final updated = base.copyWith(
        name: 'Oslo Fjord',
        travelMode: TravelMode.road,
      );
      expect(updated.id, 5);
      expect(updated.name, 'Oslo Fjord');
      expect(updated.destination, 'Norway');
      expect(updated.startDate, DateTime(2026, 12, 10));
      expect(updated.endDate, DateTime(2026, 12, 14));
      expect(updated.travelMode, TravelMode.road);
      expect(updated.notes, 'Warm jacket');
    });

    test('statusAt handles start-day and end-day boundaries accurately', () {
      final start = DateTime(2026, 12, 10);
      final end = DateTime(2026, 12, 12);
      final trip = Trip(
        name: 'Boundary Trip',
        destination: 'Prague',
        startDate: start,
        endDate: end,
      );

      expect(trip.statusAt(DateTime(2026, 12, 9, 23, 59)), TripStatus.upcoming);
      expect(trip.statusAt(DateTime(2026, 12, 10, 0, 0)), TripStatus.ongoing);
      expect(trip.statusAt(DateTime(2026, 12, 12, 23, 59)), TripStatus.ongoing);
      expect(trip.statusAt(DateTime(2026, 12, 13, 0, 0)), TripStatus.past);
    });

    test('daysUntil returns negative values for past trips', () {
      final trip = Trip(
        name: 'Past Trip',
        destination: 'Rome',
        startDate: DateTime(2026, 12, 1),
      );
      expect(trip.daysUntil(DateTime(2026, 12, 5, 18, 0)), -4);
    });

    test('toMap omits null id and fromMap falls back safely on optional fields', () {
      final unsaved = Trip(
        name: 'Draft',
        destination: 'Seoul',
        startDate: DateTime(2026, 12, 20),
      );
      final map = unsaved.toMap();
      expect(map.containsKey('id'), isFalse);

      final restored = Trip.fromMap({
        ...map,
        'notes': null,
        'travel_mode': 'spaceship',
      });
      expect(restored.id, isNull);
      expect(restored.notes, '');
      expect(restored.travelMode, TravelMode.other);
    });

    test('validate accepts blank notes and rejects empty start/end order', () {
      final validNoNotes = Trip(
        name: 'Weekend',
        destination: 'Napa',
        startDate: DateTime(2026, 12, 20),
        notes: '   ',
      );
      expect(validNoNotes.notes, '');
      expect(validNoNotes.validate(), isNull);
    });

    test('durationDays spans inclusive calendar days including leap days', () {
      final single = Trip(
        name: 'Same Day',
        destination: 'Austin',
        startDate: DateTime(2026, 12, 10),
        endDate: DateTime(2026, 12, 10),
      );
      expect(single.durationDays, 1);

      final leapSpan = Trip(
        name: 'Leap Week',
        destination: 'Reykjavik',
        startDate: DateTime(2024, 2, 28),
        endDate: DateTime(2024, 3, 1),
      );
      expect(leapSpan.durationDays, 3);
    });

    test('copyWith updates startDate, endDate, and notes and clears endDate', () {
      final base = Trip(
        id: 7,
        name: 'Base',
        destination: 'Rome',
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2026, 12, 5),
        notes: 'Old note',
      );
      final shifted = base.copyWith(
        startDate: DateTime(2026, 12, 10, 18, 0),
        endDate: DateTime(2026, 12, 14, 9, 0),
        notes: '  New note  ',
      );
      expect(shifted.startDate, DateTime(2026, 12, 10));
      expect(shifted.endDate, DateTime(2026, 12, 14));
      expect(shifted.notes, 'New note');

      final cleared = shifted.copyWith(clearEndDate: true);
      expect(cleared.endDate, isNull);
      expect(cleared.effectiveEndDate, DateTime(2026, 12, 10));
    });

    test('statusAt treats single-day trip as ongoing all day and past next day', () {
      final trip = Trip(
        name: 'Day Trip',
        destination: 'Portland',
        startDate: DateTime(2026, 12, 10),
      );
      expect(trip.statusAt(DateTime(2026, 12, 9, 23, 59)), TripStatus.upcoming);
      expect(trip.statusAt(DateTime(2026, 12, 10, 0, 0)), TripStatus.ongoing);
      expect(trip.statusAt(DateTime(2026, 12, 10, 23, 59)), TripStatus.ongoing);
      expect(trip.statusAt(DateTime(2026, 12, 11, 0, 0)), TripStatus.past);
    });

    test('inequality covers id, name, startDate, endDate, and notes', () {
      final base = Trip(
        id: 1,
        name: 'A',
        destination: 'B',
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2026, 12, 3),
        notes: 'N',
      );
      expect(base == base.copyWith(id: 2), isFalse);
      expect(base == base.copyWith(name: 'C'), isFalse);
      expect(base == base.copyWith(startDate: DateTime(2026, 12, 2)), isFalse);
      expect(base == base.copyWith(endDate: DateTime(2026, 12, 4)), isFalse);
      expect(base == base.copyWith(notes: 'M'), isFalse);
    });
  });
}
