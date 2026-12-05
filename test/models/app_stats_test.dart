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

    test('MonthlyTripCount compares monthStart and tripCount in equality', () {
      final dec1 = MonthlyTripCount(
        monthStart: DateTime(2026, 12, 1),
        tripCount: 3,
      );
      final dec2 = MonthlyTripCount(
        monthStart: DateTime(2026, 12, 1),
        tripCount: 4,
      );
      final jan = MonthlyTripCount(
        monthStart: DateTime(2027, 1, 1),
        tripCount: 3,
      );
      expect(dec1 == dec2, isFalse);
      expect(dec1 == jan, isFalse);
      expect(jan.monthLabel, 'January 2027');
      expect(dec1.hashCode, MonthlyTripCount(monthStart: DateTime(2026, 12, 1), tripCount: 3).hashCode);
    });

    test('AppStats exposes all summary properties accurately', () {
      final monthly = [
        MonthlyTripCount(monthStart: DateTime(2026, 11, 1), tripCount: 1),
        MonthlyTripCount(monthStart: DateTime(2026, 12, 1), tripCount: 2),
      ];
      final stats = AppStats(
        totalTrips: 3,
        completedTrips: 1,
        upcomingTrips: 1,
        ongoingTrips: 1,
        totalItems: 20,
        totalItemsPacked: 15,
        overallCompletionPercent: 75,
        mostVisitedDestination: 'Kyoto',
        mostVisitedDestinationCount: 2,
        itemsPackedByCategory: const {
          PackingCategory.clothes: 8,
          PackingCategory.tech: 7,
        },
        monthlyTripCounts: monthly,
      );
      expect(stats.totalTrips, 3);
      expect(stats.completedTrips, 1);
      expect(stats.upcomingTrips, 1);
      expect(stats.ongoingTrips, 1);
      expect(stats.overallCompletionPercent, 75);
      expect(stats.mostVisitedDestination, 'Kyoto');
      expect(stats.mostVisitedDestinationCount, 2);
      expect(stats.monthlyTripCounts.length, 2);
    });

    test('MonthlyTripCount handles leap month and multi-digit counts', () {
      final feb = MonthlyTripCount(
        monthStart: DateTime(2024, 2, 1),
        tripCount: 12,
      );
      expect(feb.monthLabel, 'February 2024');
      expect(feb.tripCount, 12);
    });

    test('AppStats handles zero packed items with non-zero totalItems', () {
      const stats = AppStats(
        totalTrips: 1,
        completedTrips: 0,
        upcomingTrips: 1,
        ongoingTrips: 0,
        totalItems: 12,
        totalItemsPacked: 0,
        overallCompletionPercent: 0,
        mostVisitedDestination: 'Lisbon',
        mostVisitedDestinationCount: 1,
        itemsPackedByCategory: {},
        monthlyTripCounts: [],
      );
      expect(stats.totalItems, 12);
      expect(stats.totalItemsPacked, 0);
      expect(stats.overallCompletionPercent, 0);
      expect(stats.itemsPackedByCategory, isEmpty);
    });
  });
}
