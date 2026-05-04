<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-04-27 | Updated: 2026-04-27 -->

# lib/shared/

## Purpose
Cross-feature infrastructure: Riverpod providers for the database, notifications, and theme mode; service abstractions and implementations used across the entire app.

## Subdirectories
| Directory | Purpose |
|-----------|---------|
| `providers/` | Global Riverpod providers: databaseProvider, notificationServiceProvider, themeModeProvider |
| `services/` | Service interface and implementation for push notifications |

## For AI Agents

### Working In This Directory
- `databaseProvider` is the single source of truth for the Drift AppDatabase instance — all repository providers depend on it
- `notificationServiceProvider` is overridden in `main.dart` with a real `LocalNotificationService` instance after initialization
- `themeModeProvider` is a `StateProvider<ThemeMode>` — write to it via `ref.read(themeModeProvider.notifier).state`

<!-- MANUAL: -->
