<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-04-27 | Updated: 2026-04-27 -->

# lib/features/habits/presentation/screens/

## Purpose
All habit feature screens. Each is a ConsumerWidget (or ConsumerStatefulWidget) that watches Riverpod providers and uses `context.colors.*` for adaptive theming.

## Key Files
| File | Screen | Notes |
|------|--------|-------|
| `today_screen.dart` | `TodayScreen` | Greeting + date header; GritDailyProgressCard; GritWeekStrip; GritHabitRow list via todayHabitsProvider; GritEmptyState when empty; GritFab; timer habits open `_TimerSheet` bottom sheet |
| `habits_screen.dart` | `HabitsScreen` | Lists all active habits via activeHabitsProvider; `_HabitCard` with edit/delete; soft delete via habitRepositoryProvider |
| `add_habit_screen.dart` | `AddHabitScreen` | ConsumerStatefulWidget; habitId==null → create, non-null → edit; loads existing habit in initState post-frame; form: name, icon picker, color swatches, frequency, goal type; saves via habitFormProvider.notifier.save(); schedules reminders via notificationServiceProvider |
| `habit_detail_screen.dart` | `HabitDetailScreen` | Watches habitByIdProvider(habitId); streak stat cards from currentStreakProvider/bestStreakProvider; FutureBuilder for weekly completion; GritHeatmapGrid from habitHeatmapProvider(habitId); goal/frequency details |

## For AI Agents

### Working In This Directory
- `today_screen.dart` uses `HabitMapper.fromTodayItem(item)` to convert `TodayHabitItem` → `ui.Habit` for `GritHabitRow`
- Timer habit `onAction` opens `_TimerSheet` bottom sheet (not inline) — sheet calls `completeWithDuration`
- `add_habit_screen.dart` must call `ref.read(habitFormProvider.notifier).save(ref, existingId: widget.habitId)` — NOT the repository directly
- Navigation: `context.push('/habits/add')` for add, `context.push('/habits/$id/edit')` for edit, `context.push('/habits/$id')` for detail, `context.pop()` after save

### Common Patterns
```dart
// Bridge domain item to UI widget
final uiHabit = HabitMapper.fromTodayItem(item);
GritHabitRow(habit: uiHabit, onTap: ..., onAction: ...)

// Navigate to detail
context.push('/habits/${habit.id}')

// Save form
await ref.read(habitFormProvider.notifier).save(ref, existingId: widget.habitId);
context.pop();
```
