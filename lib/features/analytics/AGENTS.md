<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-04-27 | Updated: 2026-04-27 -->

# lib/features/analytics/

## Purpose
Analytics feature — displays habit performance data: today's completion rate, active habit count, average streak, and per-habit heatmaps with weekly/monthly completion breakdowns.

## Key Files
| File | Description |
|------|-------------|
| `presentation/screens/analytics_screen.dart` | `AnalyticsScreen` — top stats row, horizontal achievement shelf (`_AchievementsSection` watches `achievementsProvider`), per-habit heatmap breakdown |

## For AI Agents

### Working In This Directory
- Heatmap data comes from `habitHeatmapProvider(habitId)` in `habit_providers.dart` — returns `List<double>` of 84 intensities (12 weeks, oldest first)
- Avg streak is computed via `Future.wait(habits.map((h) => analyticsRepo.getCurrentStreak(h.id)))` — no dedicated provider
- `_HabitBreakdownCard` is a `ConsumerWidget` that watches `habitHeatmapProvider` per habit
- `getTodayCompletionRate()` in `AnalyticsRepositoryImpl` queries real logs for today's scheduled habits

### Dependencies
- `analyticsRepositoryProvider` — AnalyticsRepository with getCurrentStreak, getBestStreak, getWeeklyCompletion, getMonthlyCompletion, getTodayCompletionRate
- `activeHabitsProvider` — StreamProvider<List<HabitEntity>>
- `habitHeatmapProvider` — FutureProvider.family<List<double>, String>

<!-- MANUAL: -->
