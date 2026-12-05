import 'package:material_ui/material_ui.dart';

import '../models/packing_progress.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// Displays live packing progress as a linear bar with `packed/total (%)` label.
class PackingProgressBar extends StatelessWidget {
  const PackingProgressBar({
    super.key,
    required this.progress,
    this.showLabel = true,
    this.height = 8,
  });

  final PackingProgress progress;
  final bool showLabel;
  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final barColor = progress.isComplete
        ? AppTheme.packedSuccess
        : progress.isEmpty
        ? scheme.outlineVariant
        : scheme.secondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showLabel) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                progress.isEmpty
                    ? 'No items yet'
                    : ProgressFormatter.formatRatio(
                        progress.packedCount,
                        progress.totalCount,
                      ),
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${progress.percent}%',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: progress.isComplete
                      ? AppTheme.packedSuccess
                      : scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
        ],
        ClipRRect(
          borderRadius: BorderRadius.circular(height),
          child: LinearProgressIndicator(
            value: progress.fraction,
            minHeight: height,
            backgroundColor: scheme.surfaceContainerHighest,
            valueColor: AlwaysStoppedAnimation<Color>(barColor),
          ),
        ),
      ],
    );
  }
}
