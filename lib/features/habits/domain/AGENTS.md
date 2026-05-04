<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-04-27 | Updated: 2026-04-27 -->

# lib/features/habits/domain/

## Purpose
Domain layer — entities, repository interfaces, and value objects. Zero Flutter dependency. This layer defines the contracts that the data layer implements and the presentation layer depends on.

## Subdirectories
| Directory | Purpose |
|-----------|---------|
| `entities/` | `HabitEntity`, `HabitLogEntity`, `ReminderEntity` — pure Dart data classes |
| `repositories/` | Abstract repository interfaces: `HabitRepository`, `HabitLogRepository`, `ReminderRepository`, `AnalyticsRepository` |

## For AI Agents

### Working In This Directory
- No `import 'package:flutter/...` or Riverpod imports — domain must be framework-free
- `HabitEntity.isScheduledOn(DateTime)` is the single source of truth for whether a habit runs on a given day
- `FrequencyConfig.toJson()`/`fromJson()` handles serialization for the `frequencyConfigJson` column
- `HabitLogEntity.isCompleted` returns true only for `LogStatus.completed` (not `partial`)
