<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-04-27 | Updated: 2026-04-27 -->

# lib/features/settings/

## Purpose
Settings feature — app preferences and info. Currently implements dark mode toggle (live), with notifications toggle, data export/clear, and about section as stubs.

## Key Files
| File | Description |
|------|-------------|
| `presentation/screens/settings_screen.dart` | `SettingsScreen` ConsumerWidget — watches `themeModeProvider` and `GritToggle` for dark mode; stub tiles for notifications, export, clear data, version, feedback, privacy |

## For AI Agents

### Working In This Directory
- Dark mode toggle writes to `themeModeProvider.notifier.state` — no persistence (resets on restart)
- To persist theme preference across app restarts, add `shared_preferences` and load/save in `themeModeProvider`
- Notifications tile is disabled (`onChanged: null`) — wire to `notificationServiceProvider` when notification permission flow is implemented
- `_SettingsSection`, `_SettingsTile`, `_SectionHeader` are private helper widgets in the same file

<!-- MANUAL: -->
