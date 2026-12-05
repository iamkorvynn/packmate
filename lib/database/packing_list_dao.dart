import '../models/packing_list.dart';
import 'database_helper.dart';
import 'database_schema.dart';

/// Data access object for per-trip [PackingList] records.
class PackingListDao {
  const PackingListDao(this._dbHelper);

  final DatabaseHelper _dbHelper;

  /// Inserts a new packing [list] and returns it with its generated id.
  Future<PackingList> insert(PackingList list) async {
    final db = await _dbHelper.database;
    final id = await db.insert(
      DatabaseSchema.tablePackingLists,
      list.toMap(),
    );
    return list.copyWith(id: id);
  }

  /// Fetches a packing list by [id], or null if not found.
  Future<PackingList?> getById(int id) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DatabaseSchema.tablePackingLists,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return PackingList.fromMap(rows.first);
  }

  /// Returns all packing lists for [tripId], ordered by creation time and id.
  Future<List<PackingList>> getForTrip(int tripId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DatabaseSchema.tablePackingLists,
      where: 'trip_id = ?',
      whereArgs: [tripId],
      orderBy: 'created_at ASC, id ASC',
    );
    return rows.map(PackingList.fromMap).toList();
  }

  /// Updates an existing packing [list].
  Future<int> update(PackingList list) async {
    if (list.id == null) {
      throw ArgumentError('Cannot update a packing list without an id.');
    }
    final db = await _dbHelper.database;
    return db.update(
      DatabaseSchema.tablePackingLists,
      list.toMap(),
      where: 'id = ?',
      whereArgs: [list.id],
    );
  }

  /// Deletes the packing list with [id] (cascading to its items).
  Future<int> delete(int id) async {
    final db = await _dbHelper.database;
    return db.delete(
      DatabaseSchema.tablePackingLists,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
