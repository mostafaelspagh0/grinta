<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-04-27 | Updated: 2026-04-27 -->

# lib/features/habits/data/

## Purpose
Data layer for the habits feature. Provides SQLite persistence via Drift. Contains the database definition, DAOs, and repository implementations that fulfil the domain repository interfaces.

## Subdirectories
| Directory | Purpose |
|-----------|---------|
| `local/` | Drift database, table definitions, and DAOs (see `local/AGENTS.md`) |
| `repositories/` | Repository implementations that map Drift rows ↔ domain entities (see `repositories/AGENTS.md`) |

## For AI Agents

### Working In This Directory
- After modifying `tables.dart` or any DAO, regenerate Drift code: `dart run build_runner build --delete-conflicting-outputs`
- `*.g.dart` files are generated — never edit them manually
- Drift-generated class names: `Habit`, `HabitLog`, `Reminder` (NOT `HabitData`, `HabitLogData`, `ReminderData`)
- All queries filter `deletedAt.isNull()` — soft delete pattern throughout
