<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-04-27 | Updated: 2026-04-27 -->

# lib/features/onboarding/

## Purpose
Onboarding feature covering the full first-run flow: 3-slide animated splash, a 4-step setup form, and a 3-step coach-mark overlay. Each screen calls a specific method on `AuthNotifier` to advance the GoRouter redirect chain.

## Subdirectories
| Directory | Purpose |
|-----------|---------|
| `presentation/` | All three onboarding screens (see `presentation/screens/AGENTS.md`) |

## For AI Agents

### Working In This Directory
- Onboarding state lives in `AuthNotifier` (`lib/shared/providers/auth_provider.dart`), not here
- Completion sequence: `completeOnboarding()` → `completeAuth()` (auth feature) → `completeOnboardingForm()` → `completeTooltips()`
- None of these screens persist data beyond the in-memory AuthNotifier flags

<!-- MANUAL: -->
