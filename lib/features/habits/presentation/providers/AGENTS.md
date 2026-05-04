<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-04-27 | Updated: 2026-04-27 -->

# lib/features/habits/presentation/providers/

## Purpose
All Riverpod providers for the habits feature. Three files covering repository DI, today's habit state, and the add/edit form.

## Key Files
| File | Description |
|------|-------------|
| `habit_providers.dart` | Repository providers (habitRepositoryProvider, habitLogRepositoryProvider, reminderRepositoryProvider, analyticsRepositoryProvider); `activeHabitsProvider` StreamProvider; `habitByIdProvider` FutureProvider.family; `currentStreakProvider`, `bestStreakProvider`, `habitHeatmapProvider` FutureProvider.family |
| `today_providers.dart` | `TodayHabitItem` (habit + log + streak); `todayHabitsProvider` StreamProvider using `habitRepo.watchActiveHabits().asyncMap`; `todayCompletionRateProvider`; `TodayActionsNotifier` with completeHabit, uncompleteHabit, incrementCount, completeWithDuration |
| `habit_form_providers.dart` | `HabitFormState` + `HabitFormNotifier` (Notifier); `habitFormProvider`; all field setters + `loadHabit(HabitEntity)` + `save(WidgetRef, {existingId})` |

## For AI Agents

### Working In This Directory
- `todayHabitsProvider` uses `habitRepo.watchActiveHabits().asyncMap(...)` — NOT `provider.stream` (deprecated in Riverpod 3)
- `habitHeatmapProvider(habitId)` returns 84 `double` intensities (1.0=done, 0.0=not) for the last 12 weeks
- `TodayActionsNotifier.completeWithDuration(item, seconds)` sets `LogStatus.partial` if elapsed < target, `completed` if ≥ target
- `HabitFormNotifier.save()` calls `invalidate(activeHabitsProvider)` after create/update

### Common Patterns
```dart
// Watch today habits
final items = ref.watch(todayHabitsProvider);
// Complete a habit
ref.read(todayActionsProvider.notifier).completeHabit(item);
// Increment count habit
ref.read(todayActionsProvider.notifier).incrementCount(item);
// Complete timer with elapsed seconds
ref.read(todayActionsProvider.notifier).completeWithDuration(item, elapsedSeconds);
```
