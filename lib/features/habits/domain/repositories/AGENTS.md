<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-04-27 | Updated: 2026-04-27 -->

# lib/features/habits/domain/repositories/

## Purpose
Abstract repository interfaces that define the data contract between the domain and data layers. Implementations live in `lib/features/habits/data/repositories/`.

## Key Files
| File | Description |
|------|-------------|
| `habit_repository.dart` | CRUD operations for `HabitEntity` |
| `habit_log_repository.dart` | Log check-ins, counts, and timer durations for a given day |
| `analytics_repository.dart` | Streak and heatmap queries aggregated from habit logs |
| `reminder_repository.dart` | Manage scheduled notification reminders per habit |

## For AI Agents

### Working In This Directory
- Pure Dart — no Flutter, Riverpod, or Drift imports allowed
- Return types use `Either<Failure, T>` or `Stream<T>`; keep async signatures consistent with their implementations in `data/repositories/`

<!-- MANUAL: -->
