<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-04-27 | Updated: 2026-04-27 -->

# lib/features/sync/

## Purpose
Sync feature — placeholder for future cloud synchronization with an ASP.NET Core backend. All sync functionality is currently stubbed. The domain model and provider structure are in place so the backend can be wired in without restructuring.

## Key Files
| File | Description |
|------|-------------|
| `domain/sync_status.dart` | `SyncInfo`, `SyncService` interface, `SyncConnectionStatus` and `SyncState` enums |
| `data/stub_sync_service.dart` | `StubSyncService` — all methods are no-ops; TODO(backend) markers throughout |
| `presentation/providers/sync_providers.dart` | Riverpod providers for sync state (currently returns stub values) |
| `presentation/screens/sync_screen.dart` | 4-step D2D sync UI (Start → Code → Transfer → Success); navigated to via `/sync` from Settings |

## Subdirectories
| Directory | Purpose |
|-----------|---------|
| `data/` | Stub sync service implementation (see `data/AGENTS.md`) |
| `domain/` | SyncService interface and enums (see `domain/AGENTS.md`) |
| `presentation/` | Providers and sync screen UI (see `presentation/AGENTS.md`) |

## For AI Agents

### Working In This Directory
- Do NOT implement real sync logic until the ASP.NET Core backend is available
- When implementing: replace `StubSyncService` with a real `HttpSyncService` that implements `SyncService`; override `syncServiceProvider` in `main.dart`
- All `HabitEntity`, `HabitLogEntity`, and `ReminderEntity` have `syncStatus` and `deviceId` fields ready for sync

<!-- MANUAL: -->
