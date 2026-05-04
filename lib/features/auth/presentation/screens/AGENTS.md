<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-04-27 | Updated: 2026-04-27 -->

# lib/features/auth/presentation/screens/

## Purpose
Auth screen — sign in and sign up modes in a single animated widget. No real backend; calling `completeAuth()` on `AuthNotifier` immediately advances the router to `/onboarding/form`.

## Key Files
| File | Description |
|------|-------------|
| `auth_screen.dart` | `AuthScreen` — animated toggle between sign-in ("Welcome back") and sign-up ("Create account") modes; Apple and Google OAuth buttons (CustomPainter icons); calls `authNotifierProvider.completeAuth()` on submit |

## For AI Agents

### Working In This Directory
- Both sign-in and sign-up submit paths call `completeAuth()` — when real auth is wired, replace this with an actual auth call that only calls `completeAuth()` on success
- Apple/Google icon painters are self-contained in this file — do not move them to `lib/src/widgets/` unless they are needed elsewhere

<!-- MANUAL: -->
