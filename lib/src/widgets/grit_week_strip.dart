import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/grit_colors.dart';
import '../theme/grit_gradients.dart';

class GritWeekStrip extends StatelessWidget {
  /// Index 0 = Monday … 6 = Sunday
  final int todayIndex;

  /// Day indices (Mon=0..Sun=6) marked as completed.
  final Set<int> completedIndices;

  const GritWeekStrip({
    super.key,
    this.todayIndex = 0,
    this.completedIndices = const {},
  });

  static const _dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));

    return Container(
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.colors.outlineVariant),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Row(
        children: List.generate(7, (i) {
          final day = monday.add(Duration(days: i));
          final isToday = i == todayIndex;
          final isCompleted = completedIndices.contains(i);
          final isPast = i < todayIndex;

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _dayLabels[i],
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    height: 38,
                    decoration: BoxDecoration(
                      gradient: isToday
                          ? GritGradients.cosmic
                          : (isCompleted ? GritGradients.meadow : null),
                      color: (!isToday && !isCompleted)
                          ? context.colors.surfaceContainer
                          : null,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: isToday
                          ? [
                              BoxShadow(
                                color: const Color(0xFF7C3AED)
                                    .withValues(alpha: 0.35),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : null,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${day.day}',
                      style: GoogleFonts.manrope(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: (isToday || isCompleted)
                            ? Colors.white
                            : (isPast
                                ? context.colors.onSurfaceVariant
                                : context.colors.onSurface),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    height: 12,
                    child: isCompleted
                        ? const Icon(
                            Icons.local_fire_department,
                            size: 12,
                            color: Color(0xFFEF6C00),
                          )
                        : Container(
                            width: 4,
                            height: 4,
                            decoration: BoxDecoration(
                              color: context.colors.outlineVariant,
                              shape: BoxShape.circle,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
