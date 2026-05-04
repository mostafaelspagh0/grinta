<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-04-29 | Updated: 2026-04-29 -->

# lib/features/achievements/domain/

## Purpose
Domain model for the achievements feature — a single pure Dart value object with no Flutter or Riverpod dependencies.

## Key Files
| File | Description |
|------|-------------|
| `achievement.dart` | `Achievement` — id, title, description, emoji, unlocked bool, progress (0–1), progressLabel string |

## For AI Agents

### Working In This Directory
- Keep this file pure Dart — no Flutter, Riverpod, or external package imports
- `progress` (0.0–1.0) drives the progress bar in `_AchievementCard`; `progressLabel` is the human-readable caption below it

<!-- MANUAL: -->
