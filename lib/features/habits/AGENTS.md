<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-04-27 | Updated: 2026-04-27 -->

# lib/features/habits/

## Purpose
Core habits feature — the largest and most complex feature in GritFlow. Implements full CRUD for habits, daily log tracking, streak calculation, reminder management, and the Today screen experience. Follows clean architecture: domain defines interfaces and entities, data provides SQLite implementations, presentation wires everything to the UI via Riverpod.

## Subdirectories
| Directory | Purpose |
|-----------|---------|
| `data/` | SQLite persistence via Drift — database, DAOs, repository implementations (see `data/AGENTS.md`) |
| `domain/` | Entities, repository interfaces, value objects — no Flutter dependency (see `domain/AGENTS.md`) |
| `presentation/` | Screens, Riverpod providers, HabitMapper (see `presentation/AGENTS.md`) |

## For AI Agents

### GoalType Naming Conflict
Both `lib/src/models/habit.dart` and `lib/features/habits/domain/entities/habit_entity.dart` define a `GoalType` enum. When both are in scope, use import aliases:
```dart
import 'package:grit/src/models/habit.dart' as ui;
import 'package:grit/features/habits/domain/entities/habit_entity.dart' as domain;
// Then: ui.GoalType.check vs domain.GoalType.check
```
`HabitMapper.fromTodayItem()` handles the conversion.

### Working In This Directory
- All habit persistence goes through `HabitRepository` / `HabitLogRepository` — never access DAOs directly from screens
- Soft deletes: `deleteHabit`, `deleteLog` set `deletedAt` and `syncStatus='pending'`; queries filter `WHERE deleted_at IS NULL`
- `deviceId` field on all entities is `'local'` until sync is implemented
