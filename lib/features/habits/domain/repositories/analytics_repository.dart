abstract interface class AnalyticsRepository {
  Future<int> getCurrentStreak(String habitId);
  Future<int> getBestStreak(String habitId);
  Future<double> getWeeklyCompletion(String habitId);
  Future<double> getMonthlyCompletion(String habitId);
  Future<double> getTodayCompletionRate();
}
