import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/grit_colors.dart';
import '../theme/grit_icons.dart';
import '../models/habit.dart';

class GritGroupHeader extends StatelessWidget {
  final String name;
  final String iconName;
  final HabitColorName color;
  final int doneCount;
  final int totalCount;
  final VoidCallback? onTap;

  const GritGroupHeader({
    super.key,
    required this.name,
    this.iconName = 'fitness_center',
    this.color = HabitColorName.emerald,
    this.doneCount = 0,
    this.totalCount = 0,
    this.onTap,
  });

  HabitTagColor get _tag => _tagFromColor(color);

  static HabitTagColor _tagFromColor(HabitColorName c) => switch (c) {
    HabitColorName.cobalt => HabitTagColor.cobalt,
    HabitColorName.violet => HabitTagColor.violet,
    HabitColorName.rose => HabitTagColor.rose,
    HabitColorName.amber => HabitTagColor.amber,
    HabitColorName.teal => HabitTagColor.teal,
    HabitColorName.slate => HabitTagColor.slate,
    HabitColorName.pink => HabitTagColor.pink,
    HabitColorName.lime => HabitTagColor.lime,
    HabitColorName.indigo => HabitTagColor.indigo,
    _ => HabitTagColor.emerald,
  };

  @override
  Widget build(BuildContext context) {
    final tag = _tag;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: tag.soft,
              borderRadius: BorderRadius.circular(7),
            ),
            child: Icon(
              GritIcons.fromName(iconName),
              size: 13,
              color: tag.text,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            name,
            style: GoogleFonts.manrope(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: context.colors.onSurface,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$doneCount/$totalCount',
            style: GoogleFonts.inter(
              fontSize: 11,
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const Spacer(),
          Icon(
            Icons.chevron_right,
            size: 18,
            color: context.colors.outline,
          ),
        ],
      ),
    );
  }
}
