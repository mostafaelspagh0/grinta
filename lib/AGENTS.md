<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-04-27 | Updated: 2026-04-27 -->

# lib/

## Purpose
All application Dart source code. Organized into `app/` (routing, theme, shell), `core/` (pure utilities), `features/` (feature slices in clean architecture), `shared/` (cross-feature providers and services), and `src/` (Widgetbook design system — models, theme tokens, reusable widgets).

## Key Files
| File | Description |
|------|-------------|
| `main.dart` | Async entry point; initializes LocalNotificationService and runs ProviderScope with notificationServiceProvider override |
| `widgetbook.dart` | Widgetbook 3.22.0 component catalog entry point (separate from app) |

## Subdirectories
| Directory | Purpose |
|-----------|---------|
| `app/` | App shell: MaterialApp.router, GoRouter config, ShellScaffold, GritTheme (see `app/AGENTS.md`) |
| `core/` | Pure Dart utilities with no Flutter dependency (see `core/AGENTS.md`) |
| `features/` | Feature slices: achievements, analytics, auth, habits, onboarding, settings, sync (see each feature's AGENTS.md) |
| `shared/` | Cross-feature Riverpod providers and service abstractions (see `shared/AGENTS.md`) |
| `src/` | Design system: presentation models, GritColors, GritIcons, reusable widgets (see `src/AGENTS.md`) |

## For AI Agents

### Working In This Directory
- `main.dart` must stay async; notification initialization happens before `runApp`
- Do not add business logic to `main.dart` — keep it to initialization only
- `widgetbook.dart` is a dev tool; changes there don't affect the app

### Common Patterns
- Feature code lives in `features/<feature_name>/data|domain|presentation/`
- Shared infrastructure (DB, notifications, theme) lives in `shared/`
- Presentation-layer models (for Widgetbook widgets) live in `src/models/`

<!-- MANUAL: -->
