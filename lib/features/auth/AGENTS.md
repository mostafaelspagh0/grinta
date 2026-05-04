<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-04-27 | Updated: 2026-04-27 -->

# lib/features/auth/

## Purpose
Authentication feature — sign in / sign up screen shown after the onboarding splash and before the onboarding form. Drives the `authComplete` flag on `AuthNotifier` so the GoRouter redirect chain can advance the user to the next step.

## Subdirectories
| Directory | Purpose |
|-----------|---------|
| `presentation/` | Screens only — no providers or domain layer needed; auth state lives in `lib/shared/providers/auth_provider.dart` |

## For AI Agents

### Working In This Directory
- Auth state (`authComplete`) is owned by `AuthNotifier` in `lib/shared/providers/auth_provider.dart` — do not duplicate state here
- Calling `ref.read(authNotifierProvider).completeAuth()` triggers the GoRouter redirect to `/onboarding/form`
- There is no real auth backend yet; the screen is purely UI

<!-- MANUAL: -->
