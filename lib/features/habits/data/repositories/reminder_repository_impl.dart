import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/reminder_entity.dart';
import '../../domain/repositories/reminder_repository.dart';
import '../local/app_database.dart' as db_lib;

class ReminderRepositoryImpl implements ReminderRepository {
  final db_lib.AppDatabase _db;
  static const _uuid = Uuid();

  ReminderRepositoryImpl(this._db);

  @override
  Stream<List<ReminderEntity>> watchRemindersForHabit(String habitId) =>
      _db.remindersDao.watchForHabit(habitId).map((rows) => rows.map(_toEntity).toList());

  @override
  Future<List<ReminderEntity>> getRemindersForHabit(String habitId) async {
    final rows = await _db.remindersDao.getForHabit(habitId);
    return rows.map(_toEntity).toList();
  }

  @override
  Future<void> createReminder(ReminderEntity reminder) async {
    final now = DateTime.now();
    await _db.remindersDao.insertReminder(
      db_lib.RemindersCompanion.insert(
        id: reminder.id.isEmpty ? _uuid.v4() : reminder.id,
        habitId: reminder.habitId,
        hour: reminder.hour,
        minute: reminder.minute,
        daysOfWeekJson: Value(jsonEncode(reminder.daysOfWeek)),
        isEnabled: Value(reminder.isEnabled),
        createdAt: now,
        updatedAt: now,
        deviceId: reminder.deviceId,
        syncStatus: const Value('pending'),
      ),
    );
  }

  @override
  Future<void> updateReminder(ReminderEntity reminder) async {
    final now = DateTime.now();
    await _db.remindersDao.updateReminder(
      db_lib.RemindersCompanion(
        id: Value(reminder.id),
        habitId: Value(reminder.habitId),
        hour: Value(reminder.hour),
        minute: Value(reminder.minute),
        daysOfWeekJson: Value(jsonEncode(reminder.daysOfWeek)),
        isEnabled: Value(reminder.isEnabled),
        updatedAt: Value(now),
        syncStatus: const Value('pending'),
      ),
    );
  }

  @override
  Future<void> deleteRemindersForHabit(String habitId) async {
    await _db.remindersDao.softDeleteByHabit(habitId, DateTime.now());
  }

  static ReminderEntity _toEntity(db_lib.Reminder row) {
    List<int> daysOfWeek;
    try {
      final decoded = jsonDecode(row.daysOfWeekJson) as List;
      daysOfWeek = decoded.cast<int>();
    } catch (_) {
      daysOfWeek = [1, 2, 3, 4, 5, 6, 7];
    }
    return ReminderEntity(
      id: row.id,
      habitId: row.habitId,
      hour: row.hour,
      minute: row.minute,
      daysOfWeek: daysOfWeek,
      isEnabled: row.isEnabled,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      deletedAt: row.deletedAt,
      deviceId: row.deviceId,
      syncStatus: row.syncStatus,
    );
  }
}
