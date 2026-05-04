<!-- Parent: ../../AGENTS.md -->
<!-- Generated: 2026-04-29 | Updated: 2026-04-29 -->

# ios/GritWidget/

## Purpose
iOS WidgetKit extension — shows today's habit completion progress on the home screen. Reads data from the shared App Group UserDefaults written by `home_widget` from the Flutter side.

## Key Files
| File | Description |
|------|-------------|
| `GritWidget.swift` | `GritWidget` — `StaticConfiguration` with `systemSmall` and `systemMedium` families; `GritWidgetProvider` reads `completed_count`, `total_count`, `date_label` from `group.com.example.grit`; `GritWidgetView` renders dark card with emoji-style progress bar |
| `GritWidgetBundle.swift` | `@main` bundle entry — `GritWidgetBundle: WidgetBundle` exporting `GritWidget` |

## For AI Agents

### Working In This Directory
- App Group ID: `group.com.example.grit` — must match the ID used in `HomeWidget.setAppGroupId()` in `lib/main.dart`
- Data keys match `WidgetUpdateService` in Flutter: `completed_count` (Int), `total_count` (Int), `date_label` (String)
- Colors are hardcoded to the dark theme palette (matches `GritColors.dark`) — widget always renders dark regardless of system theme
- Timeline refresh policy: `.after(30 minutes)` — Flutter triggers immediate refresh via `HomeWidget.updateWidget()` after each habit action

### Manual Xcode Setup Required
1. **File → New → Target → Widget Extension** — name it `GritWidget`, uncheck "Include Configuration Intent"
2. Replace generated files with `GritWidget.swift` and `GritWidgetBundle.swift`
3. Add **App Groups** capability to both `Runner` and `GritWidget` targets with group ID `group.com.example.grit`

<!-- MANUAL: -->
