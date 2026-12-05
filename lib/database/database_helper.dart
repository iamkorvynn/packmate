import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'database_schema.dart';

/// Manages the local SQLite database connection, schema creation, and resets.
class DatabaseHelper {
  DatabaseHelper({
    this.databaseFactoryOverride,
    this.pathOverride,
  });

  final DatabaseFactory? databaseFactoryOverride;
  final String? pathOverride;
  Database? _database;

  /// Returns the open [Database] instance, initializing it lazily if needed.
  Future<Database> get database async {
    final existing = _database;
    if (existing != null && existing.isOpen) return existing;
    final opened = await _openDatabase();
    _database = opened;
    return opened;
  }

  Future<Database> _openDatabase() async {
    final factory = databaseFactoryOverride ?? databaseFactory;
    final String dbPath;
    if (pathOverride != null) {
      dbPath = pathOverride!;
    } else {
      final dir = await factory.getDatabasesPath();
      dbPath = p.join(dir, DatabaseSchema.databaseFileName);
    }

    return factory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: DatabaseSchema.databaseVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (db, version) async {
          for (final stmt in DatabaseSchema.createStatements) {
            await db.execute(stmt);
          }
        },
      ),
    );
  }

  /// Removes all user trips, packing lists, items, and settings from SQLite.
  Future<void> clearAllData() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete(DatabaseSchema.tablePackingItems);
      await txn.delete(DatabaseSchema.tablePackingLists);
      await txn.delete(DatabaseSchema.tableTrips);
      await txn.delete(DatabaseSchema.tableSettings);
    });
  }

  /// Closes the underlying SQLite connection if currently open.
  Future<void> close() async {
    final existing = _database;
    _database = null;
    if (existing != null && existing.isOpen) {
      await existing.close();
    }
  }
}
