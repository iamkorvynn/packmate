/// SQLite table names, column constants, and DDL statements for PackMate.
class DatabaseSchema {
  const DatabaseSchema._();

  static const int databaseVersion = 1;
  static const String databaseFileName = 'packmate.db';

  static const String tableTrips = 'trips';
  static const String tablePackingLists = 'packing_lists';
  static const String tablePackingItems = 'packing_items';
  static const String tableSettings = 'settings';

  /// All table creation DDL statements executed on fresh database creation.
  static const List<String> createStatements = [
    '''
    CREATE TABLE $tableTrips (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      destination TEXT NOT NULL,
      start_date INTEGER NOT NULL,
      end_date INTEGER,
      travel_mode TEXT NOT NULL,
      notes TEXT NOT NULL DEFAULT '',
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL
    )
    ''',
    '''
    CREATE TABLE $tablePackingLists (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      trip_id INTEGER NOT NULL,
      name TEXT NOT NULL,
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL,
      FOREIGN KEY (trip_id) REFERENCES $tableTrips(id) ON DELETE CASCADE
    )
    ''',
    '''
    CREATE TABLE $tablePackingItems (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      list_id INTEGER NOT NULL,
      trip_id INTEGER NOT NULL,
      name TEXT NOT NULL,
      category TEXT NOT NULL,
      quantity INTEGER NOT NULL DEFAULT 1,
      priority TEXT NOT NULL,
      is_packed INTEGER NOT NULL DEFAULT 0,
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL,
      FOREIGN KEY (list_id) REFERENCES $tablePackingLists(id) ON DELETE CASCADE,
      FOREIGN KEY (trip_id) REFERENCES $tableTrips(id) ON DELETE CASCADE
    )
    ''',
    '''
    CREATE TABLE $tableSettings (
      key TEXT PRIMARY KEY,
      value TEXT NOT NULL
    )
    ''',
    'CREATE INDEX idx_trips_start_date ON $tableTrips(start_date)',
    'CREATE INDEX idx_packing_lists_trip ON $tablePackingLists(trip_id)',
    'CREATE INDEX idx_packing_items_list ON $tablePackingItems(list_id)',
    'CREATE INDEX idx_packing_items_trip ON $tablePackingItems(trip_id)',
  ];
}
