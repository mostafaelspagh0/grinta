import 'package:drift/drift.dart';
import 'app_database.dart';
import 'tables.dart';

part 'habit_logs_dao.g.dart';

@DriftAccessor(tables: [HabitLogs])
class HabitLogsDao extends DatabaseAccessor<AppDatabase>
    with _$HabitLogsDaoMixin {
  HabitLogsDao(super.db);

  Future<HabitLog?> getForDate(String habitId, DateTime date) {
    final dayStart = DateTime(date.year, date.month, date.day);
    final dayEnd = dayStart.add(const Duration(days: 1));
    return (select(habitLogs)
          ..where(
            (l) =>
                l.habitId.equals(habitId) &
                l.logDate.isBiggerOrEqualValue(dayStart) &
                l.logDate.isSmallerThanValue(dayEnd) &
                l.deletedAt.isNull(),
          ))
        .getSingleOrNull();
  }

  Stream<List<HabitLog>> watchForHabit(String habitId) =>
      (select(habitLogs)
            ..where(
              (l) => l.habitId.equals(habitId) & l.deletedAt.isNull(),
            )
            ..orderBy([(l) => OrderingTerm.desc(l.logDate)]))
          .watch();

  Future<List<HabitLog>> getLogsForDateRange(
    String habitId,
    DateTime from,
    DateTime to,
  ) => (select(habitLogs)
        ..where(
          (l) =>
              l.habitId.equals(habitId) &
              l.logDate.isBiggerOrEqualValue(from) &
              l.logDate.isSmallerThanValue(to) &
              l.deletedAt.isNull(),
        )
        ..orderBy([(l) => OrderingTerm.desc(l.logDate)]))
      .get();

  Future<List<HabitLog>> getAllLogsForHabit(String habitId) =>
      (select(habitLogs)
            ..where(
              (l) => l.habitId.equals(habitId) & l.deletedAt.isNull(),
            )
            ..orderBy([(l) => OrderingTerm.asc(l.logDate)]))
          .get();

  Future<void> upsertLog(HabitLogsCompanion entry) async {
    await into(habitLogs).insert(
      entry,
      onConflict: DoUpdate(
        (_) => entry,
        target: [habitLogs.habitId, habitLogs.logDate],
      ),
    );
  }

  Future<int> softDelete(String id, DateTime now) =>
      (update(habitLogs)..where((l) => l.id.equals(id))).write(
        HabitLogsCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          syncStatus: const Value('pending'),
        ),
      );
}
