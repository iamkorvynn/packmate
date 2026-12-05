import '../utils/date_utils.dart';
import 'item_priority.dart';
import 'packing_category.dart';

/// Represents an individual item inside a [PackingList].
class PackingItem {
  PackingItem({
    this.id,
    required this.listId,
    required this.tripId,
    required String name,
    this.category = PackingCategory.other,
    this.quantity = 1,
    this.priority = ItemPriority.essential,
    this.isPacked = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : name = name.trim(),
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  /// Database primary key, null before insertion.
  final int? id;

  /// Foreign key referencing the parent packing list.
  final int listId;

  /// Foreign key referencing the parent trip.
  final int tripId;

  /// Item name (must not be blank).
  final String name;

  /// Packing category.
  final PackingCategory category;

  /// Item quantity (must be >= 1).
  final int quantity;

  /// Item priority level.
  final ItemPriority priority;

  /// Whether the item has been packed.
  final bool isPacked;

  /// Creation timestamp in local time.
  final DateTime createdAt;

  /// Last update timestamp in local time.
  final DateTime updatedAt;

  /// Validates item invariants and returns an error message or null.
  String? validate() {
    if (name.trim().isEmpty) return 'Item name is required.';
    if (quantity < 1) return 'Quantity must be at least 1.';
    return null;
  }

  /// Creates a modified copy of this [PackingItem].
  PackingItem copyWith({
    int? id,
    int? listId,
    int? tripId,
    String? name,
    PackingCategory? category,
    int? quantity,
    ItemPriority? priority,
    bool? isPacked,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PackingItem(
      id: id ?? this.id,
      listId: listId ?? this.listId,
      tripId: tripId ?? this.tripId,
      name: name ?? this.name,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      priority: priority ?? this.priority,
      isPacked: isPacked ?? this.isPacked,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Serializes this [PackingItem] to a SQLite row map.
  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'list_id': listId,
      'trip_id': tripId,
      'name': name,
      'category': category.dbKey,
      'quantity': quantity,
      'priority': priority.dbKey,
      'is_packed': isPacked ? 1 : 0,
      'created_at': DateUtilsX.timestampToUtcMillis(createdAt),
      'updated_at': DateUtilsX.timestampToUtcMillis(updatedAt),
    };
  }

  /// Hydrates a [PackingItem] from a SQLite row map.
  factory PackingItem.fromMap(Map<String, Object?> map) {
    return PackingItem(
      id: map['id'] as int?,
      listId: map['list_id'] as int,
      tripId: map['trip_id'] as int,
      name: map['name'] as String,
      category: PackingCategory.fromDbKey(map['category'] as String?),
      quantity: map['quantity'] as int,
      priority: ItemPriority.fromDbKey(map['priority'] as String?),
      isPacked: (map['is_packed'] as int) == 1,
      createdAt: DateUtilsX.timestampFromUtcMillis(map['created_at'] as int),
      updatedAt: DateUtilsX.timestampFromUtcMillis(map['updated_at'] as int),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PackingItem &&
        other.id == id &&
        other.listId == listId &&
        other.tripId == tripId &&
        other.name == name &&
        other.category == category &&
        other.quantity == quantity &&
        other.priority == priority &&
        other.isPacked == isPacked;
  }

  @override
  int get hashCode => Object.hash(
    id,
    listId,
    tripId,
    name,
    category,
    quantity,
    priority,
    isPacked,
  );
}
