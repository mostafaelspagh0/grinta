import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/grit_colors.dart';

class GritEmptyState extends StatelessWidget {
  final VoidCallback? onAddHabit;

  const GritEmptyState({super.key, this.onAddHabit});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: context.colors.outlineVariant),
          ),
          child: Icon(
            Icons.add_task,
            size: 36,
            color: context.colors.outline,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'No habits yet',
          style: GoogleFonts.manrope(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: context.colors.onSurface,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Create your first habit to start a streak.',
          style: GoogleFonts.inter(
            fontSize: 13,
            color: context.colors.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        GestureDetector(
          onTap: onAddHabit,
          child: Container(
            decoration: BoxDecoration(
              color: GritColors.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add, size: 18, color: GritColors.onPrimary),
                SizedBox(width: 8),
                Text(
                  'Add habit',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: GritColors.onPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
