import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/grit_colors.dart' show HabitTagColor, GritColorsX;
import '../theme/grit_gradients.dart';
import '../theme/grit_icons.dart';
import '../models/habit.dart';

class GritHabitRow extends StatelessWidget {
  final Habit habit;
  final VoidCallback? onTap;
  final VoidCallback? onAction;
  final String? heroTag;

  const GritHabitRow({
    super.key,
    required this.habit,
    this.onTap,
    this.onAction,
    this.heroTag,
  });

  HabitTagColor get _tag => _tagFromColor(habit.color);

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
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: habit.done
                ? _tag.bg.withValues(alpha: 0.45)
                : context.colors.outlineVariant,
            width: habit.done ? 1.5 : 1,
          ),
          boxShadow: habit.done
              ? [
                  BoxShadow(
                    color: _tag.bg.withValues(alpha: 0.18),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _IconBox(
              colorName: habit.color.name,
              tag: _tag,
              iconName: habit.iconName,
              done: habit.done,
              heroTag: heroTag,
            ),
            const SizedBox(width: 12),
            Expanded(child: _buildMiddle(context)),
            const SizedBox(width: 12),
            _buildAction(context),
          ],
        ),
      ),
    );
  }

  Widget _buildMiddle(BuildContext context) {
    switch (habit.goalType) {
      case GoalType.check:
        return _CheckMiddle(habit: habit, tag: _tag);
      case GoalType.count:
        return _ProgressMiddle(habit: habit, tag: _tag, colorName: habit.color.name);
      case GoalType.timer:
        return _ProgressMiddle(habit: habit, tag: _tag, colorName: habit.color.name, isTimer: true);
    }
  }

  Widget _buildAction(BuildContext context) {
    switch (habit.goalType) {
      case GoalType.check:
        return _CheckAction(done: habit.done, tag: _tag, onTap: onAction);
      case GoalType.count:
        return _PlusAction(tag: _tag, colorName: habit.color.name, onTap: onAction);
      case GoalType.timer:
        return _PlayAction(done: habit.done, tag: _tag, colorName: habit.color.name, onTap: onAction);
    }
  }
}

// ── Icon box ──────────────────────────────────────────────────────────────────

class _IconBox extends StatelessWidget {
  final String colorName;
  final HabitTagColor tag;
  final String iconName;
  final bool done;
  final String? heroTag;

  const _IconBox({
    required this.colorName,
    required this.tag,
    required this.iconName,
    required this.done,
    this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    final box = _buildBox(context);
    if (heroTag != null) {
      return Hero(tag: heroTag!, child: box);
    }
    return box;
  }

  Widget _buildBox(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOut,
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        gradient: done ? GritGradients.forHabitColor(colorName) : null,
        color: done ? null : tag.soft,
        borderRadius: BorderRadius.circular(14),
        boxShadow: done
            ? [
                BoxShadow(
                  color: tag.bg.withValues(alpha: 0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Icon(
        GritIcons.fromName(iconName),
        size: 22,
        color: done ? Colors.white : tag.text,
      ),
    );
  }
}

// ── Streak chip ───────────────────────────────────────────────────────────────

class _StreakChip extends StatelessWidget {
  final int streak;

  const _StreakChip({required this.streak});

  @override
  Widget build(BuildContext context) {
    if (streak == 0) return const SizedBox.shrink();
    final isHot = streak >= 7;
    final isWarm = streak >= 3;
    if (isWarm) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          gradient: isHot ? GritGradients.ember : GritGradients.sunrise,
          borderRadius: BorderRadius.circular(999),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFEF4444).withValues(alpha: 0.25),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.local_fire_department,
                size: 11, color: Colors.white),
            const SizedBox(width: 2),
            Text(
              '$streak',
              style: GoogleFonts.manrope(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ],
        ),
      );
    }
    final color = context.colors.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.local_fire_department, size: 12, color: color),
        const SizedBox(width: 2),
        Text(
          '$streak',
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}

// ── Progress bar ──────────────────────────────────────────────────────────────

class _ProgressBar extends StatelessWidget {
  final double pct;
  final HabitTagColor tag;
  final String colorName;

