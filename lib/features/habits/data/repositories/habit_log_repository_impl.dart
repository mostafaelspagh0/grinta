import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/habit_log_entity.dart';
import '../../domain/repositories/habit_log_repository.dart';
import '../local/app_database.dart' as db_lib;

class HabitLogRepositoryImpl implements HabitLogRepository {
  final db_lib.AppDatabase _db;
  static const _uuid = Uuid();

  HabitLogRepositoryImpl(this._db);

  @override
  Future<HabitLogEntity?> getLogForDate(String habitId, DateTime date) async {
    final row = await _db.habitLogsDao.getForDate(habitId, date);
    return row == null ? null : _toEntity(row);
  }

  @override
  Stream<List<HabitLogEntity>> watchLogsForHabit(String habitId) =>
      _db.habitLogsDao.watchForHabit(habitId).map((rows) => rows.map(_toEntity).toList());

  @override
  Future<List<HabitLogEntity>> getLogsForDateRange(String habitId, DateTime from, DateTime to) async {
    final rows = await _db.habitLogsDao.getLogsForDateRange(habitId, from, to);
    return rows.map(_toEntity).toList();
  }

  @override
  Future<List<HabitLogEntity>> getAllLogsForHabit(String habitId) async {
    final rows = await _db.habitLogsDao.getAllLogsForHabit(habitId);
    return rows.map(_toEntity).toList();
  }

  @override
  Future<void> upsertLog(HabitLogEntity log) async {
    final now = DateTime.now();
    await _db.habitLogsDao.upsertLog(
      db_lib.HabitLogsCompanion(
        id: Value(log.id.isEmpty ? _uuid.v4() : log.id),
        habitId: Value(log.habitId),
        logDate: Value(DateTime(log.logDate.year, log.logDate.month, log.logDate.day)),
        status: Value(log.status.index),
        countValue: Value(log.countValue),
        durationSeconds: Value(log.durationSeconds),
        note: Value(log.note),
        createdAt: Value(log.createdAt),
        updatedAt: Value(now),
        deviceId: Value(log.deviceId),
        syncStatus: const Value('pending'),
      ),
    );
  }

  @override
  Future<void> deleteLog(String id) async {
    await _db.habitLogsDao.softDelete(id, DateTime.now());
  }

  static HabitLogEntity _toEntity(db_lib.HabitLog row) => HabitLogEntity(
    id: row.id,
    habitId: row.habitId,
    logDate: row.logDate,
    status: LogStatus.values[row.status.clamp(0, LogStatus.values.length - 1)],
    countValue: row.countValue,
    durationSeconds: row.durationSeconds,
    note: row.note,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
    deletedAt: row.deletedAt,
    deviceId: row.deviceId,
    syncStatus: row.syncStatus,
  );
}
