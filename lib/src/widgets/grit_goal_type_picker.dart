import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/grit_colors.dart';
import '../models/habit.dart';

class GritGoalTypePicker extends StatelessWidget {
  final GoalType selected;
  final ValueChanged<GoalType>? onChanged;

  const GritGoalTypePicker({
    super.key,
    required this.selected,
    this.onChanged,
  });

  static const _options = [
    _GoalOption(
      type: GoalType.check,
      icon: Icons.check_circle_outline,
      label: 'Check',
      subtitle: 'Yes / No',
    ),
    _GoalOption(
      type: GoalType.count,
      icon: Icons.bar_chart,
      label: 'Count',
      subtitle: 'n / target',
    ),
    _GoalOption(
      type: GoalType.timer,
      icon: Icons.timer_outlined,
      label: 'Timer',
      subtitle: 'duration',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: _options.map((opt) {
        final isSelected = opt.type == selected;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: opt == _options.last ? 0 : 6,
            ),
            child: GestureDetector(
              onTap: onChanged != null ? () => onChanged!(opt.type) : null,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                decoration: BoxDecoration(
                  color: isSelected ? GritColors.primary : context.colors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: isSelected
                      ? null
                      : Border.all(color: context.colors.outlineVariant),
                ),
                padding: const EdgeInsets.symmetric(
                  vertical: 11,
                  horizontal: 4,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      opt.icon,
                      size: 20,
                      color: isSelected
                          ? GritColors.onPrimary
                          : context.colors.onSurfaceVariant,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      opt.label,
                      style: GoogleFonts.manrope(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isSelected
                            ? GritColors.onPrimary
                            : context.colors.onSurface,
                      ),
                    ),
                    Text(
                      opt.subtitle,
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        color: isSelected
                            ? GritColors.onPrimary.withValues(alpha: 0.7)
                            : context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _GoalOption {
  final GoalType type;
  final IconData icon;
  final String label;
  final String subtitle;

  const _GoalOption({
    required this.type,
    required this.icon,
    required this.label,
    required this.subtitle,
  });
}
