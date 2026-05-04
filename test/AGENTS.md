<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-04-27 | Updated: 2026-04-27 -->

# test/

## Purpose
Unit test suite for GritFlow. Currently covers pure utility functions (streak calculator, completion rate). Widget tests are stubbed — full widget tests require an in-memory Drift database setup which is not yet implemented.

## Key Files
| File | Description |
|------|-------------|
| `widget_test.dart` | Placeholder smoke test (MyApp removed; full widget tests need in-memory DB setup) |

## Subdirectories
| Directory | Purpose |
|-----------|---------|
| `core/` | Tests for `lib/core/utils/` pure functions |
| `features/habits/domain/` | Edge case tests for streak calculation |

## For AI Agents

### Working In This Directory
- Run all tests: `flutter test test/ --reporter compact`
- Expected: 21 tests pass, 0 fail
- Do NOT add widget tests that depend on real Drift database — use an in-memory SQLite setup or mock the repository layer
- Test files mirror the `lib/` directory structure

### Testing Requirements
- All 21 existing tests must remain green after any change
- New utility functions in `lib/core/` must have tests here

### Common Patterns
- Use `DateTime(year, month, day)` for date construction in tests (not `DateTime.now()`) to avoid DST edge cases
- Test streak functions with explicit date ranges that don't cross DST boundaries

<!-- MANUAL: -->
