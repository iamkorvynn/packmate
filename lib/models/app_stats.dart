import '../utils/formatters.dart';
import 'packing_category.dart';

/// Trip count aggregated for a single calendar month.
class MonthlyTripCount {
  const MonthlyTripCount({
    required this.monthStart,
    required this.tripCount,
  });

  /// First day of the local month (year, month, 1).
  final DateTime monthStart;

  /// Number of trips starting in this month.
  final int tripCount;

  /// Formatted month header (e.g. `December 2026`).
  String get monthLabel => DateFormatter.formatMonthYear(monthStart);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MonthlyTripCount &&
        other.monthStart == monthStart &&
        other.tripCount == tripCount;
  }

  @override
  int get hashCode => Object.hash(monthStart, tripCount);
}

/// Aggregated statistics across all trips and packing items.
class AppStats {
  const AppStats({
    required this.totalTrips,
    required this.completedTrips,
    required this.upcomingTrips,
    required this.ongoingTrips,
    required this.totalItems,
    required this.totalItemsPacked,
    required this.overallCompletionPercent,
    required this.mostVisitedDestination,
    required this.mostVisitedDestinationCount,
    required this.itemsPackedByCategory,
    required this.monthlyTripCounts,
  });

  /// Empty stats when no trips or items exist.
  static const AppStats empty = AppStats(
    totalTrips: 0,
    completedTrips: 0,
    upcomingTrips: 0,
    ongoingTrips: 0,
    totalItems: 0,
    totalItemsPacked: 0,
    overallCompletionPercent: 0,
    mostVisitedDestination: null,
    mostVisitedDestinationCount: 0,
    itemsPackedByCategory: {},
    monthlyTripCounts: [],
  );

  final int totalTrips;
  final int completedTrips;
  final int upcomingTrips;
  final int ongoingTrips;
  final int totalItems;
  final int totalItemsPacked;
  final int overallCompletionPercent;
  final String? mostVisitedDestination;
  final int mostVisitedDestinationCount;
  final Map<PackingCategory, int> itemsPackedByCategory;
  final List<MonthlyTripCount> monthlyTripCounts;
}
