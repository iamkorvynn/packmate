import '../utils/date_utils.dart';

/// A named packing checklist belonging to a [Trip].
class PackingList {
  PackingList({
    this.id,
    required this.tripId,
    required String name,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : name = name.trim(),
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  /// Database primary key, null before insertion.
  final int? id;

  /// Foreign key referencing the parent trip.
  final int tripId;

  /// User-facing checklist name (e.g. "Main Bag", "Carry-on").
  final String name;

  /// Creation timestamp in local time.
  final DateTime createdAt;

  /// Last update timestamp in local time.
  final DateTime updatedAt;

  /// Validates list invariants and returns an error message or null.
  String? validate() {
    if (name.trim().isEmpty) return 'List name is required.';
    return null;
  }

  /// Creates a modified copy of this [PackingList].
  PackingList copyWith({
    int? id,
    int? tripId,
    String? name,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PackingList(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Serializes this [PackingList] to a SQLite row map.
  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'trip_id': tripId,
      'name': name,
      'created_at': DateUtilsX.timestampToUtcMillis(createdAt),
      'updated_at': DateUtilsX.timestampToUtcMillis(updatedAt),
    };
  }

  /// Hydrates a [PackingList] from a SQLite row map.
  factory PackingList.fromMap(Map<String, Object?> map) {
    return PackingList(
      id: map['id'] as int?,
      tripId: map['trip_id'] as int,
      name: map['name'] as String,
      createdAt: DateUtilsX.timestampFromUtcMillis(map['created_at'] as int),
      updatedAt: DateUtilsX.timestampFromUtcMillis(map['updated_at'] as int),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PackingList &&
        other.id == id &&
        other.tripId == tripId &&
        other.name == name;
  }

  @override
  int get hashCode => Object.hash(id, tripId, name);
}
