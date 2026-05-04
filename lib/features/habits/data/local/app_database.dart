import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'tables.dart';
import 'habits_dao.dart';
import 'habit_logs_dao.dart';
import 'reminders_dao.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [Categories, Habits, HabitLogs, Reminders, SyncMetadata],
  daos: [HabitsDao, HabitLogsDao, RemindersDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'gritflow_db');
  }
}
