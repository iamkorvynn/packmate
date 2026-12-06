import 'package:material_ui/material_ui.dart';

import '../models/travel_mode.dart';
import '../models/trip.dart';
import '../models/trip_status.dart';
import '../services/app_controller.dart';
import '../widgets/confirmation_dialog.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/trip_card.dart';
import 'add_edit_trip_screen.dart';
import 'trip_detail_screen.dart';

/// Trips list screen with search, status/travel-mode filters, and date sorting.
class TripsScreen extends StatefulWidget {
  const TripsScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<TripsScreen> createState() => _TripsScreenState();
}

class _TripsScreenState extends State<TripsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  TripStatus? _statusFilter;
  TravelMode? _modeFilter;
  bool _sortAscending = true;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openCreateTrip() async {
    await Navigator.of(context).push(
      MaterialPageRoute<Trip>(
        builder: (_) => AddEditTripScreen(controller: widget.controller),
      ),
    );
  }

  Future<void> _openEditTrip(Trip trip) async {
    await Navigator.of(context).push(
      MaterialPageRoute<Trip>(
        builder: (_) => AddEditTripScreen(
          controller: widget.controller,
          existingTrip: trip,
        ),
      ),
    );
  }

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

  Future<void> _deleteTrip(Trip trip) async {
    if (trip.id == null) return;
    final confirmed = await showConfirmationDialog(
      context: context,
      title: 'Delete trip?',
      message:
          'Delete "${trip.name}" and all of its packing lists and reminders?',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!confirmed) return;
    await widget.controller.deleteTrip(trip.id!);
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _statusFilter = null;
      _modeFilter = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final hasTrips = widget.controller.trips.isNotEmpty;
        final filtered = widget.controller.getFilteredTrips(
          query: _query,
          travelMode: _modeFilter,
          status: _statusFilter,
          ascending: _sortAscending,
        );
        final hasActiveFilter =
            _query.trim().isNotEmpty ||
            _statusFilter != null ||
            _modeFilter != null;

        final scheme = Theme.of(context).colorScheme;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Trips'),
            actions: [
              IconButton(
                key: const Key('sort_trips_button'),
                tooltip: _sortAscending
                    ? 'Sort by latest first'
                    : 'Sort by soonest first',
                icon: Icon(
                  _sortAscending ? Icons.arrow_upward : Icons.arrow_downward,
                ),
                onPressed: () =>
                    setState(() => _sortAscending = !_sortAscending),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            key: const Key('add_trip_fab'),
            heroTag: 'trips_add_trip_fab',
            onPressed: _openCreateTrip,
            icon: const Icon(Icons.add),
            label: const Text('Add Trip'),
          ),
          body: !hasTrips
              ? EmptyStateView(
                  icon: Icons.luggage,
                  title: 'No trips planned yet',
                  subtitle:
                      'Add your first trip to organize dates, travel details, and packing checklists.',
                  actionLabel: 'Add Trip',
                  onAction: _openCreateTrip,
                )
              : Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerLow,
                        border: Border(
                          bottom: BorderSide(color: scheme.outlineVariant),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextField(
                            key: const Key('trip_search_field'),
                            controller: _searchController,
                            decoration: InputDecoration(
                              hintText: 'Search by trip name or destination...',
                              prefixIcon: const Icon(Icons.search),
                              suffixIcon: _query.isNotEmpty
                                  ? IconButton(
                                      tooltip: 'Clear search',
                                      icon: const Icon(Icons.clear),
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() => _query = '');
                                      },
                                    )
                                  : null,
                            ),
                            onChanged: (value) =>
                                setState(() => _query = value),
                          ),
                          const SizedBox(height: 10),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                ChoiceChip(
                                  label: const Text('All statuses'),
                                  selected: _statusFilter == null,
                                  onSelected: (_) =>
                                      setState(() => _statusFilter = null),
                                ),
                                const SizedBox(width: 8),
                                for (final status in TripStatus.values) ...[
                                  ChoiceChip(
                                    label: Text(status.label),
                                    selected: _statusFilter == status,
                                    onSelected: (selected) => setState(
                                      () => _statusFilter = selected
                                          ? status
                                          : null,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                ChoiceChip(
                                  label: const Text('All modes'),
                                  selected: _modeFilter == null,
                                  onSelected: (_) =>
                                      setState(() => _modeFilter = null),
                                ),
                                const SizedBox(width: 8),
                                for (final mode in TravelMode.values) ...[
                                  ChoiceChip(
                                    label: Text(mode.label),
                                    selected: _modeFilter == mode,
                                    onSelected: (selected) => setState(
                                      () =>
                                          _modeFilter = selected ? mode : null,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: filtered.isEmpty
                          ? EmptyStateView(
                              icon: Icons.search_off,
                              title: 'No matching trips',
                              subtitle:
                                  'Try clearing your search or status filters.',
                              actionLabel: hasActiveFilter
                                  ? 'Clear Filters'
                                  : null,
                              onAction: hasActiveFilter ? _clearFilters : null,
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                8,
                                16,
                                96,
                              ),
                              itemCount: filtered.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final summary = filtered[index];
                                return TripCard(
                                  key: ValueKey('trip_card_${summary.trip.id}'),
                                  summary: summary,
                                  now: widget.controller.now,
                                  onTap: () => _openTripDetail(summary.trip),
                                  onEdit: () => _openEditTrip(summary.trip),
                                  onDelete: () => _deleteTrip(summary.trip),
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
