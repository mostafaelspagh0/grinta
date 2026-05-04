import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:grit/src/theme/grit_colors.dart';
import 'package:grit/src/theme/grit_gradients.dart';
import 'package:grit/src/theme/grit_icons.dart';
import 'package:grit/src/widgets/grit_heatmap_grid.dart';
import 'package:grit/src/widgets/grit_stat_card.dart';
import 'package:grit/features/habits/domain/entities/habit_entity.dart';
import 'package:grit/features/habits/domain/entities/habit_log_entity.dart';
import 'package:grit/features/habits/presentation/providers/habit_providers.dart';

class HabitDetailScreen extends ConsumerWidget {
  final String habitId;

  const HabitDetailScreen({super.key, required this.habitId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitAsync = ref.watch(habitByIdProvider(habitId));

    return habitAsync.when(
      loading: () => Scaffold(
        backgroundColor: context.colors.bg,
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        backgroundColor: context.colors.bg,
        appBar: AppBar(backgroundColor: context.colors.bg, elevation: 0),
        body: Center(
          child: Text(
            'Error: $e',
            style: GoogleFonts.inter(color: GritColors.error),
          ),
        ),
      ),
      data: (habit) {
        if (habit == null) {
          return Scaffold(
            backgroundColor: context.colors.bg,
            appBar: AppBar(backgroundColor: context.colors.bg, elevation: 0),
            body: Center(
              child: Text(
                'Habit not found.',
                style: GoogleFonts.inter(
                    color: context.colors.onSurfaceVariant),
              ),
            ),
          );
        }
        return _HabitDetailBody(habit: habit, habitId: habitId);
      },
    );
  }
}

// ─── Milestones ──────────────────────────────────────────────────────────────

const _milestones = [3, 7, 14, 30, 60, 100, 180, 365];

String _milestoneLabel(int days) => switch (days) {
      3 => 'Spark',
      7 => 'Kindling',
      14 => 'Two-Week',
      30 => 'Monthly',
      60 => 'Forge',
      100 => 'Centurion',
      180 => 'Half-Year',
      365 => 'Year One',
      _ => '$days days',
    };

IconData _milestoneIcon(int days) => switch (days) {
      3 => Icons.bolt,
      7 => Icons.local_fire_department,
      14 => Icons.whatshot,
      30 => Icons.workspace_premium,
      60 => Icons.shield,
      100 => Icons.military_tech,
      180 => Icons.diamond,
      365 => Icons.emoji_events,
      _ => Icons.star,
    };

// ─── Body ────────────────────────────────────────────────────────────────────

class _HabitDetailBody extends ConsumerWidget {
  final HabitEntity habit;
  final String habitId;

  const _HabitDetailBody({required this.habit, required this.habitId});

  String _formatDuration(int seconds) {
    if (seconds >= 3600) {
      final h = (seconds / 3600).toStringAsFixed(0);
      return '$h hr';
    }
    if (seconds >= 60) {
      final m = (seconds / 60).toStringAsFixed(0);
      return '$m min';
    }
    return '${seconds}s';
  }

  String _goalLabel() => switch (habit.goalType) {
        GoalType.check => 'Check-in',
        GoalType.count =>
          '${habit.targetCount?.toStringAsFixed(0) ?? '1'}× per day',
        GoalType.timer =>
          _formatDuration(habit.targetDurationSeconds ?? 0),
      };

  IconData _goalIcon() => switch (habit.goalType) {
        GoalType.check => Icons.check_circle_outline,
        GoalType.count => Icons.repeat,
        GoalType.timer => Icons.timer_outlined,
      };

