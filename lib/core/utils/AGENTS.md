<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-04-27 | Updated: 2026-04-27 -->

# lib/core/utils/

## Purpose
Pure Dart utility functions used across the app. All functions here are stateless and side-effect free.

## Key Files
| File | Description |
|------|-------------|
| `streak_calculator.dart` | `calculateCurrentStreak`, `calculateBestStreak`, `calculateCompletionRate`, `getScheduledDates` — all operate on `List<DateTime>`, DST-safe via calendar arithmetic (`_prevDay` helper) |
| `date_utils.dart` | Additional date helper functions |

## For AI Agents

### Working In This Directory
- DST safety: always use `DateTime(y, m, d-1)` (calendar arithmetic) instead of `subtract(Duration(days: 1))` when stepping through dates. The `_prevDay` helper in `streak_calculator.dart` demonstrates the correct pattern.
- Any new utility function must have tests in `test/core/`

### Testing Requirements
- `flutter test test/core/` — all tests must pass
- Tests live in `test/core/streak_calculator_test.dart` and `test/features/habits/domain/streak_edge_cases_test.dart`

<!-- MANUAL: -->
