<!-- Generated: 2026-04-27 | Updated: 2026-04-27 -->

# GritFlow

## Purpose
Offline-first Flutter habit-tracking app. Users create habits with check-in, count, or timer goals; track daily completion on the Today screen; view streaks and heatmaps in Analytics; and manage habit schedules. No backend yet — all data lives in a local SQLite database via Drift. Sync and notifications stubs are in place for future activation.

## Key Files
| File | Description |
|------|-------------|
| `pubspec.yaml` | Dependencies: flutter_riverpod, go_router, drift, drift_flutter, google_fonts, flutter_local_notifications, timezone, uuid |
| `analysis_options.yaml` | Lint rules (flutter_lints) |
| `lib/main.dart` | Entry point — initializes LocalNotificationService, overrides notificationServiceProvider, runs ProviderScope(GritApp) |

## Subdirectories
| Directory | Purpose |
|-----------|---------|
| `lib/` | All application Dart code (see `lib/AGENTS.md`) |
| `test/` | Unit tests — streak calculator and edge cases (see `test/AGENTS.md`) |
| `android/` | Android platform configuration and manifest |
| `ios/` | iOS platform configuration, Info.plist, entitlements |
| `macos/` | macOS platform configuration |

## For AI Agents

### Working In This Directory
- Never modify `pubspec.lock` directly — run `flutter pub get` after changing `pubspec.yaml`
- Run `flutter analyze lib/` after any change — zero issues required before finishing
- Run `flutter test test/` to verify unit tests — all must pass
- Drift-generated files (`*.g.dart`) are auto-generated; regenerate with `dart run build_runner build --delete-conflicting-outputs`
- The widgetbook entry point is `lib/widgetbook.dart` — separate from the app entry point `lib/main.dart`

### Testing Requirements
- `flutter test test/` — 21 unit tests must pass
- `flutter analyze lib/` — 0 issues

### Common Patterns
- All adaptive colors accessed via `context.colors.<token>` (GritColors ThemeExtension)
- Static semantic colors (`primary`, `onPrimary`, `error`, `streakOrange`) accessed as `GritColors.<token>`
- State management: Riverpod providers in `lib/features/*/presentation/providers/`
- Navigation: GoRouter with ShellRoute for tab shell, nested routes for detail screens

## Dependencies

### External
- `flutter_riverpod ^2.6.1` — state management
- `go_router ^14.8.1` — declarative navigation
- `drift ^2.22.1` + `drift_flutter ^0.2.4` — SQLite ORM
- `google_fonts ^6.2.1` — Manrope (headings) + Inter (body)
- `flutter_local_notifications ^17.2.4` — habit reminder scheduling
- `timezone ^0.9.4` — timezone-aware notification scheduling
- `uuid ^4.5.1` — UUID generation for entity IDs
- `home_widget ^0.6.0` — Flutter ↔ native home screen widget bridge (iOS WidgetKit + Android AppWidget)

<!-- MANUAL: -->
