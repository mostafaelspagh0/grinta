<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-04-27 | Updated: 2026-04-27 -->

# lib/app/

## Purpose
Application shell: wires together routing, theming, and the persistent tab navigation scaffold. All files here are app-level infrastructure with no business logic.

## Key Files
| File | Description |
|------|-------------|
| `app.dart` | GritApp ConsumerWidget — MaterialApp.router; `ref.listen(todayHabitsProvider, ...)` auto-pushes widget data via `WidgetUpdateService` on every habit change |
| `router.dart` | GoRouter config — ShellRoute for /today, /habits, /analytics, /settings; nested routes for /habits/add, /habits/:id, /habits/:id/edit |
| `shell_scaffold.dart` | ShellScaffold with glassmorphic _GlassTabBar (BackdropFilter); tab active color uses context.colors.onSurface |
| `theme.dart` | GritTheme.light and GritTheme.dark — both register GritColors as a ThemeExtension; Manrope headings, Inter body via GoogleFonts |

## For AI Agents

### Working In This Directory
- Dark mode: `app.dart` watches `themeModeProvider`; theme tokens are in `GritColors.light`/`GritColors.dark` — do NOT hardcode colors in the shell
- To add a new top-level tab: add a `_TabItem` to `shell_scaffold.dart` AND a `GoRoute` inside the `ShellRoute` in `router.dart`
- To add a new full-screen route (no tab bar): add a `GoRoute` outside the `ShellRoute` in `router.dart`
- `GritTheme.dark` must include `extensions: const [GritColors.dark]` — removing this breaks `context.colors` in all widgets

### Common Patterns
- Tab navigation: `context.go(path)` (replaces stack), detail screens: `context.push(path)` (pushes onto stack)
- Glassmorphic nav bar background: `context.colors.surface.withValues(alpha: 0.85)` with `BackdropFilter`

## Dependencies

### Internal
- `lib/src/theme/grit_colors.dart` — GritColors ThemeExtension
- `lib/shared/providers/theme_provider.dart` — themeModeProvider (StateProvider<ThemeMode>)
- All feature screens imported in `router.dart`

### External
- `go_router ^14.8.1`
- `google_fonts ^6.2.1`

<!-- MANUAL: -->
