<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-04-27 | Updated: 2026-04-27 -->

# lib/features/sync/presentation/screens/

## Purpose
The Device-to-Device sync UI — a 4-step flow presented as an `AnimatedSwitcher` within a single `StatefulWidget`. Navigated to via `/sync` from the Settings screen.

## Key Files
| File | Description |
|------|-------------|
| `sync_screen.dart` | `SyncScreen` — Step 0 (Start: option cards + how-it-works), Step 1 (Code: 6-digit boxes + QR + expiry warning), Step 2 (Transfer: phone illustrations + progress bar + item list), Step 3 (Success: check circle + 2×2 stat grid + Done button); `dart:async` Timer auto-advances steps 1→2→3; `AnimationController` drives pulsing dot |

## For AI Agents

### Working In This Directory
- Steps 1→2→3 auto-advance via `Timer` — this is intentional UI scaffolding for demo; replace with real transfer events when the backend is wired
- The sync flow is purely presentational; it does not call any `SyncService` methods yet
- Accessed from `lib/features/settings/presentation/screens/settings_screen.dart` via `context.push('/sync')`

<!-- MANUAL: -->
