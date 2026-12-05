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
  });
}
