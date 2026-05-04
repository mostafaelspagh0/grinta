import 'package:drift/drift.dart';
import 'app_database.dart';
import 'tables.dart';

part 'reminders_dao.g.dart';

@DriftAccessor(tables: [Reminders])
class RemindersDao extends DatabaseAccessor<AppDatabase>
    with _$RemindersDaoMixin {
  RemindersDao(super.db);

  Stream<List<Reminder>> watchForHabit(String habitId) =>
      (select(reminders)
            ..where(
              (r) => r.habitId.equals(habitId) & r.deletedAt.isNull(),
            ))
          .watch();

  Future<List<Reminder>> getForHabit(String habitId) =>
      (select(reminders)
            ..where(
              (r) => r.habitId.equals(habitId) & r.deletedAt.isNull(),
            ))
          .get();

  Future<void> insertReminder(RemindersCompanion entry) =>
      into(reminders).insert(entry);

  Future<int> updateReminder(RemindersCompanion entry) =>
      (update(reminders)..where((r) => r.id.equals(entry.id.value)))
          .write(entry);

  Future<int> softDeleteByHabit(String habitId, DateTime now) =>
      (update(reminders)..where((r) => r.habitId.equals(habitId))).write(
        RemindersCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          syncStatus: const Value('pending'),
        ),
      );
}
