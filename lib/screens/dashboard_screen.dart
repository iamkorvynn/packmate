import 'package:material_ui/material_ui.dart';

import '../models/trip.dart';
import '../services/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/packing_progress_bar.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_card.dart';
import '../widgets/travel_mode_badge.dart';
import '../widgets/trip_status_badge.dart';
import 'add_edit_trip_screen.dart';
import 'trip_detail_screen.dart';

/// Home dashboard summarizing the next trip, countdown, packing progress,
/// and next scheduled reminder.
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

        return Scaffold(
          appBar: AppBar(
            title: const Text('PackMate'),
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
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  children: [
                    SectionHeader(
                      title: 'Next trip',
                      trailing: onNavigateToTab == null
                          ? null
                          : TextButton(
                              onPressed: () => onNavigateToTab!(1),
                              child: const Text('All trips'),
                            ),
                    ),
                    const SizedBox(height: 10),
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
                    else
                      _NextTripHeroCard(
                        summary: next,
                        now: now,
                        remindersEnabled: controller.settings.remindersEnabled,
                        onOpenChecklist: () {
                          if (next.trip.id != null) {
                            _openTripDetail(context, next.trip.id!);
                          }
                        },
                      ),
                    const SizedBox(height: 22),
                    SectionHeader(
                      title: 'Overview',
                      trailing: onNavigateToTab == null
                          ? null
                          : TextButton(
                              onPressed: () => onNavigateToTab!(3),
                              child: const Text('View stats'),
                            ),
                    ),
                    const SizedBox(height: 10),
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
                      const SizedBox(height: 16),
                      Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: scheme.secondaryContainer,
                            foregroundColor: scheme.onSecondaryContainer,
                            child: const Icon(Icons.calendar_month),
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
    required this.remindersEnabled,
    required this.onOpenChecklist,
  });

  final TripSummary summary;
  final DateTime now;
  final bool remindersEnabled;
  final VoidCallback onOpenChecklist;

  @override
  Widget build(BuildContext context) {
    final trip = summary.trip;
    final progress = summary.progress;
    final reminder = summary.nextReminder;
    final status = trip.statusAt(now);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  scheme.primary,
                  scheme.primary.withValues(alpha: 0.85),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        trip.destination,
                        style: textTheme.headlineSmall?.copyWith(
                          color: scheme.onPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.sunsetAmber,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        DateFormatter.formatDaysToGo(
                          trip.startDate,
                          endDate: trip.endDate,
                          now: now,
                        ),
                        style: textTheme.labelMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  trip.name,
                  style: textTheme.titleSmall?.copyWith(
                    color: scheme.onPrimary.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  DateFormatter.formatRange(trip.startDate, trip.endDate),
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onPrimary.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    TravelModeBadge(mode: trip.travelMode, compact: true),
                    TripStatusBadge(status: status),
                  ],
                ),
                const SizedBox(height: 14),
                PackingProgressBar(progress: progress),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest.withValues(
                      alpha: 0.55,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        reminder != null
                            ? Icons.notifications_active_outlined
                            : Icons.notifications_off_outlined,
                        size: 18,
                        color: reminder != null
                            ? AppTheme.sunsetAmber
                            : scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          reminder != null
                              ? '${reminder.kind.label}: ${DateFormatter.formatDateTime(reminder.scheduledAt)}'
                              : remindersEnabled
                              ? 'No upcoming reminder scheduled'
                              : 'Reminders turned off in Settings',
                          style: textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    key: const Key('open_next_trip_button'),
                    onPressed: onOpenChecklist,
                    icon: const Icon(Icons.checklist),
                    label: const Text('Open Packing List'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
