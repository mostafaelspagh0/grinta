import '../entities/habit_entity.dart';

abstract interface class HabitRepository {
  Stream<List<HabitEntity>> watchActiveHabits();
  Future<List<HabitEntity>> getActiveHabits();
  Future<HabitEntity?> getHabitById(String id);
  Future<String> createHabit(HabitEntity habit);
  Future<void> updateHabit(HabitEntity habit);
  Future<void> deleteHabit(String id);
}
