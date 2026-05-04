import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/grit_colors.dart';

class GritStatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String value;
  final String unit;
  final String label;

  /// When provided, the card paints a vibrant gradient background and uses
  /// white-on-color text. When null, falls back to neutral surface styling.
  final Gradient? gradient;
  final Color? glowColor;

  const GritStatCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.value,
    this.unit = '',
    required this.label,
    this.gradient,
    this.glowColor,
  });

  @override
  Widget build(BuildContext context) {
    final isVibrant = gradient != null;
    final fg = isVibrant ? Colors.white : context.colors.onSurface;
    final fgMuted = isVibrant
        ? Colors.white.withValues(alpha: 0.85)
        : context.colors.onSurfaceVariant;

    return Container(
      decoration: BoxDecoration(
        gradient: gradient,
        color: isVibrant ? null : context.colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: isVibrant
            ? null
            : Border.all(color: context.colors.outlineVariant),
        boxShadow: isVibrant && glowColor != null
            ? [
                BoxShadow(
                  color: glowColor!.withValues(alpha: 0.3),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: isVibrant ? Colors.white.withValues(alpha: 0.2) : iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: isVibrant ? Colors.white : iconColor),
          ),
          const SizedBox(height: 12),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: GoogleFonts.manrope(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: fg,
                    height: 1,
                  ),
                ),
                if (unit.isNotEmpty)
                  TextSpan(
                    text: ' $unit',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: fgMuted,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label.toUpperCase(),
            style: GoogleFonts.manrope(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: fgMuted,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}
