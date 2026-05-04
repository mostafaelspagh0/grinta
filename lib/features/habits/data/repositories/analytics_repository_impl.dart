import '../../domain/repositories/analytics_repository.dart';
import '../../domain/repositories/habit_log_repository.dart';
import '../../domain/repositories/habit_repository.dart';
import '../../../../core/utils/streak_calculator.dart';

class AnalyticsRepositoryImpl implements AnalyticsRepository {
  final HabitRepository _habits;
  final HabitLogRepository _logs;

  AnalyticsRepositoryImpl(this._habits, this._logs);

  @override
  Future<int> getCurrentStreak(String habitId) async {
    final logs = await _logs.getAllLogsForHabit(habitId);
    final completedDates = logs.where((l) => l.isCompleted).map((l) => l.logDate).toList();
    return calculateCurrentStreak(completedDates, DateTime.now());
  }

  @override
  Future<int> getBestStreak(String habitId) async {
    final logs = await _logs.getAllLogsForHabit(habitId);
    final completedDates = logs.where((l) => l.isCompleted).map((l) => l.logDate).toList();
    return calculateBestStreak(completedDates);
  }

  @override
  Future<double> getWeeklyCompletion(String habitId) async {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final logs = await _logs.getLogsForDateRange(habitId, weekStart, now);
    if (logs.isEmpty) return 0.0;
    final completed = logs.where((l) => l.isCompleted).length;
    return completed / 7;
  }

  @override
  Future<double> getMonthlyCompletion(String habitId) async {
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1);
    final logs = await _logs.getLogsForDateRange(habitId, monthStart, now);
    if (logs.isEmpty) return 0.0;
    final completed = logs.where((l) => l.isCompleted).length;
    final daysInMonth = now.difference(monthStart).inDays + 1;
    return completed / daysInMonth;
  }

  @override
  Future<double> getTodayCompletionRate() async {
    final habits = await _habits.getActiveHabits();
    if (habits.isEmpty) return 0.0;
    final today = DateTime.now();
    final scheduled = habits.where((h) => h.isScheduledOn(today)).toList();
    if (scheduled.isEmpty) return 0.0;
    int completed = 0;
    for (final habit in scheduled) {
      final log = await _logs.getLogForDate(habit.id, today);
      if (log != null && log.isCompleted) completed++;
    }
    return completed / scheduled.length;
  }
}
