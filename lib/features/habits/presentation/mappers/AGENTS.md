<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-04-27 | Updated: 2026-04-27 -->

# lib/features/habits/presentation/mappers/

## Purpose
Mapper functions that translate between domain entities and presentation-layer view models consumed by Riverpod providers and widgets.

## Key Files
| File | Description |
|------|-------------|
| `habit_mapper.dart` | Maps `HabitEntity` ↔ `Habit` (presentation model in `lib/src/models/`) |

## For AI Agents

### Working In This Directory
- Keep mappers as pure functions — no side effects, no async, no provider access
- If a new presentation model is added to `lib/src/models/`, add the corresponding mapper here

<!-- MANUAL: -->
