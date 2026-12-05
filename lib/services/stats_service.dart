import '../database/packing_item_dao.dart';
import '../database/trip_dao.dart';
import '../models/app_stats.dart';
import '../models/trip.dart';
import '../models/trip_status.dart';
import '../utils/date_utils.dart';

/// Computes live travel and packing statistics from SQLite data.
class StatsService {
  const StatsService({
    required this.tripDao,
    required this.itemDao,
  });

  final TripDao tripDao;
  final PackingItemDao itemDao;

  /// Computes aggregated [AppStats] relative to [now] (defaults to `DateTime.now()`).
  Future<AppStats> computeStats({DateTime? now}) async {
    final reference = now ?? DateTime.now();
    final trips = await tripDao.getAll(ascending: true);
    final overallProgress = await itemDao.getOverallProgress();
    final packedByCategory = await itemDao.getPackedCountByCategory();

    var completed = 0;
    var upcoming = 0;
    var ongoing = 0;

    final destCounts = <String, _DestinationTally>{};
    final monthCounts = <DateTime, int>{};

    for (final trip in trips) {
      switch (trip.statusAt(reference)) {
        case TripStatus.past:
          completed++;
        case TripStatus.upcoming:
          upcoming++;
        case TripStatus.ongoing:
          ongoing++;
      }

      final destKey = trip.destination.trim().toLowerCase();
      if (destKey.isNotEmpty) {
        final existing = destCounts[destKey];
        if (existing == null) {
          destCounts[destKey] = _DestinationTally(
            displayName: trip.destination.trim(),
            count: 1,
          );
        } else {
          existing.count++;
        }
      }

      final monthStart = DateUtilsX.startOfMonth(trip.startDate);
      monthCounts[monthStart] = (monthCounts[monthStart] ?? 0) + 1;
    }

    String? topDestination;
    var topDestinationCount = 0;
    for (final entry in destCounts.values) {
      if (entry.count > topDestinationCount ||
          (entry.count == topDestinationCount &&
              topDestination != null &&
              entry.displayName.toLowerCase().compareTo(
                    topDestination.toLowerCase(),
                  ) <
                  0)) {
        topDestination = entry.displayName;
        topDestinationCount = entry.count;
      }
    }

    final monthlyList =
        monthCounts.entries
            .map(
              (e) => MonthlyTripCount(
                monthStart: e.key,
                tripCount: e.value,
              ),
            )
            .toList()
          ..sort((a, b) => a.monthStart.compareTo(b.monthStart));

    return AppStats(
      totalTrips: trips.length,
      completedTrips: completed,
      upcomingTrips: upcoming,
      ongoingTrips: ongoing,
      totalItems: overallProgress.totalCount,
      totalItemsPacked: overallProgress.packedCount,
      overallCompletionPercent: overallProgress.percent,
      mostVisitedDestination: topDestination,
      mostVisitedDestinationCount: topDestinationCount,
      itemsPackedByCategory: packedByCategory,
      monthlyTripCounts: monthlyList,
    );
  }

  /// Helper to count trips by status for a given list without touching SQLite.
  static Map<TripStatus, int> countByStatus(
    List<Trip> trips, {
    DateTime? now,
  }) {
    final ref = now ?? DateTime.now();
    final counts = {
      for (final status in TripStatus.values) status: 0,
    };
    for (final trip in trips) {
      final status = trip.statusAt(ref);
      counts[status] = (counts[status] ?? 0) + 1;
    }
    return counts;
  }
}

class _DestinationTally {
  _DestinationTally({required this.displayName, required this.count});

  final String displayName;
  int count;
}
