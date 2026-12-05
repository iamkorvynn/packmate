import 'package:flutter_test/flutter_test.dart';
import 'package:packmate/app.dart';
import 'package:packmate/database/database_helper.dart';
import 'package:packmate/services/app_controller.dart';
import 'package:packmate/services/notification_scheduler.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _FakeScheduler implements NotificationScheduler {
  @override
  Future<void> cancel(int id) async {}

  @override
  Future<void> cancelAll() async {}

  @override
  Future<void> initialize() async {}

  @override
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledAt,
    String? payload,
  }) async {}
}

void main() {
  sqfliteFfiInit();

  testWidgets('PackMateApp boots empty without demo data', (tester) async {
    final dbHelper = DatabaseHelper(
      databaseFactoryOverride: databaseFactoryFfi,
      pathOverride: inMemoryDatabasePath,
    );
    final controller = AppController.create(
      dbHelper: dbHelper,
      scheduler: _FakeScheduler(),
      clock: () => DateTime(2026, 12, 5, 9, 0),
    );

    await tester.runAsync(() => controller.initialize());
    await tester.pumpWidget(PackMateApp(controller: controller));
    await tester.pump();

    expect(find.text('PackMate'), findsOneWidget);
    expect(find.text('No upcoming trips yet'), findsOneWidget);

    await tester.runAsync(() => dbHelper.close());
  });
}
