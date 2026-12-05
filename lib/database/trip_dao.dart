import '../models/trip.dart';
import 'database_helper.dart';
import 'database_schema.dart';

/// Data access object for persisting and querying [Trip] records in SQLite.
class TripDao {
  const TripDao(this._dbHelper);

  final DatabaseHelper _dbHelper;

  /// Inserts a new [trip] and returns the persisted copy with its generated id.
  Future<Trip> insert(Trip trip) async {
    final db = await _dbHelper.database;
    final id = await db.insert(DatabaseSchema.tableTrips, trip.toMap());
    return trip.copyWith(id: id);
  }

  /// Fetches a single trip by [id], or null if not found.
  Future<Trip?> getById(int id) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DatabaseSchema.tableTrips,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Trip.fromMap(rows.first);
  }

  /// Fetches all trips ordered by start date.
  Future<List<Trip>> getAll({bool ascending = true}) async {
    final db = await _dbHelper.database;
    final order = ascending ? 'ASC' : 'DESC';
    final rows = await db.query(
      DatabaseSchema.tableTrips,
      orderBy: 'start_date $order, id $order',
    );
    return rows.map(Trip.fromMap).toList();
  }

  /// Updates an existing [trip] by id and returns the number of updated rows.
  Future<int> update(Trip trip) async {
    if (trip.id == null) {
      throw ArgumentError('Cannot update a trip without an id.');
    }
    final db = await _dbHelper.database;
    return db.update(
      DatabaseSchema.tableTrips,
      trip.toMap(),
      where: 'id = ?',
      whereArgs: [trip.id],
    );
  }

  /// Deletes the trip with [id] (cascading to its lists and items).
  Future<int> delete(int id) async {
    final db = await _dbHelper.database;
    return db.delete(
      DatabaseSchema.tableTrips,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
