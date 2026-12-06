import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../models/app_stats.dart';
import '../models/packing_category.dart';
import '../models/packing_progress.dart';
import '../services/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/packing_category_icon.dart';
import '../widgets/packing_progress_ring.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_card.dart';

/// Displays travel and packing analytics computed live from SQLite.
class StatsScreen extends StatelessWidget {
  const StatsScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final stats = controller.stats;
        final scheme = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;
        final overallProgress = PackingProgress(
          packedCount: stats.totalItemsPacked,
          totalCount: stats.totalItems,
        );

        return Scaffold(
          appBar: AppBar(title: const Text('Stats')),
          body: stats.totalTrips == 0
              ? const EmptyStateView(
                  icon: Icons.bar_chart,
                  title: 'No stats yet',
                  subtitle:
                      'Add trips and pack items to see completion rates, top destinations, and monthly trends.',
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: StatCard(
                            icon: Icons.luggage,
                            label: 'Total trips',
                            value: '${stats.totalTrips}',
                            subtitle: '${stats.ongoingTrips} ongoing',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatCard(
                            icon: Icons.check_circle_outline,
                            label: 'Completed',
                            value: '${stats.completedTrips}',
                            subtitle: '${stats.upcomingTrips} upcoming',
                            accentColor: AppTheme.packedSuccess,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: StatCard(
                            icon: Icons.inventory_2_outlined,
                            label: 'Items packed',
                            value: '${stats.totalItemsPacked}',
                            subtitle: 'of ${stats.totalItems} total',
                            accentColor: AppTheme.sunsetAmber,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatCard(
                            icon: Icons.place_outlined,
                            label: 'Most-visited destination',
                            value: stats.mostVisitedDestination ?? '—',
                            subtitle: stats.mostVisitedDestination == null
                                ? null
                                : '${stats.mostVisitedDestinationCount} ${stats.mostVisitedDestinationCount == 1 ? 'trip' : 'trips'}',
                            accentColor: scheme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: scheme.primaryContainer,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      'Packing Efficiency',
                                      style: textTheme.labelSmall?.copyWith(
                                        color: scheme.onPrimaryContainer,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Overall Completion',
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${stats.totalItemsPacked} of ${stats.totalItems} items packed across ${stats.totalTrips} ${stats.totalTrips == 1 ? 'trip' : 'trips'}',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            PackingProgressRing(
                              progress: overallProgress,
                              size: 86,
                              strokeWidth: 8,
                              subtitle: 'packed',
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    const SectionHeader(title: 'Items packed by category'),
                    const SizedBox(height: 10),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          children: [
                            for (final category in PackingCategory.values) ...[
                              _CategoryStatRow(
                                category: category,
                                count:
                                    stats.itemsPackedByCategory[category] ?? 0,
                                maxCount: stats.totalItemsPacked == 0
                                    ? 1
                                    : stats.totalItemsPacked,
                              ),
                              if (category != PackingCategory.values.last)
                                const SizedBox(height: 10),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    const SectionHeader(title: 'Monthly trip counts'),
                    const SizedBox(height: 10),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
                        child: Column(
                          children: [
                            if (stats.monthlyTripCounts.isNotEmpty) ...[
                              _MonthlyTripBarChart(
                                months: stats.monthlyTripCounts,
                              ),
                              const SizedBox(height: 12),
                              const Divider(height: 1),
                              const SizedBox(height: 4),
                            ],
                            for (final month in stats.monthlyTripCounts)
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                dense: true,
                                leading: Icon(
                                  Icons.calendar_month,
                                  color: scheme.primary,
                                ),
                                title: Text(
                                  month.monthLabel,
                                  style: textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                trailing: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: scheme.primaryContainer,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Text(
                                    '${month.tripCount} ${month.tripCount == 1 ? 'trip' : 'trips'}',
                                    style: textTheme.labelSmall?.copyWith(
                                      color: scheme.onPrimaryContainer,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _MonthlyTripBarChart extends StatelessWidget {
  const _MonthlyTripBarChart({required this.months});

  final List<MonthlyTripCount> months;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final maxTrips = months
        .map((m) => m.tripCount)
        .fold<int>(1, (a, b) => a > b ? a : b);

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            _LegendDot(color: scheme.primary, label: 'Regular'),
            const SizedBox(width: 12),
            const _LegendDot(color: AppTheme.sunsetAmber, label: 'Peak'),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 84,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final month in months)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: FractionallySizedBox(
                              heightFactor: (month.tripCount / maxTrips)
                                  .clamp(0.15, 1.0),
                              child: Container(
                                width: 18,
                                decoration: BoxDecoration(
                                  color: month.tripCount == maxTrips
                                      ? AppTheme.sunsetAmber
                                      : scheme.primary,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(6),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          DateFormat('MMM').format(month.monthStart),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelSmall?.copyWith(
                            color: month.tripCount == maxTrips
                                ? AppTheme.unpackedWarning
                                : scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _CategoryStatRow extends StatelessWidget {
  const _CategoryStatRow({
    required this.category,
    required this.count,
    required this.maxCount,
  });

  final PackingCategory category;
  final int count;
  final int maxCount;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fraction = (count / maxCount).clamp(0.0, 1.0);

    return Row(
      children: [
        PackingCategoryDot(category: category, size: 8),
        const SizedBox(width: 8),
        PackingCategoryIcon(category: category, size: 16),
        const SizedBox(width: 10),
        SizedBox(
          width: 104,
          child: Text(
            category.label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 8,
              backgroundColor: scheme.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation<Color>(
                AppTheme.categoryColor(category),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 28,
          child: Text(
            '$count',
            textAlign: TextAlign.end,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
