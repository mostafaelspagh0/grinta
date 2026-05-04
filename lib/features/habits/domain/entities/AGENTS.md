<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-04-27 | Updated: 2026-04-27 -->

# lib/features/habits/domain/entities/

## Purpose
Domain entity classes. Pure Dart — no framework dependencies.

## Key Files
| File | Description |
|------|-------------|
| `habit_entity.dart` | `HabitEntity` with all habit fields; `FrequencyType` enum (daily/specificDays/timesPerWeek); `GoalType` enum (check/count/timer); `FrequencyConfig` value object with `isScheduledOn(DateTime)`; `SyncStatus` enum |
| `habit_log_entity.dart` | `HabitLogEntity` with `LogStatus` enum (completed/skipped/partial); `isCompleted` getter; `copyWith` |
| `reminder_entity.dart` | `ReminderEntity` with hour, minute, daysOfWeek (1=Mon..7=Sun), isEnabled |

## For AI Agents

### Critical: GoalType conflict
The domain `GoalType` here conflicts with `lib/src/models/habit.dart` `GoalType`. Use import aliases when both are needed:
```dart
import 'package:grit/features/habits/domain/entities/habit_entity.dart';         // domain GoalType
import 'package:grit/src/models/habit.dart' as ui;  // ui.GoalType
```

### Common Patterns
- `FrequencyConfig.daily()`, `FrequencyConfig.specificDays([1,2,3,4,5])`, `FrequencyConfig.timesPerWeek(3)` — factory constructors
- `habit.isScheduledOn(today)` — used in Today screen and analytics to filter scheduled habits
