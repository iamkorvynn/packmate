import 'package:material_ui/material_ui.dart';

import '../models/travel_mode.dart';

/// Returns the Material icon matching a [TravelMode].
IconData travelModeIcon(TravelMode mode) {
  switch (mode) {
    case TravelMode.flight:
      return Icons.flight_takeoff;
    case TravelMode.train:
      return Icons.train;
    case TravelMode.road:
      return Icons.directions_car;
    case TravelMode.other:
      return Icons.explore;
  }
}

/// Compact pill displaying a trip's [TravelMode] icon and label.
class TravelModeBadge extends StatelessWidget {
  const TravelModeBadge({
    super.key,
    required this.mode,
    this.compact = false,
  });

  final TravelMode mode;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            travelModeIcon(mode),
            size: compact ? 14 : 16,
            color: scheme.onPrimaryContainer,
          ),
          const SizedBox(width: 4),
          Text(
            mode.label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
