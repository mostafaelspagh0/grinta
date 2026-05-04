import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:grit/src/theme/grit_colors.dart';
import 'package:grit/src/theme/grit_gradients.dart';
import 'package:grit/src/widgets/grit_celebration_overlay.dart';
import 'package:grit/src/widgets/grit_habit_row.dart';
import 'package:grit/src/widgets/grit_daily_progress_card.dart';
import 'package:grit/src/widgets/grit_empty_state.dart';
import 'package:grit/src/widgets/grit_fab.dart';
import 'package:grit/src/widgets/grit_level_badge.dart';
import 'package:grit/src/widgets/grit_quote_card.dart';
import 'package:grit/src/widgets/grit_week_strip.dart';
import 'package:grit/features/habits/presentation/providers/today_providers.dart';
import 'package:grit/features/habits/presentation/mappers/habit_mapper.dart';
import 'package:grit/features/habits/domain/entities/habit_entity.dart';

class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  bool _wasAllDone = false;
  bool _showCelebration = false;
  String _lastDayKey = '';

  void _showTimerSheet(BuildContext context, TodayHabitItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _TimerSheet(item: item, ref: ref),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String _dateString() {
    final now = DateTime.now();
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${weekdays[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}';
  }

  void _maybeCelebrate(List<TodayHabitItem> items) {
    final now = DateTime.now();
    final dayKey = '${now.year}-${now.month}-${now.day}';
    if (dayKey != _lastDayKey) {
      _lastDayKey = dayKey;
      _wasAllDone = items.isNotEmpty && items.every((i) => i.isCompleted);
      return;
    }
    final allDone = items.isNotEmpty && items.every((i) => i.isCompleted);
    if (allDone && !_wasAllDone) {
      HapticFeedback.mediumImpact();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _showCelebration = true);
      });
    }
    _wasAllDone = allDone;
  }

  @override
  Widget build(BuildContext context) {
    final todayAsync = ref.watch(todayHabitsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final headingColor = isDark
        ? const Color(0xFFE9D5FF)
        : const Color(0xFF6D28D9);

    return Scaffold(
      backgroundColor: context.colors.bg,
      floatingActionButton: GritFab(
        onTap: () => context.push('/habits/add'),
      ),
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: isDark
                  ? GritGradients.skyWashDark
                  : GritGradients.skyWash,
            ),
            child: SafeArea(
              child: todayAsync.when(
                skipLoadingOnReload: true,
                skipLoadingOnRefresh: true,
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(
                  child: Text(
                    'Error: $e',
                    style: GoogleFonts.inter(color: GritColors.error),
                  ),
                ),
                data: (items) {
                  _maybeCelebrate(items);

                  final completedCount =
                      items.where((i) => i.isCompleted).length;
                  final completedIndices = <int>{};
                  if (completedCount > 0) {
                    completedIndices.add(DateTime.now().weekday - 1);
                  }

                  return CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          _greeting(),
                                          style: GoogleFonts.manrope(
                                            fontSize: 28,
                                            fontWeight: FontWeight.w900,
                                            color: headingColor,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          _dateString(),
                                          style: GoogleFonts.manrope(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: context
                                                .colors.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const GritLevelBadge(compact: true),
                                ],
                              ),
                              const SizedBox(height: 16),
                              GritDailyProgressCard(
                                done: completedCount,
                                total: items.length,
                              ),
                              const SizedBox(height: 14),
                              const GritQuoteCard(),
                              const SizedBox(height: 14),
                              GritWeekStrip(
                                todayIndex: DateTime.now().weekday - 1,
                                completedIndices: completedIndices,
                              ),
                              const SizedBox(height: 20),
                            ],
                          ),
                        ),
                      ),
                      if (items.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: GritEmptyState(
                              onAddHabit: () => context.push('/habits/add'),
                            ),
                          ),
                        )
                      else
                        SliverPadding(
                          padding:
                              const EdgeInsets.fromLTRB(20, 0, 20, 100),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final item = items[index];
                                final uiHabit =
                                    HabitMapper.fromTodayItem(item);
                                return Padding(
                                  padding:
                                      const EdgeInsets.only(bottom: 10),
                                  child: GritHabitRow(
                                    habit: uiHabit,
                                    heroTag:
                                        'habit-icon-${item.habit.id}',
                                    onTap: () => context
                                        .push('/habits/${item.habit.id}'),
                                    onAction: () {
                                      HapticFeedback.selectionClick();
                                      final notifier = ref.read(
                                          todayActionsProvider.notifier);
                                      switch (item.habit.goalType) {
                                        case GoalType.check:
                                          if (item.isCompleted) {
                                            notifier.uncompleteHabit(item);
                                          } else {
                                            notifier.completeHabit(item);
                                          }
                                        case GoalType.count:
                                          notifier.incrementCount(item);
                                        case GoalType.timer:
                                          _showTimerSheet(context, item);
                                      }
                                    },
                                  ),
                                );
                              },
                              childCount: items.length,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
          if (_showCelebration)
            Positioned.fill(
              child: GritCelebrationOverlay(
                onDismiss: () =>
                    setState(() => _showCelebration = false),
              ),
            ),
        ],
      ),
    );
  }
}

