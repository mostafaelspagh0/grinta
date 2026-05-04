import '../entities/reminder_entity.dart';

abstract interface class ReminderRepository {
  Stream<List<ReminderEntity>> watchRemindersForHabit(String habitId);
  Future<List<ReminderEntity>> getRemindersForHabit(String habitId);
  Future<void> createReminder(ReminderEntity reminder);
  Future<void> updateReminder(ReminderEntity reminder);
  Future<void> deleteRemindersForHabit(String habitId);
}
