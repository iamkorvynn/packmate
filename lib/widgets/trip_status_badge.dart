import 'package:material_ui/material_ui.dart';

import '../models/trip_status.dart';
import '../theme/app_theme.dart';

/// Displays a semantic colored pill for [TripStatus] (Upcoming, Ongoing, Past).
class TripStatusBadge extends StatelessWidget {
  const TripStatusBadge({
    super.key,
    required this.status,
  });

  final TripStatus status;

  Color _badgeColor() {
    switch (status) {
      case TripStatus.upcoming:
        return AppTheme.statusUpcoming;
      case TripStatus.ongoing:
        return AppTheme.statusOngoing;
      case TripStatus.past:
        return AppTheme.statusPast;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _badgeColor();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        status.label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