class _TimerSheet extends StatefulWidget {
  final TodayHabitItem item;
  final WidgetRef ref;

  const _TimerSheet({required this.item, required this.ref});

  @override
  State<_TimerSheet> createState() => _TimerSheetState();
}

class _TimerSheetState extends State<_TimerSheet> {
  late final int _targetSeconds;
  int _elapsed = 0;
  bool _running = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _targetSeconds = widget.item.habit.targetDurationSeconds ?? 1200;
    _elapsed = widget.item.log?.durationSeconds ?? 0;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      if (_running) {
        _timer?.cancel();
        _running = false;
      } else {
        _running = true;
        _timer = Timer.periodic(const Duration(seconds: 1), (_) {
          setState(() {
            _elapsed++;
            if (_elapsed >= _targetSeconds) {
              _timer?.cancel();
              _running = false;
            }
          });
        });
      }
    });
  }

  void _save() {
    _timer?.cancel();
    widget.ref
        .read(todayActionsProvider.notifier)
        .completeWithDuration(widget.item, _elapsed);
    Navigator.of(context).pop();
  }

  String _format(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final pct = (_elapsed / _targetSeconds).clamp(0.0, 1.0);
    final isDone = _elapsed >= _targetSeconds;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.colors.outlineVariant),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: context.colors.outlineVariant,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Text(
            widget.item.habit.name,
            style: GoogleFonts.manrope(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: context.colors.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Target: ${_format(_targetSeconds)}',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 28),
          Text(
            _format(_elapsed),
            style: GoogleFonts.manrope(
              fontSize: 56,
              fontWeight: FontWeight.w800,
              color: isDone
                  ? const Color(0xFF059669)
                  : context.colors.onSurface,
            ),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: pct,
              minHeight: 8,
              backgroundColor: context.colors.surfaceVariant,
              valueColor: AlwaysStoppedAnimation(
                isDone ? const Color(0xFF059669) : GritColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 28),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: isDone ? null : _toggle,
                  child: Container(
                    height: 52,
                    decoration: BoxDecoration(
                      color: isDone
                          ? context.colors.surfaceVariant
                          : GritColors.primary,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: Icon(
                        _running ? Icons.pause : Icons.play_arrow,
                        color: isDone
                            ? context.colors.onSurfaceVariant
                            : GritColors.onPrimary,
                        size: 28,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: _elapsed > 0 ? _save : null,
                  child: Container(
                    height: 52,
                    decoration: BoxDecoration(
                      color: _elapsed > 0
                          ? (isDone
                              ? const Color(0xFF059669)
                              : GritColors.primary)
                          : context.colors.surfaceVariant,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: Text(
                        isDone ? 'Complete!' : 'Save Progress',
                        style: GoogleFonts.manrope(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: _elapsed > 0
                              ? GritColors.onPrimary
                              : context.colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
