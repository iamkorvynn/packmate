import '../models/packing_category.dart';
import '../models/packing_item.dart';
import '../utils/date_utils.dart';
import 'database_helper.dart';
import 'database_schema.dart';

/// Data access object for [PackingItem] records and live progress queries.
class PackingItemDao {
  const PackingItemDao(this._dbHelper);

  final DatabaseHelper _dbHelper;

  /// Inserts a single packing [item] and returns it with its generated id.
  Future<PackingItem> insert(PackingItem item) async {
    final db = await _dbHelper.database;
    final id = await db.insert(
      DatabaseSchema.tablePackingItems,
      item.toMap(),
    );
    return item.copyWith(id: id);
  }

  /// Inserts multiple [items] inside a single SQLite transaction.
  Future<List<PackingItem>> insertBatch(List<PackingItem> items) async {
    if (items.isEmpty) return const [];
    final db = await _dbHelper.database;
    return db.transaction((txn) async {
      final inserted = <PackingItem>[];
      for (final item in items) {
        final id = await txn.insert(
          DatabaseSchema.tablePackingItems,
          item.toMap(),
        );
        inserted.add(item.copyWith(id: id));
      }
      return inserted;
    });
  }

  /// Fetches a packing item by [id], or null if not found.
  Future<PackingItem?> getById(int id) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DatabaseSchema.tablePackingItems,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return PackingItem.fromMap(rows.first);
  }

  /// Queries items inside [listId] with optional category, packed state,
  /// and search [query] filters.
  Future<List<PackingItem>> getForList(
    int listId, {
    PackingCategory? category,
    bool? isPacked,
    String query = '',
  }) async {
    final db = await _dbHelper.database;
    final whereParts = <String>['list_id = ?'];
    final whereArgs = <Object?>[listId];

    if (category != null) {
      whereParts.add('category = ?');
      whereArgs.add(category.dbKey);
    }
    if (isPacked != null) {
      whereParts.add('is_packed = ?');
      whereArgs.add(isPacked ? 1 : 0);
    }
    final trimmed = query.trim();
    if (trimmed.isNotEmpty) {
      whereParts.add('LOWER(name) LIKE ?');
      whereArgs.add('%${trimmed.toLowerCase()}%');
    }

    final rows = await db.query(
      DatabaseSchema.tablePackingItems,
      where: whereParts.join(' AND '),
      whereArgs: whereArgs,
      orderBy: 'is_packed ASC, id ASC',
    );
    return rows.map(PackingItem.fromMap).toList();
  }

  /// Queries all items across [tripId] with optional search [query].
  Future<List<PackingItem>> getForTrip(
    int tripId, {
    String query = '',
  }) async {
    final db = await _dbHelper.database;
    final whereParts = <String>['trip_id = ?'];
    final whereArgs = <Object?>[tripId];

    final trimmed = query.trim();
    if (trimmed.isNotEmpty) {
      whereParts.add('LOWER(name) LIKE ?');
      whereArgs.add('%${trimmed.toLowerCase()}%');
    }

    final rows = await db.query(
      DatabaseSchema.tablePackingItems,
      where: whereParts.join(' AND '),
      whereArgs: whereArgs,
      orderBy: 'list_id ASC, is_packed ASC, id ASC',
    );
    return rows.map(PackingItem.fromMap).toList();
  }

  /// Updates an existing packing [item].
  Future<int> update(PackingItem item) async {
    if (item.id == null) {
      throw ArgumentError('Cannot update a packing item without an id.');
    }
    final db = await _dbHelper.database;
    return db.update(
      DatabaseSchema.tablePackingItems,
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  /// Sets [isPacked] for item [id].
  Future<int> setPacked(int id, bool isPacked, {DateTime? updatedAt}) async {
    final db = await _dbHelper.database;
    return db.update(
      DatabaseSchema.tablePackingItems,
      {
        'is_packed': isPacked ? 1 : 0,
        'updated_at': DateUtilsX.timestampToUtcMillis(
          updatedAt ?? DateTime.now(),
        ),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Deletes the packing item with [id].
  Future<int> delete(int id) async {
    final db = await _dbHelper.database;
    return db.delete(
      DatabaseSchema.tablePackingItems,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
