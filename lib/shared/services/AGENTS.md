<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-04-27 | Updated: 2026-04-27 -->

# lib/shared/services/

## Purpose
Concrete service implementations for cross-feature infrastructure. Currently contains the local notification service; future services (crash reporting, analytics SDK wrappers) belong here.

## Key Files
| File | Description |
|------|-------------|
| `notification_service.dart` | `LocalNotificationService` — wraps `flutter_local_notifications`; schedules and cancels habit reminders |
| `widget_update_service.dart` | `WidgetUpdateService.update(items)` — writes `completed_count`, `total_count`, `date_label` to `HomeWidgetPreferences` and calls `HomeWidget.updateWidget()` to refresh iOS/Android home screen widgets; no-op on non-mobile platforms |

## For AI Agents

### Working In This Directory
- `LocalNotificationService` is instantiated in `main.dart` before `runApp` and overrides `notificationServiceProvider`
- Notification scheduling uses `TZDateTime` — always import `package:timezone/timezone.dart` when adding time-aware scheduling

<!-- MANUAL: -->
