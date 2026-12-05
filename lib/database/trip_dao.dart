import '../models/travel_mode.dart';
import '../models/trip.dart';
import '../models/trip_status.dart';
import '../utils/date_utils.dart';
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

  /// Queries trips filtered by search [query], [travelMode], and [status],
  /// sorted by start date.
  Future<List<Trip>> queryTrips({
    String query = '',
    TravelMode? travelMode,
    TripStatus? status,
    bool ascending = true,
    DateTime? now,
  }) async {
    final db = await _dbHelper.database;
    final whereParts = <String>[];
    final whereArgs = <Object?>[];

    final trimmed = query.trim();
    if (trimmed.isNotEmpty) {
      final like = '%${trimmed.toLowerCase()}%';
      whereParts.add('(LOWER(name) LIKE ? OR LOWER(destination) LIKE ?)');
      whereArgs.addAll([like, like]);
    }
    if (travelMode != null) {
      whereParts.add('travel_mode = ?');
      whereArgs.add(travelMode.dbKey);
    }

    final order = ascending ? 'ASC' : 'DESC';
    final rows = await db.query(
      DatabaseSchema.tableTrips,
      where: whereParts.isEmpty ? null : whereParts.join(' AND '),
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: 'start_date $order, id $order',
    );
    final trips = rows.map(Trip.fromMap);
    if (status == null) return trips.toList();
    final ref = now ?? DateTime.now();
    return trips.where((t) => t.statusAt(ref) == status).toList();
  }

  /// Returns trips starting within the next [days] local calendar days
  /// (including today), sorted by soonest start date.
  Future<List<Trip>> getUpcomingWithinDays(int days, {DateTime? now}) async {
    final ref = DateUtilsX.localDay(now ?? DateTime.now());
    final endLimit = DateUtilsX.addDays(ref, days);
    final startMillis = DateUtilsX.toUtcMillis(ref);
    final endMillis = DateUtilsX.toUtcMillis(endLimit);

    final db = await _dbHelper.database;
    final rows = await db.query(
      DatabaseSchema.tableTrips,
      where: 'start_date >= ? AND start_date <= ?',
      whereArgs: [startMillis, endMillis],
      orderBy: 'start_date ASC, id ASC',
    );
    return rows.map(Trip.fromMap).toList();
  }
}
