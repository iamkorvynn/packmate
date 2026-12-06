import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/packing_progress.dart';
import '../theme/app_theme.dart';

/// Circular packing progress ring displaying completion percentage and arc.
class PackingProgressRing extends StatelessWidget {
  const PackingProgressRing({
    super.key,
    required this.progress,
    this.size = 84,
    this.strokeWidth = 7.5,
    this.subtitle,
    this.color,
  });

  final PackingProgress progress;
  final double size;
  final double strokeWidth;
  final String? subtitle;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final activeColor =
        color ??
        (progress.isComplete
            ? AppTheme.packedSuccess
            : progress.isEmpty
            ? scheme.outlineVariant
            : scheme.primary);
    final trackColor = scheme.surfaceContainerHighest;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: _RingPainter(
              fraction: progress.fraction,
              strokeWidth: strokeWidth,
              activeColor: activeColor,
              trackColor: trackColor,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${progress.percent}%',
                style:
                    (size >= 90
                            ? textTheme.titleLarge
                            : textTheme.titleMedium)
                        ?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: progress.isComplete
                              ? AppTheme.packedSuccess
                              : scheme.primary,
                        ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.fraction,
    required this.strokeWidth,
    required this.activeColor,
    required this.trackColor,
  });

  final double fraction;
  final double strokeWidth;
  final Color activeColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    if (fraction > 0) {
      final arcPaint = Paint()
        ..color = activeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        rect,
        -math.pi / 2,
        2 * math.pi * fraction.clamp(0.0, 1.0),
        false,
        arcPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.fraction != fraction ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.trackColor != trackColor;
  }
}