  const _ProgressBar({
    required this.pct,
    required this.tag,
    required this.colorName,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (ctx, constraints) {
        return Container(
          height: 7,
          decoration: BoxDecoration(
            color: context.colors.surfaceVariant,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: pct.clamp(0.0, 1.0),
              child: Container(
                decoration: BoxDecoration(
                  gradient: GritGradients.forHabitColor(colorName),
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: [
                    BoxShadow(
                      color: tag.bg.withValues(alpha: 0.35),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ── Middle sections ───────────────────────────────────────────────────────────

class _CheckMiddle extends StatelessWidget {
  final Habit habit;
  final HabitTagColor tag;

  const _CheckMiddle({required this.habit, required this.tag});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                habit.name,
                style: GoogleFonts.manrope(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: context.colors.onSurface,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 6),
            _StreakChip(streak: habit.streak),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          habit.done
              ? 'Completed · ${habit.time}'
              : 'Tap to complete · ${habit.time}',
          style: GoogleFonts.inter(
            fontSize: 11,
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _ProgressMiddle extends StatelessWidget {
  final Habit habit;
  final HabitTagColor tag;
  final String colorName;
  final bool isTimer;

  const _ProgressMiddle({
    required this.habit,
    required this.tag,
    required this.colorName,
    this.isTimer = false,
  });

  @override
  Widget build(BuildContext context) {
    final pct = habit.target > 0 ? habit.current / habit.target : 0.0;
    final pctLabel = '${(pct * 100).round()}%';
    final progressLabel =
        '${habit.current.toStringAsFixed(habit.current == habit.current.roundToDouble() ? 0 : 1)}/${habit.target.toStringAsFixed(habit.target == habit.target.roundToDouble() ? 0 : 1)} ${habit.unit}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                habit.name,
                style: GoogleFonts.manrope(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: context.colors.onSurface,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 6),
            _StreakChip(streak: habit.streak),
          ],
        ),
        const SizedBox(height: 6),
        _ProgressBar(pct: pct, tag: tag, colorName: colorName),
        const SizedBox(height: 4),
        Text(
          '$progressLabel · $pctLabel',
          style: GoogleFonts.inter(
            fontSize: 11,
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

// ── Action buttons ────────────────────────────────────────────────────────────

class _CheckAction extends StatelessWidget {
  final bool done;
  final HabitTagColor tag;
  final VoidCallback? onTap;

  const _CheckAction({required this.done, required this.tag, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: done ? GritGradients.meadow : null,
          color: done ? null : Colors.transparent,
          border: done
              ? null
              : Border.all(color: context.colors.outlineVariant, width: 1.5),
          boxShadow: done
              ? [
                  BoxShadow(
                    color: const Color(0xFF10B981).withValues(alpha: 0.4),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder: (c, a) =>
              ScaleTransition(scale: a, child: c),
          child: done
              ? const Icon(
                  Icons.check_rounded,
                  key: ValueKey('done'),
                  size: 22,
                  color: Colors.white,
                )
              : const SizedBox.shrink(key: ValueKey('idle')),
        ),
      ),
    );
  }
}

class _PlusAction extends StatelessWidget {
  final HabitTagColor tag;
  final String colorName;
  final VoidCallback? onTap;

  const _PlusAction({required this.tag, required this.colorName, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: GritGradients.forHabitColor(colorName),
          boxShadow: [
            BoxShadow(
              color: tag.bg.withValues(alpha: 0.35),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: const Icon(Icons.add_rounded, size: 20, color: Colors.white),
      ),
    );
  }
}

class _PlayAction extends StatelessWidget {
  final bool done;
  final HabitTagColor tag;
  final String colorName;
  final VoidCallback? onTap;

  const _PlayAction({
    required this.done,
    required this.tag,
    required this.colorName,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: done
              ? GritGradients.meadow
              : GritGradients.forHabitColor(colorName),
          boxShadow: [
            BoxShadow(
              color: (done ? const Color(0xFF10B981) : tag.bg)
                  .withValues(alpha: 0.35),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Icon(
          done ? Icons.check_rounded : Icons.play_arrow_rounded,
          size: 20,
          color: Colors.white,
        ),
      ),
    );
  }
}
