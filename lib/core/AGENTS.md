<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-04-27 | Updated: 2026-04-27 -->

# lib/core/

## Purpose
Pure Dart utilities and error types. No Flutter imports, no Riverpod — everything here is testable in isolation with `dart test`.

## Subdirectories
| Directory | Purpose |
|-----------|---------|
| `errors/` | Failure sealed classes for result-type error handling |
| `utils/` | Pure utility functions: streak calculation, date helpers (see `utils/AGENTS.md`) |

## For AI Agents

### Working In This Directory
- No `import 'package:flutter/...` — core must remain Flutter-free
- All functions must have corresponding unit tests in `test/core/`
- Prefer pure functions over classes

<!-- MANUAL: -->
