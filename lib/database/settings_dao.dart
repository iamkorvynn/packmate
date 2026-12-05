import 'package:sqflite/sqflite.dart';

import '../models/app_settings.dart';
import 'database_helper.dart';
import 'database_schema.dart';

/// Data access object for reading and persisting [AppSettings] in SQLite.
class SettingsDao {
  const SettingsDao(this._dbHelper);

  final DatabaseHelper _dbHelper;

  /// Loads persisted settings, returning defaults for any missing keys.
  Future<AppSettings> load() async {
    final db = await _dbHelper.database;
    final rows = await db.query(DatabaseSchema.tableSettings);
    final map = <String, String>{};
    for (final row in rows) {
      final key = row['key'] as String?;
      final value = row['value'] as String?;
      if (key != null && value != null) {
        map[key] = value;
      }
    }
    return AppSettings.fromSettingsMap(map);
  }

  /// Persists all [settings] entries inside a single SQLite transaction.
  Future<void> save(AppSettings settings) async {
    final db = await _dbHelper.database;
    final entries = settings.toSettingsMap();
    await db.transaction((txn) async {
      for (final entry in entries.entries) {
        await txn.insert(
          DatabaseSchema.tableSettings,
          {'key': entry.key, 'value': entry.value},
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }
}
