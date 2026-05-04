<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-04-27 | Updated: 2026-04-27 -->

# lib/features/sync/presentation/providers/

## Purpose
Riverpod providers that expose sync state to the presentation layer. Currently wraps the stub sync service and returns placeholder values.

## Key Files
| File | Description |
|------|-------------|
| `sync_providers.dart` | `syncServiceProvider` (overridable), `syncInfoProvider` (StreamProvider), and related sync state providers |

## For AI Agents

### Working In This Directory
- `syncServiceProvider` is overridden in `main.dart` with `StubSyncService`; replace that override with `HttpSyncService` when the backend is ready
- Do not add UI logic here — providers should expose raw domain types only

<!-- MANUAL: -->
