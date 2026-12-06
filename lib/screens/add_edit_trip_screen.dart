import 'package:material_ui/material_ui.dart';

import '../models/travel_mode.dart';
import '../models/trip.dart';
import '../services/app_controller.dart';
import '../utils/date_utils.dart';
import '../utils/formatters.dart';
import '../widgets/confirmation_dialog.dart';
import '../widgets/travel_mode_badge.dart';

/// Form screen for creating a new [Trip] or editing an existing one.
///
/// Uses [SingleChildScrollView] + [Column] rather than [ListView] so off-screen
/// form fields always participate in form validation on save.
class AddEditTripScreen extends StatefulWidget {
  const AddEditTripScreen({
    super.key,
    required this.controller,
    this.existingTrip,
  });

  final AppController controller;
  final Trip? existingTrip;

  bool get isEditing => existingTrip != null;

  @override
  State<AddEditTripScreen> createState() => _AddEditTripScreenState();
}

class _AddEditTripScreenState extends State<AddEditTripScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _destinationController;
  late final TextEditingController _notesController;

  late DateTime _startDate;
  DateTime? _endDate;
  late TravelMode _travelMode;
  String? _dateError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final trip = widget.existingTrip;
    _nameController = TextEditingController(text: trip?.name ?? '');
    _destinationController = TextEditingController(
      text: trip?.destination ?? '',
    );
    _notesController = TextEditingController(text: trip?.notes ?? '');
    _startDate = trip?.startDate ?? DateUtilsX.localDay(widget.controller.now);
    _endDate = trip?.endDate;
    _travelMode = trip?.travelMode ?? TravelMode.flight;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _destinationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      _startDate = DateUtilsX.localDay(picked);
      if (_endDate != null && _endDate!.isBefore(_startDate)) {
        _dateError = 'End date cannot be before start date.';
      } else {
        _dateError = null;
      }
    });
  }

  Future<void> _pickEndDate() async {
    final initial = (_endDate != null && !_endDate!.isBefore(_startDate))
        ? _endDate!
        : _startDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: _startDate,
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      _endDate = DateUtilsX.localDay(picked);
      _dateError = null;
    });
  }

  Future<void> _save() async {
    final isFormValid = _formKey.currentState?.validate() ?? false;
    if (_endDate != null && _endDate!.isBefore(_startDate)) {
      setState(() => _dateError = 'End date cannot be before start date.');
      return;
    }
    if (!isFormValid) return;

    setState(() => _saving = true);
    try {
      final candidate = (widget.existingTrip ??
              Trip(
                name: _nameController.text,
                destination: _destinationController.text,
                startDate: _startDate,
              ))
          .copyWith(
            name: _nameController.text,
            destination: _destinationController.text,
            startDate: _startDate,
            endDate: _endDate,
            clearEndDate: _endDate == null,
            travelMode: _travelMode,
            notes: _notesController.text,
          );

      final saved = widget.isEditing
          ? await widget.controller.updateTrip(candidate)
          : await widget.controller.createTrip(candidate);

      if (mounted) {
        Navigator.of(context).pop(saved);
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _deleteTrip() async {
    final trip = widget.existingTrip;
    if (trip?.id == null) return;
    final confirmed = await showConfirmationDialog(
      context: context,
      title: 'Delete trip?',
      message:
          'Delete "${trip!.name}" along with its packing lists and scheduled reminders?',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!confirmed) return;

    await widget.controller.deleteTrip(trip.id!);
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Trip' : 'New Trip'),
        actions: [
          if (widget.isEditing)
            IconButton(
              tooltip: 'Delete trip',
              icon: const Icon(Icons.delete_outline),
              onPressed: _saving ? null : _deleteTrip,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                key: const Key('trip_name_field'),
                controller: _nameController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Trip name',
                  hintText: 'e.g. Kyoto Autumn Escape',
                  prefixIcon: Icon(Icons.card_travel),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Trip name is required.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('trip_destination_field'),
                controller: _destinationController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Destination',
                  hintText: 'e.g. Kyoto, Japan',
                  prefixIcon: Icon(Icons.place_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Destination is required.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Travel mode',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final mode in TravelMode.values)
                            ChoiceChip(
                              avatar: Icon(travelModeIcon(mode), size: 18),
                              label: Text(mode.label),
                              selected: _travelMode == mode,
                              onSelected: (_) =>
                                  setState(() => _travelMode = mode),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Trip dates',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        key: const Key('start_date_button'),
                        onPressed: _pickStartDate,
                        icon: const Icon(Icons.event),
                        label: Text(
                          'Start: ${DateFormatter.formatDate(_startDate)}',
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              key: const Key('end_date_button'),
                              onPressed: _pickEndDate,
                              icon: const Icon(Icons.event_available),
                              label: Text(
                                _endDate == null
                                    ? 'End: Single-day trip (optional)'
                                    : 'End: ${DateFormatter.formatDate(_endDate!)}',
                              ),
                            ),
                          ),
                          if (_endDate != null) ...[
                            const SizedBox(width: 8),
                            IconButton(
                              key: const Key('clear_end_date_button'),
                              tooltip: 'Clear end date',
                              onPressed: () => setState(() {
                                _endDate = null;
                                _dateError = null;
                              }),
                              icon: const Icon(Icons.close),
                            ),
                          ],
                        ],
                      ),
                      if (_dateError != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _dateError!,
                          style: TextStyle(color: scheme.error, fontSize: 12),
                        ),
                      ] else ...[
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Chip(
                            key: const Key('trip_duration_chip'),
                            avatar: const Icon(Icons.timelapse, size: 16),
                            visualDensity: VisualDensity.compact,
                            label: Text(
                              _endDate == null
                                  ? 'Duration: 1 day (single-day trip)'
                                  : 'Duration: ${ProgressFormatter.formatDuration(DateUtilsX.daysBetween(_startDate, _endDate!) + 1)}',
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('trip_notes_field'),
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  hintText: 'Booking references, flight numbers, reminders...',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 22),
              FilledButton.icon(
                key: const Key('save_trip_button'),
                onPressed: _saving ? null : _save,
                icon: const Icon(Icons.check),
                label: Text(widget.isEditing ? 'Save Changes' : 'Create Trip'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
