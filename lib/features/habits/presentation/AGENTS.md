<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-04-27 | Updated: 2026-04-27 -->

# lib/features/habits/presentation/

## Purpose
Presentation layer for the habits feature: Riverpod providers, domain→UI model mapper, and all habit screens.

## Subdirectories
| Directory | Purpose |
|-----------|---------|
| `mappers/` | `HabitMapper` — bridges domain `HabitEntity`/`TodayHabitItem` to `ui.Habit` for Widgetbook widgets |
| `providers/` | Riverpod providers: repositories, active habits stream, today habits, form state (see `providers/AGENTS.md`) |
| `screens/` | Today, Habits list, Add/Edit Habit, Habit Detail screens (see `screens/AGENTS.md`) |
