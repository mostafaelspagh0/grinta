import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/grit_colors.dart';

class GritProgressRing extends StatelessWidget {
  final double pct;
  final double size;
  final double strokeWidth;
  final Color? color;
  final Color? trackColor;
  final bool darkMode;

  const GritProgressRing({
    super.key,
    required this.pct,
    this.size = 72,
    this.strokeWidth = 7,
    this.color,
    this.trackColor,
    this.darkMode = false,
  });

  @override
  Widget build(BuildContext context) {
    final ringColor = color ??
        (darkMode ? GritColors.onPrimary : HabitTagColor.emerald.bg);
    final track = trackColor ??
        (darkMode
            ? GritColors.onPrimary.withValues(alpha: 0.2)
            : context.colors.surfaceVariant);
    final textColor =
        darkMode ? GritColors.onPrimary : context.colors.onSurface;

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(
          pct: pct.clamp(0, 100),
          ringColor: ringColor,
          trackColor: track,
          strokeWidth: strokeWidth,
        ),
        child: Center(
          child: Text(
            '${pct.round()}%',
            style: GoogleFonts.manrope(
              fontSize: size * 0.18,
              fontWeight: FontWeight.w700,
              color: textColor,
              height: 1,
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double pct;
  final Color ringColor;
  final Color trackColor;
  final double strokeWidth;

  const _RingPainter({
    required this.pct,
    required this.ringColor,
    required this.trackColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final ringPaint = Paint()
      ..color = ringColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    // Draw track (full circle)
    canvas.drawArc(rect, 0, 2 * math.pi, false, trackPaint);

    // Draw progress arc starting from top (-pi/2)
    final sweepAngle = 2 * math.pi * (pct / 100);
    canvas.drawArc(rect, -math.pi / 2, sweepAngle, false, ringPaint);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.pct != pct ||
      old.ringColor != ringColor ||
      old.trackColor != trackColor ||
      old.strokeWidth != strokeWidth;
}
