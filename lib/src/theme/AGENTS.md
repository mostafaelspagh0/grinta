<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-04-27 | Updated: 2026-04-27 -->

# lib/src/theme/

## Purpose
All visual design tokens for GritFlow. GritColors is a Flutter ThemeExtension providing adaptive light/dark color sets. GritIcons maps string keys to Material icon data. GritTextStyles provides named text style presets.

## Key Files
| File | Description |
|------|-------------|
| `grit_colors.dart` | `GritColors` ThemeExtension with `light` and `dark` const instances; `GritColorsX` BuildContext extension (`context.colors`); `HabitTagColor` accent palettes (10 colors, not adaptive) |
| `grit_icons.dart` | `GritIcons.fromName(String)` — maps icon key strings (e.g. `'fitness_center'`) to `IconData`; used by habit icon picker and GritHabitRow |
| `grit_text_styles.dart` | Named TextStyle presets using Manrope/Inter; uses `GritColors.light.*` since static getters have no BuildContext |

## For AI Agents

### Working In This Directory

**Color token access rules:**
- In `build(BuildContext context)` methods: `context.colors.bg`, `context.colors.surface`, `context.colors.onSurface`, etc.
- Static/const contexts (ThemeData, static getters): `GritColors.light.bg`, `GritColors.dark.bg`
- Semantic tokens always static: `GritColors.primary`, `GritColors.onPrimary`, `GritColors.error`, `GritColors.streakOrange`

**Adaptive token list** (instance properties on GritColors):
`bg`, `surface`, `surfaceVariant`, `surfaceContainer`, `surfaceContainerLow`, `surfaceContainerHigh`, `outlineVariant`, `outline`, `onBg`, `onSurface`, `onSurfaceVariant`

**Adding a new icon**: add an entry to `GritIcons.fromName` switch statement AND to the icon picker in `add_habit_screen.dart`.

**Adding a new habit color**: add a `HabitTagColor` const to `grit_colors.dart`, update `HabitTagColor.fromName`, update `HabitMapper._mapColor`, and add a swatch to the color picker in `add_habit_screen.dart`.

### Common Patterns
- `HabitTagColor` is used in `GritHabitRow` to color icon boxes, progress bars, and action buttons based on habit color
- `HabitTagColor.fromName(habit.colorValue)` is the bridge from domain string → color palette

## Dependencies

### External
- `google_fonts ^6.2.1` — Manrope + Inter

<!-- MANUAL: -->
