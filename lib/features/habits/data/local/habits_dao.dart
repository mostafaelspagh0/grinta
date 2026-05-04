import 'package:drift/drift.dart';
import 'app_database.dart';
import 'tables.dart';

part 'habits_dao.g.dart';

@DriftAccessor(tables: [Habits])
class HabitsDao extends DatabaseAccessor<AppDatabase> with _$HabitsDaoMixin {
  HabitsDao(super.db);

  Future<List<Habit>> getAllActive() =>
      (select(habits)
        ..where((h) => h.isActive.equals(true) & h.deletedAt.isNull()))
          .get();

  Stream<List<Habit>> watchAllActive() =>
      (select(habits)
        ..where((h) => h.isActive.equals(true) & h.deletedAt.isNull())
        ..orderBy([(h) => OrderingTerm.asc(h.createdAt)]))
          .watch();

  Future<Habit?> getById(String id) =>
      (select(habits)..where((h) => h.id.equals(id))).getSingleOrNull();

  Future<String> insertHabit(HabitsCompanion entry) async {
    await into(habits).insert(entry);
    return entry.id.value;
  }

  Future<bool> updateHabit(HabitsCompanion entry) =>
      update(habits).replace(entry);

  Future<int> softDelete(String id, DateTime now) =>
      (update(habits)..where((h) => h.id.equals(id))).write(
        HabitsCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          syncStatus: const Value('pending'),
        ),
      );
}
