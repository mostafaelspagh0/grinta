<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-04-27 | Updated: 2026-04-27 -->

# lib/features/habits/data/repositories/

## Purpose
Repository implementations that translate between Drift row types and domain entities. Each class implements a domain repository interface.

## Key Files
| File | Description |
|------|-------------|
| `habit_repository_impl.dart` | `HabitRepositoryImpl` — maps `Drift.Habit` ↔ `HabitEntity`; uses `FrequencyConfig.fromJson`/`toJson` for JSON serialization |
| `habit_log_repository_impl.dart` | `HabitLogRepositoryImpl` — maps `Drift.HabitLog` ↔ `HabitLogEntity`; `upsertLog` handles id generation via uuid |
| `reminder_repository_impl.dart` | `ReminderRepositoryImpl` — maps `Drift.Reminder` ↔ `ReminderEntity`; serializes `daysOfWeek` as JSON array |
| `analytics_repository_impl.dart` | `AnalyticsRepositoryImpl` — no Drift dependency; computes stats from `HabitRepository` + `HabitLogRepository`; `getTodayCompletionRate` queries real logs |

## For AI Agents

### Working In This Directory
- All `HabitsCompanion.insert` calls must wrap optional fields in `Value()` — e.g. `iconKey: Value(habit.iconKey)`
- `FrequencyType` and `GoalType` enums stored as `.index` (int) in SQLite
- `SyncStatus` stored as `.name` (string) in SQLite
- `daysOfWeekJson` in reminders is a JSON-encoded `List<int>` — wrap in `Value(jsonEncode(...))`
