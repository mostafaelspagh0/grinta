import '../entities/habit_log_entity.dart';

abstract interface class HabitLogRepository {
  Future<HabitLogEntity?> getLogForDate(String habitId, DateTime date);
  Stream<List<HabitLogEntity>> watchLogsForHabit(String habitId);
  Future<List<HabitLogEntity>> getLogsForDateRange(
    String habitId,
    DateTime from,
    DateTime to,
  );
  Future<List<HabitLogEntity>> getAllLogsForHabit(String habitId);
  Future<void> upsertLog(HabitLogEntity log);
  Future<void> deleteLog(String id);
}
