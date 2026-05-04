import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/habit_entity.dart';
import '../../domain/repositories/habit_repository.dart';
import '../local/app_database.dart' as db_lib;

typedef _DbHabit = db_lib.Habit;

class HabitRepositoryImpl implements HabitRepository {
  final db_lib.AppDatabase _db;
  static const _uuid = Uuid();

  HabitRepositoryImpl(this._db);

  @override
  Stream<List<HabitEntity>> watchActiveHabits() =>
      _db.habitsDao.watchAllActive().map((rows) => rows.map(_toEntity).toList());

  @override
  Future<List<HabitEntity>> getActiveHabits() async {
    final rows = await _db.habitsDao.getAllActive();
    return rows.map(_toEntity).toList();
  }

  @override
  Future<HabitEntity?> getHabitById(String id) async {
    final row = await _db.habitsDao.getById(id);
    return row == null ? null : _toEntity(row);
  }

  @override
  Future<String> createHabit(HabitEntity habit) {
    final id = habit.id.isEmpty ? _uuid.v4() : habit.id;
    final now = DateTime.now();
    return _db.habitsDao.insertHabit(
      db_lib.HabitsCompanion.insert(
        id: id,
        name: habit.name,
        description: Value(habit.description),
        categoryId: Value(habit.categoryId),
        iconKey: Value(habit.iconKey),
        colorValue: Value(habit.colorValue),
        frequencyType: Value(habit.frequencyType.index),
        frequencyConfigJson: Value(habit.frequencyConfig.toJson()),
        goalType: Value(habit.goalType.index),
        targetCount: Value(habit.targetCount),
        targetDurationSeconds: Value(habit.targetDurationSeconds),
        isActive: const Value(true),
        createdAt: now,
        updatedAt: now,
        deviceId: habit.deviceId,
        syncStatus: const Value('pending'),
      ),
    );
  }

  @override
  Future<void> updateHabit(HabitEntity habit) async {
    final now = DateTime.now();
    await _db.habitsDao.updateHabit(
      db_lib.HabitsCompanion(
        id: Value(habit.id),
        name: Value(habit.name),
        description: Value(habit.description),
        categoryId: Value(habit.categoryId),
        iconKey: Value(habit.iconKey),
        colorValue: Value(habit.colorValue),
        frequencyType: Value(habit.frequencyType.index),
        frequencyConfigJson: Value(habit.frequencyConfig.toJson()),
        goalType: Value(habit.goalType.index),
        targetCount: Value(habit.targetCount),
        targetDurationSeconds: Value(habit.targetDurationSeconds),
        isActive: Value(habit.isActive),
        updatedAt: Value(now),
        syncStatus: const Value('pending'),
      ),
    );
  }

  @override
  Future<void> deleteHabit(String id) async {
    await _db.habitsDao.softDelete(id, DateTime.now());
  }

  static HabitEntity _toEntity(_DbHabit row) => HabitEntity(
    id: row.id,
    name: row.name,
    description: row.description,
    categoryId: row.categoryId,
    iconKey: row.iconKey,
    colorValue: row.colorValue,
    frequencyType: FrequencyType.values[row.frequencyType.clamp(0, FrequencyType.values.length - 1)],
    frequencyConfig: FrequencyConfig.fromJson(row.frequencyConfigJson),
    goalType: GoalType.values[row.goalType.clamp(0, GoalType.values.length - 1)],
    targetCount: row.targetCount,
    targetDurationSeconds: row.targetDurationSeconds,
    isActive: row.isActive,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
    deletedAt: row.deletedAt,
    deviceId: row.deviceId,
    syncStatus: SyncStatus.values.firstWhere(
      (s) => s.name == row.syncStatus,
      orElse: () => SyncStatus.pending,
    ),
  );
}
