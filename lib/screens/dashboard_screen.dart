import 'package:material_ui/material_ui.dart';

import '../models/trip.dart';
import '../services/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/packing_progress_bar.dart';
import '../widgets/packing_progress_ring.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_card.dart';
import '../widgets/travel_mode_badge.dart';
import '../widgets/trip_status_badge.dart';
import 'add_edit_trip_screen.dart';
import 'trip_detail_screen.dart';

/// Home dashboard summarizing the next trip, countdown, packing progress ring,
/// next scheduled reminder, and quick actions.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
    this.onNavigateToTab,
  });

  final AppController controller;
  final ValueChanged<int>? onNavigateToTab;

  Future<void> _openCreateTrip(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute<Trip>(
        builder: (_) => AddEditTripScreen(controller: controller),
      ),
    );
  }

  Future<void> _openTripDetail(BuildContext context, int tripId) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TripDetailScreen(
          controller: controller,
          tripId: tripId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final next = controller.nextTrip;
        final stats = controller.stats;
        final now = controller.now;
        final scheme = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;

        return Scaffold(
          appBar: AppBar(
            title: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.luggage_outlined, size: 22),
                SizedBox(width: 8),
                Text('PackMate'),
              ],
            ),
            actions: [
              IconButton(
                key: const Key('dashboard_add_trip_button'),
                tooltip: 'New trip',
                icon: const Icon(Icons.add),
                onPressed: () => _openCreateTrip(context),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            key: const Key('dashboard_fab'),
            heroTag: 'dashboard_add_trip_fab',
            onPressed: () => _openCreateTrip(context),
            icon: const Icon(Icons.add),
            label: const Text('Plan Trip'),
          ),
          body: controller.isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Ready for takeoff',
                                style: textTheme.labelMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                'Next trip',
                                style: textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (onNavigateToTab != null)
                          TextButton(
                            onPressed: () => onNavigateToTab!(1),
                            child: const Text('All trips'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (next == null)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: EmptyStateView(
                            icon: Icons.flight_takeoff,
                            title: 'No upcoming trips yet',
                            subtitle:
                                'Create a trip to track your departure countdown, packing checklist, and reminders.',
                            actionLabel: 'Plan Your First Trip',
                            onAction: () => _openCreateTrip(context),
                          ),
                        ),
                      )
                    else ...[
                      _NextTripHeroCard(
                        summary: next,
                        now: now,
                      ),
                      const SizedBox(height: 10),
                      _NextReminderCard(
                        summary: next,
                        remindersEnabled: controller.settings.remindersEnabled,
                      ),
                      const SizedBox(height: 12),
                      const SectionHeader(title: 'Quick Actions'),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              key: const Key('open_next_trip_button'),
                              onPressed: () {
                                if (next.trip.id != null) {
                                  _openTripDetail(context, next.trip.id!);
                                }
                              },
                              icon: const Icon(Icons.checklist),
                              label: const Text('Open Packing List'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          FilledButton.tonalIcon(
                            key: const Key('quick_new_trip_button'),
                            style: FilledButton.styleFrom(
                              backgroundColor: scheme.secondaryContainer,
                              foregroundColor: scheme.onSecondaryContainer,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () => _openCreateTrip(context),
                            icon: const Icon(Icons.add_circle_outline),
                            label: const Text('New trip'),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 14),
                    SectionHeader(
                      title: 'Overview',
                      trailing: onNavigateToTab == null
                          ? null
                          : TextButton(
                              onPressed: () => onNavigateToTab!(3),
                              child: const Text('View stats'),
                            ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: StatCard(
                            icon: Icons.upcoming,
                            label: 'Upcoming',
                            value: '${stats.upcomingTrips}',
                            subtitle: '${stats.totalTrips} total trips',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatCard(
                            icon: Icons.check_circle_outline,
                            label: 'Readiness',
                            value: '${stats.overallCompletionPercent}%',
                            subtitle:
                                '${stats.totalItemsPacked}/${stats.totalItems} packed',
                            accentColor: AppTheme.sunsetAmber,
                          ),
                        ),
                      ],
                    ),
                    if (stats.upcomingTrips > 0 && onNavigateToTab != null) ...[
                      const SizedBox(height: 14),
                      Card(
                        child: ListTile(
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: scheme.secondaryContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.calendar_month,
                              color: scheme.onSecondaryContainer,
                            ),
                          ),
                          title: const Text('Check upcoming departures'),
                          subtitle: const Text(
                            'Review trips starting in the next 7 and 30 days',
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => onNavigateToTab!(2),
                        ),
                      ),
                    ],
                  ],
                ),
        );
      },
    );
  }
}

class _NextTripHeroCard extends StatelessWidget {
  const _NextTripHeroCard({
    required this.summary,
    required this.now,
  });

  final TripSummary summary;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final trip = summary.trip;
    final progress = summary.progress;
    final status = trip.statusAt(now);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final remaining = (progress.totalCount - progress.packedCount).clamp(
      0,
      progress.totalCount,
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.deepTeal,
                  AppTheme.tealPrimary,
                  AppTheme.sunsetAmber.withValues(alpha: 0.72),
                ],
                stops: const [0.0, 0.72, 1.0],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.amberContainer,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            travelModeIcon(trip.travelMode),
                            size: 14,
                            color: AppTheme.onAmberContainer,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            DateFormatter.formatDaysToGo(
                              trip.startDate,
                              endDate: trip.endDate,
                              now: now,
                            ),
                            style: textTheme.labelMedium?.copyWith(
                              color: AppTheme.onAmberContainer,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    TripStatusBadge(status: status),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        DateFormatter.formatRange(trip.startDate, trip.endDate),
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelMedium?.copyWith(
                          color: AppTheme.tealContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      ' · ${ProgressFormatter.formatDuration(trip.durationDays)}',
                      style: textTheme.labelMedium?.copyWith(
                        color: AppTheme.tealContainer.withValues(alpha: 0.85),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  trip.destination,
                  style: textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        trip.name,
                        style: textTheme.titleSmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    TravelModeBadge(mode: trip.travelMode, compact: true),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: scheme.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Packing Progress',
                            style: textTheme.labelMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      PackingProgressBar(progress: progress),
                      const SizedBox(height: 6),
                      Text(
                        progress.isEmpty
                            ? 'Add items or apply a template'
                            : remaining == 0
                            ? 'All items packed and ready'
                            : '$remaining ${remaining == 1 ? 'item' : 'items'} left to pack',
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                PackingProgressRing(
                  progress: progress,
                  size: 76,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NextReminderCard extends StatelessWidget {
  const _NextReminderCard({
    required this.summary,
    required this.remindersEnabled,
  });

  final TripSummary summary;
  final bool remindersEnabled;

  @override
  Widget build(BuildContext context) {
    final reminder = summary.nextReminder;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: reminder != null
                    ? scheme.secondaryContainer
                    : scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                reminder != null
                    ? Icons.notifications_active_outlined
                    : Icons.notifications_off_outlined,
                size: 20,
                color: reminder != null
                    ? scheme.onSecondaryContainer
                    : scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.secondaryContainer.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Next Reminder',
                      style: textTheme.labelSmall?.copyWith(
                        color: scheme.onSecondaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    reminder != null
                        ? '${reminder.kind.label}: ${DateFormatter.formatDateTime(reminder.scheduledAt)}'
                        : remindersEnabled
                        ? 'No upcoming reminder scheduled'
                        : 'Reminders turned off in Settings',
                    style: textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
