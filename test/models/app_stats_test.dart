import 'package:flutter_test/flutter_test.dart';
import 'package:packmate/models/app_stats.dart';
import 'package:packmate/models/packing_category.dart';

void main() {
  group('AppStats', () {
    test('empty exposes zeroed totals and null destination', () {
      expect(AppStats.empty.totalTrips, 0);
      expect(AppStats.empty.completedTrips, 0);
      expect(AppStats.empty.upcomingTrips, 0);
      expect(AppStats.empty.ongoingTrips, 0);
      expect(AppStats.empty.totalItems, 0);
      expect(AppStats.empty.totalItemsPacked, 0);
      expect(AppStats.empty.overallCompletionPercent, 0);
      expect(AppStats.empty.mostVisitedDestination, isNull);
      expect(AppStats.empty.mostVisitedDestinationCount, 0);
      expect(AppStats.empty.itemsPackedByCategory, isEmpty);
      expect(AppStats.empty.monthlyTripCounts, isEmpty);
    });

    test('MonthlyTripCount formats monthLabel and supports equality', () {
      final a = MonthlyTripCount(
        monthStart: DateTime(2026, 12, 1),
        tripCount: 3,
      );
      final b = MonthlyTripCount(
        monthStart: DateTime(2026, 12, 1),
        tripCount: 3,
      );
      expect(a, b);
      expect(a.monthLabel, 'December 2026');
    });

    test('AppStats stores per-category counts', () {
      const stats = AppStats(
        totalTrips: 2,
        completedTrips: 1,
        upcomingTrips: 1,
        ongoingTrips: 0,
        totalItems: 10,
        totalItemsPacked: 7,
        overallCompletionPercent: 70,
        mostVisitedDestination: 'Tokyo',
        mostVisitedDestinationCount: 2,
        itemsPackedByCategory: {PackingCategory.clothes: 5},
        monthlyTripCounts: [],
      );
      expect(stats.itemsPackedByCategory[PackingCategory.clothes], 5);
    });
  });
}
