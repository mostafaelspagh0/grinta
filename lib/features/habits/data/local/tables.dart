import 'package:drift/drift.dart';

// ── Enums stored as int columns ───────────────────────────────────────────────

enum FrequencyType { daily, specificDays, timesPerWeek }
enum GoalTypeDb { check, count, timer }
enum SyncStatus { pending, synced, syncing, failed }
enum LogStatus { completed, skipped, partial }

// ── Tables ─────────────────────────────────────────────────────────────────────

class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get iconKey => text().withDefault(const Constant('category'))();
  TextColumn get colorValue => text().withDefault(const Constant('emerald'))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  TextColumn get deviceId => text()();
  TextColumn get syncStatus =>
      text().withDefault(const Constant('pending'))();

  @override
  Set<Column> get primaryKey => {id};
}

class Habits extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  TextColumn get categoryId => text().nullable()();
  TextColumn get iconKey =>
      text().withDefault(const Constant('fitness_center'))();
  TextColumn get colorValue =>
      text().withDefault(const Constant('emerald'))();
  IntColumn get frequencyType => integer().withDefault(const Constant(0))(); // FrequencyType index
  TextColumn get frequencyConfigJson =>
      text().withDefault(const Constant('{}'))();
  IntColumn get goalType => integer().withDefault(const Constant(0))(); // GoalTypeDb index
  RealColumn get targetCount => real().nullable()();
  IntColumn get targetDurationSeconds => integer().nullable()();
  BoolColumn get isActive =>
      boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  TextColumn get deviceId => text()();
  TextColumn get syncStatus =>
      text().withDefault(const Constant('pending'))();

  @override
  Set<Column> get primaryKey => {id};
}

class HabitLogs extends Table {
  TextColumn get id => text()();
  TextColumn get habitId => text()();
  DateTimeColumn get logDate => dateTime()();
  IntColumn get status => integer().withDefault(const Constant(0))(); // LogStatus index
  RealColumn get countValue => real().nullable()();
  IntColumn get durationSeconds => integer().nullable()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  TextColumn get deviceId => text()();
  TextColumn get syncStatus =>
      text().withDefault(const Constant('pending'))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {habitId, logDate},
  ];
}

class Reminders extends Table {
  TextColumn get id => text()();
  TextColumn get habitId => text()();
  IntColumn get hour => integer()();
  IntColumn get minute => integer()();
  TextColumn get daysOfWeekJson =>
      text().withDefault(const Constant('[1,2,3,4,5,6,7]'))();
  BoolColumn get isEnabled =>
      boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  TextColumn get deviceId => text()();
  TextColumn get syncStatus =>
      text().withDefault(const Constant('pending'))();

  @override
  Set<Column> get primaryKey => {id};
}

class SyncMetadata extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {key};
}