  String _frequencyLabel() => switch (habit.frequencyType) {
        FrequencyType.daily => 'Every day',
        FrequencyType.specificDays => () {
            const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
            final days = habit.frequencyConfig.specificDays
                .map((d) => names[(d - 1).clamp(0, 6)])
                .join(' · ');
            return days.isEmpty ? 'Specific days' : days;
          }(),
        FrequencyType.timesPerWeek =>
          '${habit.frequencyConfig.timesPerWeek}× per week',
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tag = HabitTagColor.fromName(habit.colorValue);
    final habitGradient = GritGradients.forHabitColor(habit.colorValue);
    final currentStreakAsync = ref.watch(currentStreakProvider(habitId));
    final bestStreakAsync = ref.watch(bestStreakProvider(habitId));

    return Scaffold(
      backgroundColor: context.colors.bg,
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark ? GritGradients.skyWashDark : GritGradients.skyWash,
        ),
        child: CustomScrollView(
          slivers: [
            _Hero(habit: habit, gradient: habitGradient, tag: tag),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _TodayStatusBlock(
                      habit: habit,
                      tag: tag,
                      gradient: habitGradient,
                      currentStreakAsync: currentStreakAsync),
                  const SizedBox(height: 14),
                  _SectionLabel('STREAKS'),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: currentStreakAsync.when(
                          loading: () => const _StatSkeleton(),
                          error: (_, _) => GritStatCard(
                            icon: Icons.local_fire_department,
                            iconColor: Colors.white,
                            iconBg: Colors.white,
                            value: '—',
                            label: 'Current',
                            gradient: GritGradients.ember,
                            glowColor: const Color(0xFFEF4444),
                          ),
                          data: (s) => GritStatCard(
                            icon: Icons.local_fire_department,
                            iconColor: Colors.white,
                            iconBg: Colors.white,
                            value: s.toString(),
                            unit: s == 1 ? 'day' : 'days',
                            label: 'Current',
                            gradient: GritGradients.ember,
                            glowColor: const Color(0xFFEF4444),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: bestStreakAsync.when(
                          loading: () => const _StatSkeleton(),
                          error: (_, _) => GritStatCard(
                            icon: Icons.emoji_events,
                            iconColor: Colors.white,
                            iconBg: Colors.white,
                            value: '—',
                            label: 'Best',
                            gradient: GritGradients.sunrise,
                            glowColor: const Color(0xFFFF7E5F),
                          ),
                          data: (b) => GritStatCard(
                            icon: Icons.emoji_events,
                            iconColor: Colors.white,
                            iconBg: Colors.white,
                            value: b.toString(),
                            unit: b == 1 ? 'day' : 'days',
                            label: 'Best',
                            gradient: GritGradients.sunrise,
                            glowColor: const Color(0xFFFF7E5F),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _SectionLabel('MILESTONES'),
                  const SizedBox(height: 8),
                  currentStreakAsync.when(
                    loading: () => const SizedBox(
                      height: 120,
                      child: Center(
                        child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    ),
                    error: (_, _) => const SizedBox.shrink(),
                    data: (streak) => _MilestoneCard(
                      currentStreak: streak,
                      tag: tag,
                      gradient: habitGradient,
                    ),
                  ),
                  const SizedBox(height: 18),
                  _SectionLabel('PERFORMANCE'),
                  const SizedBox(height: 8),
                  FutureBuilder<List<double>>(
                    future: Future.wait([
                      ref
                          .read(analyticsRepositoryProvider)
                          .getWeeklyCompletion(habitId),
                      ref
                          .read(analyticsRepositoryProvider)
                          .getMonthlyCompletion(habitId),
                    ]),
                    builder: (context, snap) {
                      final week =
                          ((snap.data?[0] ?? 0) * 100).round();
                      final month =
                          ((snap.data?[1] ?? 0) * 100).round();
                      return Row(
                        children: [
                          Expanded(
                            child: GritStatCard(
                              icon: Icons.calendar_view_week,
                              iconColor: Colors.white,
                              iconBg: Colors.white,
                              value: '$week',
                              unit: '%',
                              label: 'This Week',
                              gradient: GritGradients.ocean,
                              glowColor: const Color(0xFF3B82F6),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: GritStatCard(
                              icon: Icons.calendar_month,
                              iconColor: Colors.white,
                              iconBg: Colors.white,
                              value: '$month',
                              unit: '%',
                              label: 'This Month',
                              gradient: GritGradients.aurora,
                              glowColor: const Color(0xFF8B5CF6),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 18),
                  _SectionLabel('ACTIVITY'),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: context.colors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border:
                          Border.all(color: context.colors.outlineVariant),
                      boxShadow: [
                        BoxShadow(
                          color: tag.bg.withValues(alpha: 0.06),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(14),
                    child: ref.watch(habitHeatmapProvider(habitId)).when(
                          loading: () => SizedBox(
                            height: 150,
                            child: Center(
                              child: SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: tag.bg,
                                ),
                              ),
                            ),
                          ),
                          error: (_, _) => GritHeatmapGrid(
                              intensities: List.filled(kHeatmapDays, 0.0),
                              color: tag.bg),
                          data: (intensities) => GritHeatmapGrid(
                              intensities: intensities, color: tag.bg),
                        ),
                  ),
                  const SizedBox(height: 18),
                  _SectionLabel('DETAILS'),
                  const SizedBox(height: 8),
                  _DetailsCard(
                    chips: [
                      _DetailChip(
                        icon: _goalIcon(),
                        label: _goalLabel(),
                        tag: tag,
                      ),
                      _DetailChip(
                        icon: Icons.event_repeat,
                        label: _frequencyLabel(),
                        tag: tag,
                      ),
                    ],
                  ),
                  if ((habit.description ?? '').isNotEmpty) ...[
                    const SizedBox(height: 14),
                    _NoteCard(text: habit.description!, tag: tag),
                  ],
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Hero ────────────────────────────────────────────────────────────────────

class _Hero extends StatelessWidget {
  final HabitEntity habit;
  final LinearGradient gradient;
  final HabitTagColor tag;

  const _Hero({required this.habit, required this.gradient, required this.tag});

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      stretch: true,
      expandedHeight: 220,
      backgroundColor: tag.bg,
      foregroundColor: Colors.white,
      iconTheme: const IconThemeData(color: Colors.white),
      actionsIconTheme: const IconThemeData(color: Colors.white),
      title: Text(
        habit.name,
        style: GoogleFonts.manrope(
          fontSize: 17,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.edit_outlined),
          onPressed: () => context.push('/habits/${habit.id}/edit'),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.parallax,
        background: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(decoration: BoxDecoration(gradient: gradient)),
            // Soft vignette to keep title legible at the bottom
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.0),
                    Colors.black.withValues(alpha: 0.32),
                  ],
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 56, 20, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Hero(
                      tag: 'habit-icon-${habit.id}',
                      child: Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.3),
                            width: 1,
                          ),
                        ),
                        child: Icon(
                          GritIcons.fromName(habit.iconKey),
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      habit.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.manrope(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
    );
  }
}

// ─── Today status + nudge ────────────────────────────────────────────────────

class _TodayStatusBlock extends ConsumerWidget {
  final HabitEntity habit;
  final HabitTagColor tag;
  final LinearGradient gradient;
  final AsyncValue<int> currentStreakAsync;

  const _TodayStatusBlock({
    required this.habit,
    required this.tag,
    required this.gradient,
    required this.currentStreakAsync,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logRepo = ref.watch(habitLogRepositoryProvider);
    final today = DateTime.now();
    return FutureBuilder<HabitLogEntity?>(
      future: logRepo.getLogForDate(habit.id, today),
      builder: (context, snap) {
        final log = snap.data;
        final done = log?.isCompleted ?? false;
        final streak = currentStreakAsync.value ?? 0;
        final nudge = _nudge(done, streak);
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: context.colors.outlineVariant),
            boxShadow: [
              BoxShadow(
                color: tag.bg.withValues(alpha: 0.08),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  gradient:
                      done ? GritGradients.meadow : gradient,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: [
                    BoxShadow(
                      color: (done
                              ? const Color(0xFF10B981)
                              : tag.bg)
                          .withValues(alpha: 0.32),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      done
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      color: Colors.white,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      done ? 'Done today' : 'Not yet today',
                      style: GoogleFonts.manrope(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  nudge,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: context.colors.onSurface,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _nudge(bool done, int streak) {
    if (done) {
      if (streak >= 30) return 'Legendary discipline. Keep it rolling.';
      if (streak >= 7) return "$streak-day streak. You're on fire.";
      if (streak > 1) return 'Day $streak — momentum building.';
      return 'Great start. See you again tomorrow.';
    }
    if (streak == 0) return 'A small win today plants tomorrow’s habit.';
    final next = _milestones.firstWhere(
      (m) => m > streak,
      orElse: () => streak + 1,
    );
    final diff = next - streak;
    return '$streak-day streak — $diff to "${_milestoneLabel(next)}".';
  }
}

// ─── Milestone card ──────────────────────────────────────────────────────────

class _MilestoneCard extends StatelessWidget {
  final int currentStreak;
  final HabitTagColor tag;
  final LinearGradient gradient;

  const _MilestoneCard({
    required this.currentStreak,
    required this.tag,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    final unlocked =
        _milestones.where((m) => currentStreak >= m).toList();
    final next = _milestones.firstWhere(
      (m) => m > currentStreak,
      orElse: () => _milestones.last,
    );
    final reachedTop = currentStreak >= _milestones.last;
    final prev = unlocked.isEmpty ? 0 : unlocked.last;
    final span = (next - prev).clamp(1, 1 << 30);
    final progress =
        ((currentStreak - prev) / span).clamp(0.0, 1.0).toDouble();

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.colors.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: tag.bg.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: gradient,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: tag.bg.withValues(alpha: 0.4),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(_milestoneIcon(next),
                    color: Colors.white, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      reachedTop
                          ? 'All milestones unlocked'
                          : 'Next: ${_milestoneLabel(next)}',
                      style: GoogleFonts.manrope(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: context.colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      reachedTop
                          ? '$currentStreak-day streak — beyond the chart.'
                          : '$currentStreak / $next days',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (!reachedTop)
                Text(
                  '${(progress * 100).round()}%',
                  style: GoogleFonts.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: tag.text,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: SizedBox(
              height: 8,
              child: Stack(
                children: [
                  Container(color: context.colors.surfaceContainer),
                  FractionallySizedBox(
                    widthFactor: reachedTop ? 1.0 : progress,
                    child: DecoratedBox(
                      decoration: BoxDecoration(gradient: gradient),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _milestones.map((m) {
              final isUnlocked = currentStreak >= m;
              return _MilestoneBadge(
                days: m,
                unlocked: isUnlocked,
                gradient: gradient,
                tag: tag,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _MilestoneBadge extends StatelessWidget {
  final int days;
  final bool unlocked;
  final LinearGradient gradient;
  final HabitTagColor tag;

  const _MilestoneBadge({
    required this.days,
    required this.unlocked,
    required this.gradient,
    required this.tag,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        gradient: unlocked ? gradient : null,
        color: unlocked ? null : context.colors.surfaceContainer,
        borderRadius: BorderRadius.circular(999),
        border: unlocked
            ? null
            : Border.all(color: context.colors.outlineVariant),
        boxShadow: unlocked
            ? [
                BoxShadow(
                  color: tag.bg.withValues(alpha: 0.32),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _milestoneIcon(days),
            size: 13,
            color: unlocked
                ? Colors.white
                : context.colors.onSurfaceVariant,
          ),
          const SizedBox(width: 5),
          Text(
            '${days}d',
            style: GoogleFonts.manrope(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: unlocked
                  ? Colors.white
                  : context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Section label ───────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.manrope(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        color: context.colors.onSurfaceVariant,
        letterSpacing: 1.0,
      ),
    );
  }
}

// ─── Stat skeleton ───────────────────────────────────────────────────────────

class _StatSkeleton extends StatelessWidget {
  const _StatSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 110,
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.colors.outlineVariant),
      ),
      child: const Center(
        child: SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }
}

// ─── Detail chips card ──────────────────────────────────────────────────────

class _DetailsCard extends StatelessWidget {
  final List<_DetailChip> chips;
  const _DetailsCard({required this.chips});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.colors.outlineVariant),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: chips,
      ),
    );
  }
}

class _DetailChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final HabitTagColor tag;

  const _DetailChip({
    required this.icon,
    required this.label,
    required this.tag,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: tag.bg.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: tag.text),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.manrope(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: context.colors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Notes ──────────────────────────────────────────────────────────────────

class _NoteCard extends StatelessWidget {
  final String text;
  final HabitTagColor tag;
  const _NoteCard({required this.text, required this.tag});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.colors.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.notes_rounded, size: 18, color: tag.text),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: context.colors.onSurface,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
