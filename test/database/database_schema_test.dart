import 'package:flutter_test/flutter_test.dart';
import 'package:packmate/database/database_schema.dart';

void main() {
  group('DatabaseSchema', () {
    test('defines expected table names and schema version', () {
      expect(DatabaseSchema.databaseVersion, 1);
      expect(DatabaseSchema.tableTrips, 'trips');
      expect(DatabaseSchema.tablePackingLists, 'packing_lists');
      expect(DatabaseSchema.tablePackingItems, 'packing_items');
      expect(DatabaseSchema.tableSettings, 'settings');
      expect(DatabaseSchema.createStatements.length, 8);
    });

    test('defines expected database file name', () {
      expect(DatabaseSchema.databaseFileName, 'packmate.db');
    });

    test('creates all 4 tables with foreign key cascades', () {
      final ddl = DatabaseSchema.createStatements.join('\n');
      expect(ddl, contains('CREATE TABLE trips'));
      expect(ddl, contains('CREATE TABLE packing_lists'));
      expect(ddl, contains('CREATE TABLE packing_items'));
      expect(ddl, contains('CREATE TABLE settings'));
      expect(ddl, contains('ON DELETE CASCADE'));
    });

    test('defines all 4 query performance indexes', () {
      final indexStatements = DatabaseSchema.createStatements
          .where((s) => s.startsWith('CREATE INDEX'))
          .toList();
      expect(indexStatements.length, 4);
      expect(indexStatements[0], contains('idx_trips_start_date'));
      expect(indexStatements[1], contains('idx_packing_lists_trip'));
      expect(indexStatements[2], contains('idx_packing_items_list'));
      expect(indexStatements[3], contains('idx_packing_items_trip'));
    });
  });
}
