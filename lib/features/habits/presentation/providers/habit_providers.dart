import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/habit_repository_impl.dart';
import '../../data/repositories/habit_log_repository_impl.dart';
import '../../data/repositories/reminder_repository_impl.dart';
import '../../data/repositories/analytics_repository_impl.dart';
import '../../domain/entities/habit_entity.dart';
import '../../domain/repositories/habit_repository.dart';
import '../../domain/repositories/habit_log_repository.dart';
import '../../domain/repositories/reminder_repository.dart';
import '../../domain/repositories/analytics_repository.dart';
import '../../../../shared/providers/database_provider.dart';

final habitRepositoryProvider = Provider<HabitRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return HabitRepositoryImpl(db);
});

final habitLogRepositoryProvider = Provider<HabitLogRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return HabitLogRepositoryImpl(db);
});

final reminderRepositoryProvider = Provider<ReminderRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return ReminderRepositoryImpl(db);
});

final analyticsRepositoryProvider = Provider<AnalyticsRepository>((ref) {
  final habits = ref.watch(habitRepositoryProvider);
  final logs = ref.watch(habitLogRepositoryProvider);
  return AnalyticsRepositoryImpl(habits, logs);
});

final activeHabitsProvider = StreamProvider<List<HabitEntity>>((ref) {
  return ref.watch(habitRepositoryProvider).watchActiveHabits();
});

final habitByIdProvider = FutureProvider.family<HabitEntity?, String>((ref, id) {
  return ref.watch(habitRepositoryProvider).getHabitById(id);
});

final currentStreakProvider = FutureProvider.family<int, String>((ref, habitId) {
  return ref.watch(analyticsRepositoryProvider).getCurrentStreak(habitId);
});

final bestStreakProvider = FutureProvider.family<int, String>((ref, habitId) {
  return ref.watch(analyticsRepositoryProvider).getBestStreak(habitId);
});

/// Number of weeks shown in the activity heatmap.
const int kHeatmapWeeks = 18;
const int kHeatmapDays = kHeatmapWeeks * 7;

/// Returns [kHeatmapDays] daily intensities, oldest first.
/// The window is week-aligned: it ends on the Sunday of the current week so the
/// final column is always a full week with today inside it.
final habitHeatmapProvider = FutureProvider.family<List<double>, String>((ref, habitId) async {
  final logRepo = ref.watch(habitLogRepositoryProvider);
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  // Sunday-of-this-week (weekday: Mon=1..Sun=7)
  final daysAfterToday = 7 - today.weekday;
  final windowEnd = today.add(Duration(days: daysAfterToday + 1)); // exclusive
  final start = windowEnd.subtract(const Duration(days: kHeatmapDays));

  final logs = await logRepo.getLogsForDateRange(habitId, start, windowEnd);
  final completed = <String>{};
  for (final log in logs) {
    if (log.isCompleted) {
      final d = log.logDate;
      completed.add('${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}');
    }
  }
  return List.generate(kHeatmapDays, (i) {
    final d = start.add(Duration(days: i));
    final key = '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    return completed.contains(key) ? 1.0 : 0.0;
  });
});
