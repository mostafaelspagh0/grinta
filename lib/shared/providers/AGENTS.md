<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-04-27 | Updated: 2026-04-27 -->

# lib/shared/providers/

## Purpose
Cross-feature Riverpod providers that wire together the app's global infrastructure: authentication/onboarding state, database access, notification service, and theme.

## Key Files
| File | Description |
|------|-------------|
| `auth_provider.dart` | `AuthNotifier` (ChangeNotifier) with 4 state flags — `onboardingComplete`, `authComplete`, `onboardingFormComplete`, `tooltipsComplete`; drives GoRouter redirects via `refreshListenable` |
| `database_provider.dart` | `databaseProvider` — lazy singleton `AppDatabase` instance injected into all DAOs |
| `notification_provider.dart` | `notificationServiceProvider` — overridden in `main.dart` with `LocalNotificationService` |
| `theme_provider.dart` | `themeProvider` — persisted `ThemeMode` (light/dark/system) |

## For AI Agents

### Working In This Directory
- `authNotifierProvider` is a `ChangeNotifierProvider` — use `ref.read` (not `ref.watch`) inside `routerProvider` body so GoRouter is created only once
- Adding a new auth/onboarding gate: add a bool flag + getter + `complete*()` method to `AuthNotifier`, then add a redirect branch in `lib/app/router.dart`
- `databaseProvider` is `keepAlive: true` — the Drift database must never be disposed while the app is running

<!-- MANUAL: -->
