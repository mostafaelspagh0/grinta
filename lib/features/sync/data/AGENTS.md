<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-04-27 | Updated: 2026-04-27 -->

# lib/features/sync/data/

## Purpose
Data layer for the sync feature. Currently holds a stub implementation that satisfies the `SyncService` interface with no-op methods. Real implementation will replace this when the ASP.NET Core backend is ready.

## Key Files
| File | Description |
|------|-------------|
| `stub_sync_service.dart` | `StubSyncService` implements `SyncService`; all methods are no-ops with `TODO(backend)` markers |

## For AI Agents

### Working In This Directory
- Do NOT remove `StubSyncService` — it is wired into `main.dart` as the active implementation
- When the backend is ready: add `HttpSyncService implements SyncService` here and override `syncServiceProvider` in `main.dart`

<!-- MANUAL: -->
