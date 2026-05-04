import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:grit/src/theme/grit_colors.dart';
import 'package:grit/src/theme/grit_gradients.dart';
import 'package:grit/src/widgets/grit_stat_card.dart';
import 'package:grit/src/widgets/grit_heatmap_grid.dart';
import 'package:grit/src/widgets/grit_level_badge.dart';
import 'package:grit/features/habits/presentation/providers/habit_providers.dart';
import 'package:grit/features/habits/domain/entities/habit_entity.dart';
import 'package:grit/features/achievements/domain/achievement.dart';
import 'package:grit/features/achievements/presentation/providers/achievement_providers.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeHabitsAsync = ref.watch(activeHabitsProvider);
    final analyticsRepo = ref.read(analyticsRepositoryProvider);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: context.colors.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Analytics',
          style: GoogleFonts.manrope(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: isDark
                ? const Color(0xFFE9D5FF)
                : const Color(0xFF6D28D9),
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark ? GritGradients.skyWashDark : GritGradients.skyWash,
        ),
        child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          const GritLevelBadge(),
          const SizedBox(height: 16),
          // Top stats row
          FutureBuilder<double>(
            future: analyticsRepo.getTodayCompletionRate(),
            builder: (context, snapshot) {
              final rate = snapshot.data ?? 0.0;
              return activeHabitsAsync.when(
                data: (habits) => Row(
                  children: [
                    Expanded(
                      child: GritStatCard(
                        icon: Icons.today,
                        iconColor: Colors.white,
                        iconBg: Colors.white,
                        value: '${(rate * 100).round()}',
                        unit: '%',
                        label: 'Today',
                        gradient: GritGradients.meadow,
                        glowColor: const Color(0xFF10B981),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GritStatCard(
                        icon: Icons.list_alt,
                        iconColor: Colors.white,
                        iconBg: Colors.white,
                        value: habits.length.toString(),
                        label: 'Active',
                        gradient: GritGradients.ocean,
                        glowColor: const Color(0xFF3B82F6),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FutureBuilder<double>(
                        future: Future.wait(habits.map((h) => analyticsRepo.getCurrentStreak(h.id)))
                            .then((streaks) => streaks.isEmpty ? 0.0 : streaks.reduce((a, b) => a + b) / streaks.length),
                        builder: (context, avgSnap) {
                          final avg = avgSnap.data ?? 0.0;
                          return GritStatCard(
                            icon: Icons.local_fire_department,
                            iconColor: Colors.white,
                            iconBg: Colors.white,
                            value: avg == 0 ? '—' : avg.toStringAsFixed(1),
                            label: 'Avg Streak',
                            gradient: GritGradients.ember,
                            glowColor: const Color(0xFFEF4444),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                loading: () => Row(
                  children: [
                    Expanded(
                      child: GritStatCard(
                        icon: Icons.today,
                        iconColor: const Color(0xFF059669),
                        iconBg: const Color(0xFFD1FAE5),
                        value: '—',
                        unit: '%',
                        label: 'Today',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GritStatCard(
                        icon: Icons.list_alt,
                        iconColor: GritColors.primary,
                        iconBg: context.colors.surfaceVariant,
                        value: '—',
                        label: 'Active Habits',
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: GritStatCard(
                        icon: Icons.trending_up,
                        iconColor: Color(0xFF7C3AED),
                        iconBg: Color(0xFFEDE9FE),
                        value: '—',
                        label: 'Avg Streak',
                      ),
                    ),
                  ],
                ),
                error: (err, st) => const SizedBox.shrink(),
              );
            },
          ),
          const SizedBox(height: 24),

          // Achievements section
          _AchievementsSection(),
          const SizedBox(height: 24),

          // Habit breakdown header
          Text(
            'HABIT BREAKDOWN',
            style: GoogleFonts.manrope(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: context.colors.onSurfaceVariant,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 8),

          // Habit breakdown list
          activeHabitsAsync.when(
            data: (habits) {
              if (habits.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: context.colors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: context.colors.outlineVariant),
                  ),
                  child: Center(
                    child: Text(
                      'No active habits yet',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                );
              }
              return Column(
                children: habits.map((habit) => _HabitBreakdownCard(habit: habit)).toList(),
              );
            },
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: CircularProgressIndicator(),
              ),
            ),
            error: (err, _) => Center(
              child: Text(
                'Failed to load habits',
                style: GoogleFonts.inter(fontSize: 14, color: context.colors.onSurfaceVariant),
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}

class _AchievementsSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final achievementsAsync = ref.watch(achievementsProvider);

    return achievementsAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (achievements) {
        final unlockedCount = achievements.where((a) => a.unlocked).length;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'ACHIEVEMENTS',
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: context.colors.onSurfaceVariant,
                    letterSpacing: 0.8,
                  ),
                ),
                const Spacer(),
                Text(
                  '$unlockedCount/${achievements.length}',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 130,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: achievements.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) =>
                    _AchievementCard(achievement: achievements[index]),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _AchievementCard extends StatelessWidget {
  final Achievement achievement;

  const _AchievementCard({required this.achievement});

  @override
  Widget build(BuildContext context) {
    final locked = !achievement.unlocked;

    return Opacity(
      opacity: locked ? 0.5 : 1.0,
      child: Container(
        width: 120,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: achievement.unlocked
                ? GritColors.streakOrange.withValues(alpha: 0.4)
                : context.colors.outlineVariant,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(achievement.emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 6),
            Text(
              achievement.title,
              style: GoogleFonts.manrope(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: context.colors.onSurface,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: achievement.progress,
                minHeight: 4,
                backgroundColor: context.colors.surfaceVariant,
                valueColor: AlwaysStoppedAnimation(
                  achievement.unlocked ? GritColors.streakOrange : context.colors.outline,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              achievement.progressLabel,
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitBreakdownCard extends ConsumerWidget {
  final HabitEntity habit;

  const _HabitBreakdownCard({required this.habit});

  Color _heatmapColor() => HabitTagColor.fromName(habit.colorValue).bg;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsRepo = ref.read(analyticsRepositoryProvider);
    final tag = HabitTagColor.fromName(habit.colorValue);
    final gradient = GritGradients.forHabitColor(habit.colorValue);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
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
          // Header strip with gradient accent
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  tag.bg.withValues(alpha: 0.12),
                  tag.bg.withValues(alpha: 0.0),
                ],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    gradient: gradient,
                    borderRadius: BorderRadius.circular(9),
                    boxShadow: [
                      BoxShadow(
                        color: tag.bg.withValues(alpha: 0.4),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.bolt, size: 16, color: Colors.white),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    habit.name,
                    style: GoogleFonts.manrope(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: context.colors.onSurface,
                    ),
                  ),
                ),
                Consumer(builder: (context, ref, _) {
                  final streakAsync = ref.watch(currentStreakProvider(habit.id));
                  return streakAsync.when(
                    loading: () => const SizedBox.shrink(),
                    error: (_, _) => const SizedBox.shrink(),
                    data: (streak) {
                      if (streak == 0) return const SizedBox.shrink();
                      return Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          gradient: GritGradients.ember,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.local_fire_department,
                                size: 11, color: Colors.white),
                            const SizedBox(width: 3),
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
                    },
                  );
                }),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ref.watch(habitHeatmapProvider(habit.id)).when(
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
                          color: _heatmapColor()),
                      data: (intensities) => GritHeatmapGrid(
                          intensities: intensities, color: _heatmapColor()),
                    ),
                const SizedBox(height: 10),
                FutureBuilder<List<double>>(
                  future: Future.wait([
                    analyticsRepo.getWeeklyCompletion(habit.id),
                    analyticsRepo.getMonthlyCompletion(habit.id),
                  ]),
                  builder: (context, snapshot) {
                    final weekly = snapshot.data?[0] ?? 0;
                    final monthly = snapshot.data?[1] ?? 0;
                    return Row(
                      children: [
                        _MiniStat(
                          label: 'WEEK',
                          value: '${(weekly * 100).round()}%',
                          color: tag.bg,
                        ),
                        const SizedBox(width: 8),
                        _MiniStat(
                          label: 'MONTH',
                          value: '${(monthly * 100).round()}%',
                          color: tag.bg,
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MiniStat({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: GoogleFonts.manrope(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: color,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            value,
            style: GoogleFonts.manrope(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: context.colors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
