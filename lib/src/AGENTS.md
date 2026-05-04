<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-04-27 | Updated: 2026-04-27 -->

# lib/src/

## Purpose
Design system layer: presentation models used by Widgetbook widgets, theme tokens, icon registry, and all reusable GritFlow UI widgets. This is the visual foundation that both the Widgetbook catalog and the production app consume.

## Subdirectories
| Directory | Purpose |
|-----------|---------|
| `models/` | Presentation-layer data models (ui.Habit, GoalType, HabitColorName) used by widgets |
| `theme/` | Color tokens (GritColors ThemeExtension), icon registry, text styles (see `theme/AGENTS.md`) |
| `widgets/` | All reusable GritFlow widgets — GritHabitRow, GritStatCard, GritHeatmapGrid, etc. (see `widgets/AGENTS.md`) |

## For AI Agents

### Working In This Directory
- Widgets must NEVER import from `lib/features/` or `lib/shared/` — they are pure UI components
- Widgets receive data via constructor parameters; all state/provider logic lives in screens
- Color tokens must use `context.colors.<token>` in build methods, not `GritColors.<adaptive_token>` static access
- The `src/models/habit.dart` `GoalType` enum is DISTINCT from the domain `GoalType` in `lib/features/habits/domain/entities/habit_entity.dart` — use import aliases when both are in scope

<!-- MANUAL: -->
