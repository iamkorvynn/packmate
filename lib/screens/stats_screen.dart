import 'package:material_ui/material_ui.dart';

import '../models/packing_category.dart';
import '../services/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/packing_category_icon.dart';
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
                            icon: Icons.pie_chart_outline,
                            label: 'Completion',
                            value: '${stats.overallCompletionPercent}%',
                            subtitle: 'Overall rate',
                            accentColor: scheme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    StatCard(
                      icon: Icons.place_outlined,
                      label: 'Most-visited destination',
                      value: stats.mostVisitedDestination ?? '—',
                      subtitle: stats.mostVisitedDestination == null
                          ? null
                          : '${stats.mostVisitedDestinationCount} ${stats.mostVisitedDestinationCount == 1 ? 'trip' : 'trips'}',
                      accentColor: AppTheme.sunsetAmber,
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
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        child: Column(
                          children: [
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
        PackingCategoryIcon(category: category, size: 16),
        const SizedBox(width: 10),
        SizedBox(
          width: 112,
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
