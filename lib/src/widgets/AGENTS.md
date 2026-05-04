<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-04-27 | Updated: 2026-04-27 -->

# lib/src/widgets/

## Purpose
All reusable GritFlow UI widgets. Each widget is a pure StatelessWidget (or minimal StatefulWidget) that receives all data via constructor and uses `context.colors.*` for adaptive theming. These widgets are showcased in `lib/widgetbook.dart` and consumed by feature screens.

## Key Files

| File | Widget | Constructor |
|------|--------|-------------|
| `grit_habit_row.dart` | `GritHabitRow` | `({required Habit habit, VoidCallback? onTap, VoidCallback? onAction})` — renders check/count/timer variants |
| `grit_daily_progress_card.dart` | `GritDailyProgressCard` | `({required int done, required int total})` — shows today's completion progress |
| `grit_empty_state.dart` | `GritEmptyState` | `({VoidCallback? onAddHabit})` — shown when Today has no scheduled habits |
| `grit_fab.dart` | `GritFab` | `({VoidCallback? onTap})` — primary floating action button |
| `grit_week_strip.dart` | `GritWeekStrip` | `({int todayIndex=0, Set<int> completedIndices=const {}})` — 7-day week view |
| `grit_stat_card.dart` | `GritStatCard` | `({required IconData icon, required Color iconColor, required Color iconBg, required String value, String unit='', required String label})` |
| `grit_heatmap_grid.dart` | `GritHeatmapGrid` | `({required List<double> intensities, Color? color, double cellSize=12, double gap=3})` — 84-cell (12×7) activity heatmap |
| `grit_toggle.dart` | `GritToggle` | `({required bool on, Function(bool)? onChanged})` — custom toggle switch |
| `grit_progress_ring.dart` | `GritProgressRing` | Ring-style progress indicator |
| `grit_card_section.dart` | `GritCardSection` | Titled card container |
| `grit_color_picker.dart` | `GritColorPicker` | Habit color selection widget |
| `grit_goal_type_picker.dart` | `GritGoalTypePicker` | Goal type selector (check/count/timer) |
| `grit_group_header.dart` | `GritGroupHeader` | Section header label |
| `grit_tab_bar.dart` | `GritTabBar` | Custom tab bar component |

## For AI Agents

### Working In This Directory
- All widgets MUST use `context.colors.<token>` for adaptive colors — never hardcode hex values for background/surface/text colors
- `GritHabitRow` uses `ui.Habit` from `lib/src/models/habit.dart` — NOT the domain `HabitEntity`. Use `HabitMapper.fromTodayItem()` to convert
- `GritHeatmapGrid` expects exactly 84 intensity values (12 weeks × 7 days, oldest first)
- Do NOT import Riverpod or GoRouter in widget files — they are pure UI

### Common Patterns
- `HabitTagColor tag = HabitTagColor.fromName(habit.colorValue)` — get color palette from habit
- `tag.bg` (filled), `tag.soft` (tinted background), `tag.text` (text/icon on soft background)
- Remove `const` from widget constructors/containers where `context.colors.*` is used

## Dependencies

### Internal
- `lib/src/theme/grit_colors.dart` — GritColors, HabitTagColor
- `lib/src/theme/grit_icons.dart` — GritIcons.fromName
- `lib/src/models/habit.dart` — ui.Habit (GritHabitRow only)

### External
- `google_fonts ^6.2.1`

<!-- MANUAL: -->
