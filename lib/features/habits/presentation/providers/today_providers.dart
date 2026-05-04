import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/habit_entity.dart';
import '../../domain/entities/habit_log_entity.dart';
import '../../../../core/utils/streak_calculator.dart';
import 'habit_providers.dart';

class TodayHabitItem {
  final HabitEntity habit;
  final HabitLogEntity? log;
  final int streak;

  const TodayHabitItem({
    required this.habit,
    this.log,
    this.streak = 0,
  });

  bool get isCompleted {
    if (log == null) return false;
    return log!.isCompleted;
  }

  double get progress {
    if (log == null) return 0.0;
    final l = log!;
    if (habit.goalType == GoalType.check) return isCompleted ? 1.0 : 0.0;
    if (habit.goalType == GoalType.count &&
        habit.targetCount != null &&
        habit.targetCount! > 0) {
      return ((l.countValue ?? 0) / habit.targetCount!).clamp(0.0, 1.0);
    }
    if (habit.goalType == GoalType.timer &&
        habit.targetDurationSeconds != null &&
        habit.targetDurationSeconds! > 0) {
      return ((l.durationSeconds ?? 0) / habit.targetDurationSeconds!)
          .clamp(0.0, 1.0);
    }
    return 0.0;
  }
}

// Uses the repository stream directly to avoid deprecated provider.stream API.
final todayHabitsProvider = StreamProvider<List<TodayHabitItem>>((ref) {
  final habitRepo = ref.watch(habitRepositoryProvider);
  final logRepo = ref.watch(habitLogRepositoryProvider);

  return habitRepo.watchActiveHabits().asyncMap((habits) async {
    final today = DateTime.now();
    final scheduled =
        habits.where((h) => h.isScheduledOn(today)).toList();

    final items = <TodayHabitItem>[];
    for (final habit in scheduled) {
      final log = await logRepo.getLogForDate(habit.id, today);
      final allLogs = await logRepo.getAllLogsForHabit(habit.id);
      final completedDates = allLogs
          .where((l) => l.isCompleted)
          .map((l) => l.logDate)
          .toList();
      final streak = calculateCurrentStreak(completedDates, today);
      items.add(TodayHabitItem(habit: habit, log: log, streak: streak));
    }
    return items;
  });
});

final todayCompletionRateProvider = Provider<double>((ref) {
  final todayAsync = ref.watch(todayHabitsProvider);
  return todayAsync.when(
    data: (items) {
      if (items.isEmpty) return 0.0;
      final done = items.where((i) => i.isCompleted).length;
      return done / items.length;
    },
    loading: () => 0.0,
    error: (e, s) => 0.0,
  );
});

class TodayActionsNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> completeHabit(TodayHabitItem item) async {
    final logRepo = ref.read(habitLogRepositoryProvider);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final existingLog = item.log;
    final newLog = HabitLogEntity(
      id: existingLog?.id ?? '',
      habitId: item.habit.id,
      logDate: today,
      status: LogStatus.completed,
      createdAt: existingLog?.createdAt ?? now,
      updatedAt: now,
      deviceId: item.habit.deviceId,
    );
    await logRepo.upsertLog(newLog);
    ref.invalidate(todayHabitsProvider);
  }

  Future<void> uncompleteHabit(TodayHabitItem item) async {
    final logRepo = ref.read(habitLogRepositoryProvider);
    if (item.log == null) return;
    final now = DateTime.now();
    final newLog = item.log!.copyWith(
      status: LogStatus.skipped,
      updatedAt: now,
    );
    await logRepo.upsertLog(newLog);
    ref.invalidate(todayHabitsProvider);
  }

  Future<void> incrementCount(TodayHabitItem item) async {
    final logRepo = ref.read(habitLogRepositoryProvider);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final existing = item.log;
    final currentCount = (existing?.countValue ?? 0) + 1;
    final target = item.habit.targetCount ?? 1;
    final isDone = currentCount >= target;
    final newLog = HabitLogEntity(
      id: existing?.id ?? '',
      habitId: item.habit.id,
      logDate: today,
      status: isDone ? LogStatus.completed : LogStatus.partial,
      countValue: currentCount,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
      deviceId: item.habit.deviceId,
    );
    await logRepo.upsertLog(newLog);
    ref.invalidate(todayHabitsProvider);
  }

  Future<void> completeWithDuration(TodayHabitItem item, int durationSeconds) async {
    final logRepo = ref.read(habitLogRepositoryProvider);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final existing = item.log;
    final target = item.habit.targetDurationSeconds ?? 1200;
    final isDone = durationSeconds >= target;
    final newLog = HabitLogEntity(
      id: existing?.id ?? '',
      habitId: item.habit.id,
      logDate: today,
      status: isDone ? LogStatus.completed : LogStatus.partial,
      durationSeconds: durationSeconds,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
      deviceId: item.habit.deviceId,
    );
    await logRepo.upsertLog(newLog);
    ref.invalidate(todayHabitsProvider);
  }
}

final todayActionsProvider =
    AsyncNotifierProvider<TodayActionsNotifier, void>(
  TodayActionsNotifier.new,
);
