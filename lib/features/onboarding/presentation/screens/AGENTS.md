<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-04-27 | Updated: 2026-04-27 -->

# lib/features/onboarding/presentation/screens/

## Purpose
The three screens that make up the first-run experience. Each calls a specific `AuthNotifier` method to advance the GoRouter redirect chain.

## Key Files
| File | Description |
|------|-------------|
| `onboarding_screen.dart` | 3-slide animated splash (floating habit cards → heatmap → ring chart); calls `completeOnboarding()` on finish |
| `onboarding_form_screen.dart` | 4-step setup form: Step 0 name+goal, Step 1 habit picker grid, Step 2 schedule (time chips + day toggles), Step 3 permissions (_SwitchPill rows); calls `completeOnboardingForm()` on "Finish setup" |
| `onboarding_tooltips_screen.dart` | 3 coach-mark tips over a non-interactive Today preview; uses `_SpotlightPainter` (Path.combine difference) for highlight cutouts; calls `completeTooltips()` on done/skip |

## For AI Agents

### Working In This Directory
- Coach-mark coordinates in `onboarding_tooltips_screen.dart` use 360×760 design reference space — `_ScaledSpotlight` converts to actual device dimensions via `MediaQuery`
- The `_TodayPreview` widget is intentionally non-interactive (no gesture detection) — it is a visual backdrop only
- Step state in `onboarding_form_screen.dart` is managed by a local `StatefulWidget` with `PageController` — no Riverpod needed

<!-- MANUAL: -->
