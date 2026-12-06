import 'package:material_ui/material_ui.dart';

import '../models/packing_category.dart';
import '../models/packing_item.dart';
import '../models/packing_list.dart';
import '../models/packing_progress.dart';
import '../models/trip.dart';
import '../models/trip_status.dart';
import '../services/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/category_filter_bar.dart';
import '../widgets/confirmation_dialog.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/packing_category_icon.dart';
import '../widgets/packing_item_tile.dart';
import '../widgets/packing_progress_bar.dart';
import '../widgets/packing_progress_ring.dart';
import '../widgets/template_picker_sheet.dart';
import '../widgets/travel_mode_badge.dart';
import '../widgets/trip_status_badge.dart';
import 'add_edit_packing_item_screen.dart';
import 'add_edit_trip_screen.dart';

/// Displays full trip details, packing lists, progress, filters, and templates.
class TripDetailScreen extends StatefulWidget {
  const TripDetailScreen({
    super.key,
    required this.controller,
    required this.tripId,
  });

  final AppController controller;
  final int tripId;

  @override
  State<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends State<TripDetailScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<PackingList> _lists = const [];
  int? _activeListId;
  List<PackingItem> _items = const [];
  PackingProgress _activeListProgress = PackingProgress.empty;
  PackingCategory? _selectedCategory;
  PackedFilter _packedFilter = PackedFilter.all;
  String _searchQuery = '';
  bool _loadingDetails = true;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerChanged);
    _loadDetails();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    if (mounted) {
      _loadDetails();
    }
  }

  Future<void> _loadDetails() async {
    final lists = await widget.controller.packingService.getListsForTrip(
      widget.tripId,
    );
    int? activeId = _activeListId;
    if (activeId == null || !lists.any((l) => l.id == activeId)) {
      activeId = lists.isNotEmpty ? lists.first.id : null;
    }

    final List<PackingItem> items;
    if (_searchQuery.trim().isNotEmpty) {
      final allMatching = await widget.controller.packingService
          .getItemsForTrip(widget.tripId, query: _searchQuery);
      items = allMatching.where((item) {
        if (_selectedCategory != null && item.category != _selectedCategory) {
          return false;
        }
        final packedBool = _packedFilter.asBool;
        if (packedBool != null && item.isPacked != packedBool) return false;
        return true;
      }).toList();
    } else if (activeId != null) {
      items = await widget.controller.packingService.getItemsForList(
        activeId,
        category: _selectedCategory,
        isPacked: _packedFilter.asBool,
      );
    } else {
      items = const [];
    }

    final listProgress = activeId != null
        ? await widget.controller.packingService.getListProgress(activeId)
        : PackingProgress.empty;

    if (!mounted) return;
    setState(() {
      _lists = lists;
      _activeListId = activeId;
      _items = items;
      _activeListProgress = listProgress;
      _loadingDetails = false;
    });
  }

  PackingList? get _activeList {
    for (final list in _lists) {
      if (list.id == _activeListId) return list;
    }
    return null;
  }

  bool get _hasActiveFilter =>
      _searchQuery.trim().isNotEmpty ||
      _selectedCategory != null ||
      _packedFilter != PackedFilter.all;

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _selectedCategory = null;
      _packedFilter = PackedFilter.all;
    });
    _loadDetails();
  }

  Future<void> _editTrip(Trip trip) async {
    await Navigator.of(context).push(
      MaterialPageRoute<Trip>(
        builder: (_) => AddEditTripScreen(
          controller: widget.controller,
          existingTrip: trip,
        ),
      ),
    );
    if (mounted &&
        widget.controller.getTripSummaryById(widget.tripId) == null) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _deleteTrip(Trip trip) async {
    final confirmed = await showConfirmationDialog(
      context: context,
      title: 'Delete trip?',
      message:
          'Delete "${trip.name}" and all of its packing lists and reminders?',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!confirmed) return;

    await widget.controller.deleteTrip(widget.tripId);
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _createNewList() async {
    final createdName = await showDialog<String>(
      context: context,
      builder: (_) => const _ListNameDialog(
        title: 'New packing list',
        fieldKey: Key('new_list_name_field'),
        confirmLabel: 'Create',
        hintText: 'e.g. Carry-on, Checked bag',
      ),
    );
    if (createdName == null || createdName.isEmpty) return;

    final list = await widget.controller.createPackingList(
      widget.tripId,
      createdName,
    );
    setState(() => _activeListId = list.id);
    await _loadDetails();
  }

  Future<void> _renameActiveList(PackingList list) async {
    final newName = await showDialog<String>(
      context: context,
      builder: (_) => _ListNameDialog(
        title: 'Rename packing list',
        fieldKey: const Key('rename_list_name_field'),
        confirmLabel: 'Save',
        initialValue: list.name,
      ),
    );
    if (newName == null || newName.isEmpty) return;
    await widget.controller.renamePackingList(list, newName);
  }

  Future<void> _deleteActiveList(PackingList list) async {
    if (list.id == null) return;
    final confirmed = await showConfirmationDialog(
      context: context,
      title: 'Delete packing list?',
      message: 'Remove "${list.name}" and all items inside it?',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!confirmed) return;
    await widget.controller.deletePackingList(list.id!);
  }

  Future<void> _resetActiveList(PackingList list) async {
    if (list.id == null) return;
    final confirmed = await showConfirmationDialog(
      context: context,
      title: 'Reset list?',
      message: 'Mark all items in "${list.name}" as unpacked?',
      confirmLabel: 'Reset',
    );
    if (!confirmed) return;
    await widget.controller.resetList(list.id!);
  }

  Future<void> _openTemplatePicker() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => TemplatePickerSheet(
        onSelectTemplate: (template) async {
          final targetName = _activeList?.name;
          await widget.controller.applyTemplate(
            tripId: widget.tripId,
            template: template,
            listId: _activeListId,
          );
          if (mounted) {
            final suffix = targetName == null ? '' : ' to "$targetName"';
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Added ${template.items.length} items from "${template.name}"$suffix.',
                ),
              ),
            );
          }
        },
      ),
    );
  }

  Future<void> _openAddItem() async {
    var lists = _lists;
    var targetListId = _activeListId;
    if (lists.isEmpty || targetListId == null) {
      final created = await widget.controller.createPackingList(
        widget.tripId,
        'Main List',
      );
      lists = [created];
      targetListId = created.id!;
    }
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<PackingItem>(
        builder: (_) => AddEditPackingItemScreen(
          controller: widget.controller,
          tripId: widget.tripId,
          lists: lists,
          initialListId: targetListId!,
        ),
      ),
    );
  }

  Future<void> _openEditItem(PackingItem item) async {
    await Navigator.of(context).push(
      MaterialPageRoute<PackingItem>(
        builder: (_) => AddEditPackingItemScreen(
          controller: widget.controller,
          tripId: widget.tripId,
          lists: _lists,
          initialListId: item.listId,
          existingItem: item,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final summary = widget.controller.getTripSummaryById(widget.tripId);
    if (summary == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Trip Details')),
        body: const EmptyStateView(
          icon: Icons.luggage,
          title: 'Trip not found',
          subtitle: 'This trip may have been deleted.',
        ),
      );
    }

    final trip = summary.trip;
    final now = widget.controller.now;
    final status = trip.statusAt(now);
    final reminders = widget.controller.reminderService.computeRemindersForTrip(
      trip,
      widget.controller.settings,
      now: now,
    );
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final activeList = _activeList;
    final grouped = widget.controller.packingService.groupByCategory(_items);

    return Scaffold(
      appBar: AppBar(
        title: Text(trip.name),
        actions: [
          IconButton(
            tooltip: 'Edit trip',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _editTrip(trip),
          ),
          IconButton(
            tooltip: 'Delete trip',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _deleteTrip(trip),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add_item_fab'),
        heroTag: 'trip_detail_add_item_fab',
        onPressed: _openAddItem,
        icon: const Icon(Icons.add),
        label: const Text('Add Item'),
      ),
      body: _loadingDetails
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: scheme.primaryContainer.withValues(
                                  alpha: 0.7,
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.place,
                                size: 16,
                                color: scheme.onPrimaryContainer,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                trip.destination,
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            TripStatusBadge(status: status),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            TravelModeBadge(mode: trip.travelMode, compact: true),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: scheme.secondaryContainer,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                DateFormatter.formatDaysToGo(
                                  trip.startDate,
                                  endDate: trip.endDate,
                                  now: now,
                                ),
                                style: textTheme.labelSmall?.copyWith(
                                  color: scheme.onSecondaryContainer,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: scheme.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: scheme.outlineVariant,
                                ),
                              ),
                              child: Text(
                                '${DateFormatter.formatRange(trip.startDate, trip.endDate)} (${ProgressFormatter.formatDuration(trip.durationDays)})',
                                style: textTheme.labelSmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (trip.notes.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            trip.notes,
                            style: textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              PackingProgressRing(
                                progress: summary.progress,
                                size: 60,
                                strokeWidth: 6,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Trip packing progress',
                                      style: textTheme.labelMedium?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    PackingProgressBar(
                                      progress: summary.progress,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (summary.nextReminder != null) ...[
                          const SizedBox(height: 8),
                          Container(
                            key: const Key('trip_reminders_banner'),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: scheme.secondaryContainer.withValues(
                                alpha: 0.55,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: AppTheme.sunsetAmber.withValues(
                                      alpha: 0.2,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    Icons.notifications_active_outlined,
                                    size: 16,
                                    color: scheme.onSecondaryContainer,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Next reminder: ${DateFormatter.formatDateTime(summary.nextReminder!.scheduledAt)}',
                                        style: textTheme.bodySmall?.copyWith(
                                          color: scheme.onSecondaryContainer,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      for (var i = 1; i < reminders.length; i++)
                                        Padding(
                                          padding: const EdgeInsets.only(top: 2),
                                          child: Text(
                                            '${reminders[i].kind.label}: ${DateFormatter.formatDateTime(reminders[i].scheduledAt)}',
                                            style: textTheme.bodySmall?.copyWith(
                                              color: scheme.onSecondaryContainer
                                                  .withValues(alpha: 0.85),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ] else if (status == TripStatus.upcoming &&
                            !widget.controller.settings.remindersEnabled) ...[
                          const SizedBox(height: 12),
                          Container(
                            key: const Key('trip_reminders_disabled_banner'),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerHighest.withValues(
                                alpha: 0.55,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.notifications_off_outlined,
                                  size: 16,
                                  color: scheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Trip reminders are turned off in Settings',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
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
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const Key('apply_template_button'),
                        onPressed: _openTemplatePicker,
                        icon: const Icon(Icons.auto_awesome),
                        label: const Text('Apply Template'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton.icon(
                      key: const Key('new_list_button'),
                      onPressed: _createNewList,
                      icon: const Icon(Icons.playlist_add),
                      label: const Text('New List'),
                    ),
                  ],
                ),
                if (_lists.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final list in _lists) ...[
                          ChoiceChip(
                            label: Text(list.name),
                            selected: list.id == _activeListId,
                            onSelected: (_) {
                              setState(() => _activeListId = list.id);
                              _loadDetails();
                            },
                          ),
                          const SizedBox(width: 8),
                        ],
                      ],
                    ),
                  ),
                ],
                if (activeList != null && _searchQuery.trim().isEmpty) ...[
                  const SizedBox(height: 8),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  activeList.name,
                                  style: textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              if (_activeListProgress.packedCount > 0)
                                TextButton.icon(
                                  key: const Key('reset_list_button'),
                                  onPressed: () => _resetActiveList(activeList),
                                  icon: const Icon(Icons.restart_alt, size: 18),
                                  label: const Text('Reset list'),
                                ),
                              PopupMenuButton<String>(
                                tooltip: 'List options',
                                onSelected: (action) {
                                  if (action == 'rename') {
                                    _renameActiveList(activeList);
                                  } else if (action == 'delete') {
                                    _deleteActiveList(activeList);
                                  }
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: 'rename',
                                    child: Text('Rename list'),
                                  ),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Text('Delete list'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          PackingProgressBar(progress: _activeListProgress),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                TextField(
                  key: const Key('item_search_field'),
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search items across this trip...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                              _loadDetails();
                            },
                          )
                        : null,
                  ),
                  onChanged: (value) {
                    setState(() => _searchQuery = value);
                    _loadDetails();
                  },
                ),
                const SizedBox(height: 12),
                CategoryFilterBar(
                  selectedCategory: _selectedCategory,
                  onCategoryChanged: (category) {
                    setState(() => _selectedCategory = category);
                    _loadDetails();
                  },
                  packedFilter: _packedFilter,
                  onPackedFilterChanged: (filter) {
                    setState(() => _packedFilter = filter);
                    _loadDetails();
                  },
                ),
                const SizedBox(height: 16),
                if (grouped.isEmpty)
                  EmptyStateView(
                    icon: Icons.checklist,
                    title: _hasActiveFilter
                        ? 'No matching items'
                        : 'Your packing list is empty',
                    subtitle: _hasActiveFilter
                        ? 'Try adjusting your search or filters.'
                        : 'Add items manually or apply a starter template above.',
                    actionLabel: _hasActiveFilter ? 'Clear Filters' : 'Add Item',
                    onAction: _hasActiveFilter ? _clearFilters : _openAddItem,
                  )
                else
                  for (final entry in grouped.entries) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 8),
                      child: Row(
                        children: [
                          PackingCategoryDot(category: entry.key, size: 10),
                          const SizedBox(width: 8),
                          PackingCategoryIcon(category: entry.key),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '${entry.key.label} (${entry.value.where((i) => i.isPacked).length}/${entry.value.length})',
                              style: textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (activeList != null &&
                              _searchQuery.trim().isEmpty &&
                              entry.value.any((i) => !i.isPacked))
                            TextButton(
                              onPressed: () =>
                                  widget.controller.packAllInCategory(
                                    activeList.id!,
                                    entry.key,
                                  ),
                              child: const Text('Pack all'),
                            ),
                        ],
                      ),
                    ),
                    for (final item in entry.value)
                      PackingItemTile(
                        key: ValueKey('packing_item_${item.id}'),
                        item: item,
                        onToggle: () =>
                            widget.controller.toggleItemPacked(item),
                        onEdit: () => _openEditItem(item),
                        onDelete: () =>
                            widget.controller.deletePackingItem(item.id!),
                      ),
                  ],
              ],
            ),
    );
  }
}

class _ListNameDialog extends StatefulWidget {
  const _ListNameDialog({
    required this.title,
    required this.fieldKey,
    required this.confirmLabel,
    this.initialValue = '',
    this.hintText,
  });

  final String title;
  final Key fieldKey;
  final String confirmLabel;
  final String initialValue;
  final String? hintText;

  @override
  State<_ListNameDialog> createState() => _ListNameDialogState();
}

class _ListNameDialogState extends State<_ListNameDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: TextFormField(
          key: widget.fieldKey,
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            labelText: 'List name',
            hintText: widget.hintText,
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'List name is required.';
            }
            return null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}
