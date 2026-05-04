<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-04-27 | Updated: 2026-04-27 -->

# lib/features/sync/domain/

## Purpose
Domain layer for the sync feature — defines the `SyncService` interface and associated enums/models used across the presentation and data layers.

## Key Files
| File | Description |
|------|-------------|
| `sync_status.dart` | `SyncInfo` value object, `SyncService` abstract interface, `SyncConnectionStatus` and `SyncState` enums |

## For AI Agents

### Working In This Directory
- Keep this layer free of Flutter and Riverpod imports — pure Dart only
- `SyncService` is the contract both `StubSyncService` and the future `HttpSyncService` must satisfy

<!-- MANUAL: -->
