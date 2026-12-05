import 'package:material_ui/material_ui.dart';

import '../models/trip.dart';
import '../services/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/trip_card.dart';
import 'trip_detail_screen.dart';

/// Displays trips starting in the next 7 or 30 days, sorted soonest first,
/// highlighting trips that are not yet fully packed.
class UpcomingScreen extends StatefulWidget {
  const UpcomingScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<UpcomingScreen> createState() => _UpcomingScreenState();
}

class _UpcomingScreenState extends State<UpcomingScreen> {
  int _windowDays = 7;

  Future<void> _openTripDetail(Trip trip) async {
    if (trip.id == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TripDetailScreen(
          controller: widget.controller,
          tripId: trip.id!,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final upcoming = widget.controller.getUpcomingSummaries(_windowDays);
        final needPackingCount = upcoming
            .where((s) => s.progress.needsPacking)
            .length;
        final scheme = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;

        return Scaffold(
          appBar: AppBar(title: const Text('Upcoming')),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SegmentedButton<int>(
                      segments: const [
                        ButtonSegment(
                          value: 7,
                          label: Text('Next 7 days'),
                          icon: Icon(Icons.today),
                        ),
                        ButtonSegment(
                          value: 30,
                          label: Text('Next 30 days'),
                          icon: Icon(Icons.date_range),
                        ),
                      ],
                      selected: {_windowDays},
                      onSelectionChanged: (selection) {
                        setState(() => _windowDays = selection.first);
                      },
                    ),
                    if (upcoming.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: needPackingCount > 0
                              ? AppTheme.unpackedWarning.withValues(alpha: 0.12)
                              : AppTheme.packedSuccess.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              needPackingCount > 0
                                  ? Icons.warning_amber_rounded
                                  : Icons.check_circle_outline,
                              size: 18,
                              color: needPackingCount > 0
                                  ? AppTheme.unpackedWarning
                                  : AppTheme.packedSuccess,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                needPackingCount > 0
                                    ? '$needPackingCount of ${upcoming.length} upcoming ${upcoming.length == 1 ? 'trip needs' : 'trips need'} packing'
                                    : 'All ${upcoming.length} upcoming ${upcoming.length == 1 ? 'trip is' : 'trips are'} packed and ready!',
                                style: textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurface,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: upcoming.isEmpty
                    ? EmptyStateView(
                        icon: Icons.event_available,
                        title: 'Nothing in the next $_windowDays days',
                        subtitle:
                            'No trips are scheduled to depart in this window.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        itemCount: upcoming.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final summary = upcoming[index];
                          return TripCard(
                            key: ValueKey('upcoming_card_${summary.trip.id}'),
                            summary: summary,
                            now: widget.controller.now,
                            highlightNeedsPacking: true,
                            onTap: () => _openTripDetail(summary.trip),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
