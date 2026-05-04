import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

import 'src/theme/grit_colors.dart';
import 'src/models/habit.dart';
import 'src/widgets/grit_progress_ring.dart';
import 'src/widgets/grit_toggle.dart';
import 'src/widgets/grit_tab_bar.dart';
import 'src/widgets/grit_week_strip.dart';
import 'src/widgets/grit_habit_row.dart';
import 'src/widgets/grit_group_header.dart';
import 'src/widgets/grit_daily_progress_card.dart';
import 'src/widgets/grit_stat_card.dart';
import 'src/widgets/grit_heatmap_grid.dart';
import 'src/widgets/grit_fab.dart';
import 'src/widgets/grit_empty_state.dart';
import 'src/widgets/grit_card_section.dart';
import 'src/widgets/grit_goal_type_picker.dart';
import 'src/widgets/grit_color_picker.dart';

void main() => runApp(const GritWidgetbook());

class GritWidgetbook extends StatelessWidget {
  const GritWidgetbook({super.key});

  @override
  Widget build(BuildContext context) {
    return Widgetbook.material(
      directories: [
        WidgetbookFolder(
          name: 'Foundation',
          children: [
            WidgetbookComponent(
              name: 'Color Palette',
              useCases: [
                WidgetbookUseCase(
                  name: 'All colors',
                  builder: (ctx) => const _ColorPalette(),
                ),
              ],
            ),
          ],
        ),
        WidgetbookFolder(
          name: 'Primitives',
          children: [
            WidgetbookComponent(
              name: 'ProgressRing',
              useCases: [
                WidgetbookUseCase(
                  name: 'default',
                  builder: (ctx) => _wrap(
                    GritProgressRing(
                      pct: ctx.knobs.double.slider(
                        label: 'Progress %',
                        initialValue: 75,
                        min: 0,
                        max: 100,
                      ),
                    ),
                  ),
                ),
                WidgetbookUseCase(
                  name: 'dark mode',
                  builder: (ctx) => Container(
                    color: GritColors.primary,
                    padding: const EdgeInsets.all(24),
                    child: GritProgressRing(
                      pct: ctx.knobs.double.slider(
                        label: 'Progress %',
                        initialValue: 60,
                        min: 0,
                        max: 100,
                      ),
                      darkMode: true,
                    ),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'Toggle',
              useCases: [
                WidgetbookUseCase(
                  name: 'on',
                  builder: (ctx) => _wrap(const GritToggle(on: true)),
                ),
                WidgetbookUseCase(
                  name: 'off',
                  builder: (ctx) => _wrap(const GritToggle(on: false)),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'FAB',
              useCases: [
                WidgetbookUseCase(
                  name: 'default',
                  builder: (ctx) => _wrap(const GritFab()),
                ),
              ],
            ),
          ],
        ),
        WidgetbookFolder(
          name: 'Habit',
          children: [
            WidgetbookComponent(
              name: 'HabitRow',
              useCases: [
                WidgetbookUseCase(
                  name: 'Check · done',
                  builder: (ctx) => _wrapPadded(
                    GritHabitRow(
                      habit: const Habit(
                        id: 1,
                        name: 'Morning Run',
                        iconName: 'directions_run',
                        color: HabitColorName.emerald,
                        goalType: GoalType.check,
                        streak: 12,
                        time: '07:00 AM',
                        done: true,
                      ),
                    ),
                  ),
                ),
                WidgetbookUseCase(
                  name: 'Check · undone',
                  builder: (ctx) => _wrapPadded(
                    GritHabitRow(
                      habit: const Habit(
                        id: 2,
                        name: 'Meditate',
                        iconName: 'self_improvement',
                        color: HabitColorName.violet,
                        goalType: GoalType.check,
                        streak: 3,
                        time: '08:00 AM',
                        done: false,
                      ),
                    ),
                  ),
                ),
                WidgetbookUseCase(
                  name: 'Count',
                  builder: (ctx) => _wrapPadded(
                    GritHabitRow(
                      habit: Habit(
                        id: 3,
                        name: 'Drink Water',
                        iconName: 'water_drop',
                        color: HabitColorName.cobalt,
                        goalType: GoalType.count,
                        target: 8,
                        unit: 'glasses',
                        current: ctx.knobs.double.slider(
                          label: 'Current',
                          initialValue: 5,
                          min: 0,
                          max: 8,
                        ),
                        streak: 7,
                        time: 'All day',
                      ),
                    ),
                  ),
                ),
                WidgetbookUseCase(
                  name: 'Timer',
                  builder: (ctx) => _wrapPadded(
                    GritHabitRow(
                      habit: Habit(
                        id: 4,
                        name: 'Read',
                        iconName: 'book',
                        color: HabitColorName.amber,
                        goalType: GoalType.timer,
                        target: 30,
                        unit: 'min',
                        current: ctx.knobs.double.slider(
                          label: 'Current (min)',
                          initialValue: 15,
                          min: 0,
                          max: 30,
                        ),
                        streak: 5,
                        time: '09:00 PM',
                      ),
                    ),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'GroupHeader',
              useCases: [
                WidgetbookUseCase(
                  name: 'default',
                  builder: (ctx) => _wrapPadded(
                    const GritGroupHeader(
                      name: 'Health',
                      iconName: 'favorite',
                      color: HabitColorName.rose,
                      doneCount: 3,
                      totalCount: 5,
                    ),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'ColorPicker',
              useCases: [
                WidgetbookUseCase(
                  name: 'default',
                  builder: (ctx) => _wrapPadded(
                    const GritColorPicker(
                      selected: HabitColorName.emerald,
                    ),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'GoalTypePicker',
              useCases: [
                WidgetbookUseCase(
                  name: 'check selected',
                  builder: (ctx) => _wrapPadded(
                    const GritGoalTypePicker(selected: GoalType.check),
                  ),
                ),
                WidgetbookUseCase(
                  name: 'count selected',
                  builder: (ctx) => _wrapPadded(
                    const GritGoalTypePicker(selected: GoalType.count),
                  ),
                ),
                WidgetbookUseCase(
                  name: 'timer selected',
                  builder: (ctx) => _wrapPadded(
                    const GritGoalTypePicker(selected: GoalType.timer),
                  ),
                ),
              ],
            ),
          ],
        ),
        WidgetbookFolder(
          name: 'Layout',
          children: [
            WidgetbookComponent(
              name: 'TabBar',
              useCases: List.generate(4, (i) {
                final labels = ['Today', 'Calendar', 'Stats', 'Settings'];
                return WidgetbookUseCase(
                  name: '${labels[i]} active',
                  builder: (ctx) => SizedBox(
                    width: 400,
                    height: 800,
                    child: Stack(
                      children: [
                        Container(color: GritColors.light.bg),
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: GritTabBar(activeIndex: i),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
            WidgetbookComponent(
              name: 'WeekStrip',
              useCases: [
                WidgetbookUseCase(
                  name: 'default',
                  builder: (ctx) => _wrapPadded(
                    GritWeekStrip(
                      todayIndex: ctx.knobs.object.dropdown(
                        label: 'Today index',
                        options: [0, 1, 2, 3, 4, 5, 6],
                        initialOption: 0,
                        labelBuilder: (v) => '$v',
                      ),
                      completedIndices: const {0, 1, 2},
                    ),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'DailyProgressCard',
              useCases: [
                WidgetbookUseCase(
                  name: 'default',
                  builder: (ctx) => _wrapPadded(
                    GritDailyProgressCard(
                      done: ctx.knobs.double
                          .slider(
                            label: 'Done',
                            initialValue: 3,
                            min: 0,
                            max: 8,
                          )
                          .round(),
                      total: 8,
                    ),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'StatCard',
              useCases: [
                WidgetbookUseCase(
                  name: 'streak',
                  builder: (ctx) => _wrapPadded(
                    const GritStatCard(
                      icon: Icons.local_fire_department,
                      iconColor: Color(0xFFE9772B),
                      iconBg: Color(0xFFFEF3C7),
                      value: '15',
                      unit: 'd',
                      label: 'Best streak',
                    ),
                  ),
                ),
                WidgetbookUseCase(
                  name: 'completion rate',
                  builder: (ctx) => _wrapPadded(
                    const GritStatCard(
                      icon: Icons.insights,
                      iconColor: Color(0xFF3B82F6),
                      iconBg: Color(0xFFDBEAFE),
                      value: '87',
                      unit: '%',
                      label: 'Completion',
                    ),
                  ),
                ),
                WidgetbookUseCase(
                  name: 'total habits',
                  builder: (ctx) => _wrapPadded(
                    const GritStatCard(
                      icon: Icons.task_alt,
                      iconColor: Color(0xFF10B981),
                      iconBg: Color(0xFFD1FAE5),
                      value: '6',
                      unit: '',
                      label: 'Habits',
                    ),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'HeatmapGrid',
              useCases: [
                WidgetbookUseCase(
                  name: 'emerald',
                  builder: (ctx) => _wrapPadded(
                    GritHeatmapGrid(
                      intensities: List.generate(
                        84,
                        (i) => i % 7 == 0
                            ? 0.0
                            : (i % 4) / 4.0,
                      ),
                    ),
                  ),
                ),
                WidgetbookUseCase(
                  name: 'cobalt',
                  builder: (ctx) => _wrapPadded(
                    GritHeatmapGrid(
                      intensities: List.generate(
                        84,
                        (i) => i < 20 ? 0 : (i % 5) / 5.0,
                      ),
                      color: HabitTagColor.cobalt.bg,
                    ),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'CardSection',
              useCases: [
                WidgetbookUseCase(
                  name: 'default',
                  builder: (ctx) => _wrapPadded(
                    GritCardSection(
                      label: 'Habit name',
                      children: [
                        Text(
                          'Morning Run',
                          style: TextStyle(
                            fontSize: 14,
                            color: GritColors.light.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'EmptyState',
              useCases: [
                WidgetbookUseCase(
                  name: 'default',
                  builder: (ctx) => _wrap(const GritEmptyState()),
                ),
              ],
            ),
          ],
        ),
      ],
      addons: [
        MaterialThemeAddon(
          themes: [
            WidgetbookTheme(
              name: 'Light',
              data: ThemeData(
                colorScheme: ColorScheme.fromSeed(
                  seedColor: GritColors.primary,
                ),
                scaffoldBackgroundColor: GritColors.light.bg,
              ),
            ),
          ],
        ),
        TextScaleAddon(min: 0.85, max: 1.5),
      ],
    );
  }
}

// ── Helpers ───────────────────────────────────────────────────────────────────

Widget _wrap(Widget child) {
  return Container(
    color: GritColors.light.bg,
    padding: const EdgeInsets.all(16),
    alignment: Alignment.center,
    child: child,
  );
}

Widget _wrapPadded(Widget child) {
  return Container(
    color: GritColors.light.bg,
    padding: const EdgeInsets.all(16),
    child: child,
  );
}

// ── Foundation: color palette ─────────────────────────────────────────────────

class _ColorPalette extends StatelessWidget {
  const _ColorPalette();

  @override
  Widget build(BuildContext context) {
    final swatches = [
      ('bg', GritColors.light.bg),
      ('surface', GritColors.light.surface),
      ('surfaceContainer', GritColors.light.surfaceContainer),
      ('surfaceContainerLow', GritColors.light.surfaceContainerLow),
      ('surfaceContainerHigh', GritColors.light.surfaceContainerHigh),
      ('surfaceVariant', GritColors.light.surfaceVariant),
      ('outlineVariant', GritColors.light.outlineVariant),
      ('outline', GritColors.light.outline),
      ('onBg/onSurface', GritColors.light.onSurface),
      ('onSurfaceVariant', GritColors.light.onSurfaceVariant),
      ('primary', GritColors.primary),
      ('error', GritColors.error),
      ('streakOrange', GritColors.streakOrange),
    ];

    final tags = [
      ('emerald', HabitTagColor.emerald),
      ('cobalt', HabitTagColor.cobalt),
      ('violet', HabitTagColor.violet),
      ('rose', HabitTagColor.rose),
      ('amber', HabitTagColor.amber),
      ('teal', HabitTagColor.teal),
      ('slate', HabitTagColor.slate),
      ('pink', HabitTagColor.pink),
      ('lime', HabitTagColor.lime),
      ('indigo', HabitTagColor.indigo),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Semantic tokens',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: swatches
                .map((s) => _Swatch(label: s.$1, color: s.$2))
                .toList(),
          ),
          const SizedBox(height: 20),
          const Text(
            'Habit tag colors',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 8),
          ...tags.map((t) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    _Swatch(label: '${t.$1}.bg', color: t.$2.bg),
                    const SizedBox(width: 8),
                    _Swatch(label: '${t.$1}.soft', color: t.$2.soft),
                    const SizedBox(width: 8),
                    _Swatch(label: '${t.$1}.text', color: t.$2.text),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  final String label;
  final Color color;

  const _Swatch({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: GritColors.light.outlineVariant),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 9),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
