import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grit/features/achievements/domain/achievement.dart';
import 'package:grit/features/habits/presentation/providers/habit_providers.dart';

final achievementsProvider = FutureProvider<List<Achievement>>((ref) async {
  final habits = await ref.watch(activeHabitsProvider.future);
  final analyticsRepo = ref.read(analyticsRepositoryProvider);

  final firstHabit = Achievement(
    id: 'first_habit',
    title: 'First Step',
    description: 'Create your first habit',
    emoji: '🌱',
    unlocked: habits.isNotEmpty,
    progress: habits.isNotEmpty ? 1.0 : 0.0,
    progressLabel: habits.isNotEmpty ? 'Done!' : '0/1',
  );

  final habitCollector = Achievement(
    id: 'habit_collector',
    title: 'Habit Collector',
    description: 'Build 5 active habits',
    emoji: '📚',
    unlocked: habits.length >= 5,
    progress: (habits.length / 5).clamp(0.0, 1.0),
    progressLabel: '${habits.length}/5',
  );

  if (habits.isEmpty) {
    return _sorted([
      firstHabit,
      habitCollector,
      _locked('hot_streak', 'Hot Streak', '7-day streak on any habit', '🔥', '0/7'),
      _locked('month_strong', 'Month Strong', '30-day streak on any habit', '💪', '0/30'),
      _locked('perfect_week', 'Perfect Week', '100% completion in a week', '⚡', '0%'),
      _locked('consistent', 'Consistent', '80% monthly rate on any habit', '🎯', '0%'),
    ]);
  }

  final bestStreaks = await Future.wait(habits.map((h) => analyticsRepo.getBestStreak(h.id)));
  final weeklyRates = await Future.wait(habits.map((h) => analyticsRepo.getWeeklyCompletion(h.id)));
  final monthlyRates = await Future.wait(habits.map((h) => analyticsRepo.getMonthlyCompletion(h.id)));

  final maxBest = bestStreaks.reduce(max);
  final maxWeekly = weeklyRates.reduce(max);
  final maxMonthly = monthlyRates.reduce(max);

  return _sorted([
    firstHabit,
    habitCollector,
    Achievement(
      id: 'hot_streak',
      title: 'Hot Streak',
      description: '7-day streak on any habit',
      emoji: '🔥',
      unlocked: maxBest >= 7,
      progress: (maxBest / 7).clamp(0.0, 1.0),
      progressLabel: '$maxBest/7',
    ),
    Achievement(
      id: 'month_strong',
      title: 'Month Strong',
      description: '30-day streak on any habit',
      emoji: '💪',
      unlocked: maxBest >= 30,
      progress: (maxBest / 30).clamp(0.0, 1.0),
      progressLabel: '$maxBest/30',
    ),
    Achievement(
      id: 'perfect_week',
      title: 'Perfect Week',
      description: '100% completion in a week',
      emoji: '⚡',
      unlocked: maxWeekly >= 1.0,
      progress: maxWeekly,
      progressLabel: '${(maxWeekly * 100).round()}%',
    ),
    Achievement(
      id: 'consistent',
      title: 'Consistent',
      description: '80% monthly rate on any habit',
      emoji: '🎯',
      unlocked: maxMonthly >= 0.8,
      progress: (maxMonthly / 0.8).clamp(0.0, 1.0),
      progressLabel: '${(maxMonthly * 100).round()}%',
    ),
  ]);
});

Achievement _locked(String id, String title, String desc, String emoji, String label) =>
    Achievement(id: id, title: title, description: desc, emoji: emoji, unlocked: false, progress: 0.0, progressLabel: label);

List<Achievement> _sorted(List<Achievement> list) {
  final unlocked = list.where((a) => a.unlocked).toList();
  final locked = list.where((a) => !a.unlocked).toList();
  return [...unlocked, ...locked];
}
