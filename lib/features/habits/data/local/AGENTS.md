<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-04-27 | Updated: 2026-04-27 -->

# lib/features/habits/data/local/

## Purpose
Drift database definition, table schemas, and DAOs. All SQLite access goes through this layer.

## Key Files
| File | Description |
|------|-------------|
| `tables.dart` | Drift table definitions: `Categories`, `Habits`, `HabitLogs`, `Reminders`, `SyncMetadata` — enums stored as int index |
| `app_database.dart` | `@DriftDatabase` class — registers all tables and DAOs; uses `driftDatabase(name: 'gritflow_db')` |
| `app_database.g.dart` | Generated — do not edit |
| `habits_dao.dart` | `HabitsDao` — watchAllActive, getAllActive, getById, insertHabit, updateHabit, softDelete |
| `habits_dao.g.dart` | Generated |
| `habit_logs_dao.dart` | `HabitLogsDao` — getForDate, watchForHabit, getLogsForDateRange, getAllLogsForHabit, upsertLog, softDelete |
| `habit_logs_dao.g.dart` | Generated |
| `reminders_dao.dart` | `RemindersDao` — watchForHabit, getForHabit, insertReminder, updateReminder, softDeleteByHabit |
| `reminders_dao.g.dart` | Generated |

## For AI Agents

### Working In This Directory
- Regenerate after schema changes: `dart run build_runner build --delete-conflicting-outputs`
- Drift generates `Habit`, `HabitLog`, `Reminder` row types (not `*Data` suffix)
- `tables.dart` has NO `part` directive — generated code goes into `app_database.g.dart`
- `HabitLogsCompanion` uses `Value()` wrapper for all optional fields
- `upsertLog` uses `insertOnConflictUpdate` — idempotent for the same habit+date combination

### Common Patterns
```dart
// Soft delete pattern
await (update(habits)..where((h) => h.id.equals(id))).write(
  HabitsCompanion(deletedAt: Value(now), updatedAt: Value(now), syncStatus: const Value('pending')),
);
// Date range query
l.logDate.isBiggerOrEqualValue(from) & l.logDate.isSmallerThanValue(to)
```
