import '../utils/date_utils.dart';
import 'travel_mode.dart';
import 'trip_status.dart';

/// Represents a planned, ongoing, or past trip.
class Trip {
  Trip({
    this.id,
    required String name,
    required String destination,
    required DateTime startDate,
    DateTime? endDate,
    this.travelMode = TravelMode.flight,
    String notes = '',
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : name = name.trim(),
       destination = destination.trim(),
       startDate = DateUtilsX.localDay(startDate),
       endDate = endDate == null ? null : DateUtilsX.localDay(endDate),
       notes = notes.trim(),
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  /// Database primary key, null before insertion.
  final int? id;

  /// Trip title (e.g. "Kyoto Autumn").
  final String name;

  /// Destination city/country/place.
  final String destination;

  /// Local calendar start date.
  final DateTime startDate;

  /// Optional local calendar end date. Null indicates a single-day trip.
  final DateTime? endDate;

  /// Primary travel mode.
  final TravelMode travelMode;

  /// Optional trip notes.
  final String notes;

  /// Creation timestamp in local time.
  final DateTime createdAt;

  /// Last update timestamp in local time.
  final DateTime updatedAt;

  /// End date used for calculations; falls back to [startDate] when omitted.
  DateTime get effectiveEndDate => endDate ?? startDate;

  /// Inclusive trip length in calendar days (minimum 1).
  int get durationDays =>
      DateUtilsX.daysBetween(startDate, effectiveEndDate) + 1;

  /// Computes trip status relative to [now] (defaults to `DateTime.now()`).
  TripStatus statusAt([DateTime? now]) {
    final today = DateUtilsX.localDay(now ?? DateTime.now());
    if (startDate.isAfter(today)) return TripStatus.upcoming;
    if (effectiveEndDate.isBefore(today)) return TripStatus.past;
    return TripStatus.ongoing;
  }

  /// Calendar days until [startDate] relative to [now].
  int daysUntil([DateTime? now]) {
    return DateUtilsX.daysUntil(startDate, now: now);
  }

  /// Validates business invariants and returns an error message, or null.
  String? validate() {
    if (name.trim().isEmpty) return 'Trip name is required.';
    if (destination.trim().isEmpty) return 'Destination is required.';
    if (endDate != null && endDate!.isBefore(startDate)) {
      return 'End date cannot be before start date.';
    }
    return null;
  }

  /// Creates a modified copy of this [Trip].
  Trip copyWith({
    int? id,
    String? name,
    String? destination,
    DateTime? startDate,
    DateTime? endDate,
    bool clearEndDate = false,
    TravelMode? travelMode,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Trip(
      id: id ?? this.id,
      name: name ?? this.name,
      destination: destination ?? this.destination,
      startDate: startDate ?? this.startDate,
      endDate: clearEndDate ? null : (endDate ?? this.endDate),
      travelMode: travelMode ?? this.travelMode,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Serializes this [Trip] to a SQLite row map using UTC epoch millis.
  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'destination': destination,
      'start_date': DateUtilsX.toUtcMillis(startDate),
      'end_date': endDate == null ? null : DateUtilsX.toUtcMillis(endDate!),
      'travel_mode': travelMode.dbKey,
      'notes': notes,
      'created_at': DateUtilsX.timestampToUtcMillis(createdAt),
      'updated_at': DateUtilsX.timestampToUtcMillis(updatedAt),
    };
  }

  /// Hydrates a [Trip] from a SQLite row map.
  factory Trip.fromMap(Map<String, Object?> map) {
    final endMillis = map['end_date'] as int?;
    return Trip(
      id: map['id'] as int?,
      name: map['name'] as String,
      destination: map['destination'] as String,
      startDate: DateUtilsX.fromUtcMillis(map['start_date'] as int),
      endDate: endMillis == null ? null : DateUtilsX.fromUtcMillis(endMillis),
      travelMode: TravelMode.fromDbKey(map['travel_mode'] as String?),
      notes: (map['notes'] as String?) ?? '',
      createdAt: DateUtilsX.timestampFromUtcMillis(map['created_at'] as int),
      updatedAt: DateUtilsX.timestampFromUtcMillis(map['updated_at'] as int),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Trip &&
        other.id == id &&
        other.name == name &&
        other.destination == destination &&
        other.startDate == startDate &&
        other.endDate == endDate &&
        other.travelMode == travelMode &&
        other.notes == notes;
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    destination,
    startDate,
    endDate,
    travelMode,
    notes,
  );
}
