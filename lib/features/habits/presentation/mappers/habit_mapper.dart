import 'package:grit/src/models/habit.dart' as ui;
import 'package:grit/features/habits/domain/entities/habit_entity.dart' as domain;
import 'package:grit/features/habits/presentation/providers/today_providers.dart';

class HabitMapper {
  HabitMapper._();

  static ui.Habit fromTodayItem(TodayHabitItem item) {
    final habit = item.habit;
    final current = _currentValue(item);
    return ui.Habit(
      id: habit.id.hashCode,
      name: habit.name,
      iconName: habit.iconKey,
      color: _mapColor(habit.colorValue),
      goalType: _mapGoalType(habit.goalType),
      target: habit.targetCount ?? _defaultTarget(habit),
      unit: _unit(habit),
      current: current,
      streak: item.streak,
      time: '',
      done: item.isCompleted,
    );
  }

  static double _currentValue(TodayHabitItem item) {
    final log = item.log;
    if (log == null) return 0;
    if (item.habit.goalType == domain.GoalType.count) return log.countValue ?? 0;
    if (item.habit.goalType == domain.GoalType.timer) return (log.durationSeconds ?? 0).toDouble();
    return item.isCompleted ? 1.0 : 0.0;
  }

  static double _defaultTarget(domain.HabitEntity habit) {
    if (habit.goalType == domain.GoalType.timer) return (habit.targetDurationSeconds ?? 1200).toDouble();
    return 1.0;
  }

  static String _unit(domain.HabitEntity habit) {
    if (habit.goalType == domain.GoalType.timer) return 'sec';
    return '';
  }

  static ui.GoalType _mapGoalType(domain.GoalType g) => switch (g) {
    domain.GoalType.check => ui.GoalType.check,
    domain.GoalType.count => ui.GoalType.count,
    domain.GoalType.timer => ui.GoalType.timer,
  };

  static ui.HabitColorName _mapColor(String colorValue) => switch (colorValue) {
    'cobalt' => ui.HabitColorName.cobalt,
    'violet' => ui.HabitColorName.violet,
    'rose' => ui.HabitColorName.rose,
    'amber' => ui.HabitColorName.amber,
    'teal' => ui.HabitColorName.teal,
    'slate' => ui.HabitColorName.slate,
    'pink' => ui.HabitColorName.pink,
    'lime' => ui.HabitColorName.lime,
    'indigo' => ui.HabitColorName.indigo,
    _ => ui.HabitColorName.emerald,
  };
}
