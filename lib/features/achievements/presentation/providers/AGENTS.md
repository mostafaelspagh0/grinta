<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-04-29 | Updated: 2026-04-29 -->

# lib/features/achievements/presentation/providers/

## Purpose
Riverpod provider that computes the full list of achievements by querying analytics data for all active habits. Unlocked achievements are sorted before locked ones.

## Key Files
| File | Description |
|------|-------------|
| `achievement_providers.dart` | `achievementsProvider` — `FutureProvider<List<Achievement>>`; computes 6 milestones: First Step, Habit Collector, Hot Streak (7d), Month Strong (30d), Perfect Week (100% weekly), Consistent (80% monthly) |

## For AI Agents

### Working In This Directory
- Import `dart:math` is required for `max()` across streak/rate lists
- To add a new achievement: add an `Achievement(...)` entry inside `achievementsProvider` using existing `analyticsRepo` calls — no new providers needed
- `_sorted()` helper puts unlocked achievements first; preserve this ordering
- The provider returns early with all-locked placeholders when `habits.isEmpty` to avoid unnecessary async work

<!-- MANUAL: -->
