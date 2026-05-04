<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-04-29 | Updated: 2026-04-29 -->

# lib/features/achievements/

## Purpose
Achievements feature — computes and displays milestone badges based on live habit data. Purely presentational; no database storage. Achievements are derived on-the-fly from `AnalyticsRepository` and `activeHabitsProvider`.

## Subdirectories
| Directory | Purpose |
|-----------|---------|
| `domain/` | `Achievement` value object (see `domain/AGENTS.md`) |
| `presentation/` | Riverpod provider that computes achievements (see `presentation/providers/AGENTS.md`) |

## For AI Agents

### Working In This Directory
- All achievement logic is in `achievementsProvider` — add new milestones there, not in the UI
- Achievements are displayed as a horizontal shelf inside `lib/features/analytics/presentation/screens/analytics_screen.dart`
- No DB migration needed to add new achievements — they compute from existing analytics data

<!-- MANUAL: -->
