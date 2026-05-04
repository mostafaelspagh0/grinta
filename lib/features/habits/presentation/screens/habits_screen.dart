import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:grit/src/theme/grit_colors.dart';
import 'package:grit/src/theme/grit_gradients.dart';
import 'package:grit/src/theme/grit_icons.dart';
import 'package:grit/src/widgets/grit_fab.dart';
import 'package:grit/features/habits/domain/entities/habit_entity.dart';
import 'package:grit/features/habits/presentation/providers/habit_providers.dart';

class HabitsScreen extends ConsumerWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitsAsync = ref.watch(activeHabitsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final headingColor = isDark
        ? const Color(0xFFE9D5FF)
        : const Color(0xFF6D28D9);

    return Scaffold(
      backgroundColor: context.colors.bg,
      floatingActionButton: GritFab(
        onTap: () => context.push('/habits/add'),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark ? GritGradients.skyWashDark : GritGradients.skyWash,
        ),
        child: SafeArea(
          child: habitsAsync.when(
            skipLoadingOnReload: true,
            skipLoadingOnRefresh: true,
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(
              child: Text('Error: $e',
                  style: GoogleFonts.inter(color: GritColors.error)),
            ),
            data: (habits) => CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                  sliver: SliverToBoxAdapter(
                    child: _Header(
                      count: habits.length,
                      headingColor: headingColor,
                    ),
                  ),
                ),
                if (habits.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _EmptyState(
                      onTap: () => context.push('/habits/add'),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                    sliver: SliverList.separated(
                      itemCount: habits.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final habit = habits[index];
                        return Dismissible(
                          key: ValueKey(habit.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 22),
                            decoration: BoxDecoration(
                              gradient: GritGradients.ember,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Icon(Icons.delete_outline,
                                    color: Colors.white, size: 22),
                                SizedBox(width: 6),
                                Text(
                                  'Delete',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          confirmDismiss: (_) =>
                              _showDeleteDialog(context, habit.name),
                          onDismissed: (_) async {
                            await ref
                                .read(habitRepositoryProvider)
                                .deleteHabit(habit.id);
                            ref.invalidate(activeHabitsProvider);
                          },
                          child: _HabitCard(
                            habit: habit,
                            onTap: () =>
                                context.push('/habits/${habit.id}'),
                            onEdit: () =>
                                context.push('/habits/${habit.id}/edit'),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<bool?> _showDeleteDialog(BuildContext context, String name) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete habit?',
            style: GoogleFonts.manrope(fontWeight: FontWeight.w800)),
        content: Text(
          'Are you sure you want to delete "$name"? This cannot be undone.',
          style: GoogleFonts.inter(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text('Delete', style: TextStyle(color: GritColors.error)),
          ),
        ],
      ),
    );
  }
}

// ─── Header ─────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  final int count;
  final Color headingColor;
  const _Header({required this.count, required this.headingColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'My Habits',
                style: GoogleFonts.manrope(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: headingColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                count == 0
                    ? 'Create your first habit to get started'
                    : '$count active ${count == 1 ? "habit" : "habits"} in motion',
                style: GoogleFonts.manrope(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (count > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              gradient: GritGradients.cosmic,
              borderRadius: BorderRadius.circular(999),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF7C3AED).withValues(alpha: 0.32),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Text(
              '$count',
              style: GoogleFonts.manrope(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ),
      ],
    );
  }
}

// ─── Habit card ─────────────────────────────────────────────────────────────

class _HabitCard extends ConsumerWidget {
  final HabitEntity habit;
  final VoidCallback onTap;
  final VoidCallback onEdit;

  const _HabitCard({
    required this.habit,
    required this.onTap,
    required this.onEdit,
  });

  String _goalLabel() => switch (habit.goalType) {
        GoalType.check => 'Check-in',
        GoalType.count =>
          '${habit.targetCount?.toStringAsFixed(0) ?? '1'}× per day',
        GoalType.timer =>
          _formatDuration(habit.targetDurationSeconds ?? 0),
      };

  String _formatDuration(int seconds) {
    if (seconds >= 3600) return '${(seconds / 3600).toStringAsFixed(0)} hr';
    if (seconds >= 60) return '${(seconds / 60).toStringAsFixed(0)} min';
    return '${seconds}s';
  }

  String _frequencyLabel() => switch (habit.frequencyType) {
        FrequencyType.daily => 'Daily',
        FrequencyType.specificDays => 'Specific days',
        FrequencyType.timesPerWeek =>
          '${habit.frequencyConfig.timesPerWeek}× / wk',
      };

  IconData _goalIcon() => switch (habit.goalType) {
        GoalType.check => Icons.check_circle_outline,
        GoalType.count => Icons.repeat,
        GoalType.timer => Icons.timer_outlined,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tag = HabitTagColor.fromName(habit.colorValue);
    final gradient = GritGradients.forHabitColor(habit.colorValue);
    final streak =
        ref.watch(currentStreakProvider(habit.id)).valueOrNull ?? 0;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: context.colors.outlineVariant),
          boxShadow: [
            BoxShadow(
              color: tag.bg.withValues(alpha: 0.06),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Hero(
              tag: 'habit-icon-${habit.id}',
              child: Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: gradient,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: tag.bg.withValues(alpha: 0.4),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(
                  GritIcons.fromName(habit.iconKey),
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    habit.name,
                    style: GoogleFonts.manrope(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: context.colors.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _Pill(
                        icon: _goalIcon(),
                        label: _goalLabel(),
                        tag: tag,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: _Pill(
                          icon: Icons.event_repeat,
                          label: _frequencyLabel(),
                          tag: tag,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (streak > 0) ...[
              _StreakBadge(streak: streak),
              const SizedBox(width: 4),
            ],
            IconButton(
              icon: Icon(Icons.edit_outlined,
                  size: 20, color: context.colors.onSurfaceVariant),
              onPressed: onEdit,
              padding: EdgeInsets.zero,
              constraints:
                  const BoxConstraints(minWidth: 36, minHeight: 36),
            ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final IconData icon;
  final String label;
  final HabitTagColor tag;
  const _Pill({required this.icon, required this.label, required this.tag});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: tag.bg.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: tag.text),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: GoogleFonts.manrope(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: context.colors.onSurface,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _StreakBadge extends StatelessWidget {
  final int streak;
  const _StreakBadge({required this.streak});

  @override
  Widget build(BuildContext context) {
    final isHot = streak >= 7;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
              size: 12, color: Colors.white),
          const SizedBox(width: 3),
          Text(
            '$streak',
            style: GoogleFonts.manrope(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Empty state ────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final VoidCallback onTap;
  const _EmptyState({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                gradient: GritGradients.cosmic,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF7C3AED).withValues(alpha: 0.4),
                    blurRadius: 22,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: const Icon(Icons.bolt, size: 36, color: Colors.white),
            ),
            const SizedBox(height: 18),
            Text(
              'No habits yet',
              style: GoogleFonts.manrope(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: context.colors.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Build your streak. One small win at a time.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 22),
            GestureDetector(
              onTap: onTap,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                decoration: BoxDecoration(
                  gradient: GritGradients.cosmic,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF7C3AED).withValues(alpha: 0.4),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.add, color: Colors.white, size: 18),
                    const SizedBox(width: 6),
                    Text(
                      'Create habit',
                      style: GoogleFonts.manrope(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
