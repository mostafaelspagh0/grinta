enum GoalType { check, count, timer }

enum HabitColorName {
  emerald,
  cobalt,
  violet,
  rose,
  amber,
  teal,
  slate,
  pink,
  lime,
  indigo,
}

class Habit {
  final int id;
  final String name;
  final String iconName;
  final HabitColorName color;
  final GoalType goalType;
  final double target;
  final String unit;
  final double current;
  final int streak;
  final String time;
  final bool done;

  const Habit({
    required this.id,
    required this.name,
    this.iconName = 'fitness_center',
    this.color = HabitColorName.emerald,
    this.goalType = GoalType.check,
    this.target = 1,
    this.unit = '',
    this.current = 0,
    this.streak = 0,
    this.time = '08:00 AM',
    this.done = false,
  });

  Habit copyWith({
    int? id,
    String? name,
    String? iconName,
    HabitColorName? color,
    GoalType? goalType,
    double? target,
    String? unit,
    double? current,
    int? streak,
    String? time,
    bool? done,
  }) {
    return Habit(
      id: id ?? this.id,
      name: name ?? this.name,
      iconName: iconName ?? this.iconName,
      color: color ?? this.color,
      goalType: goalType ?? this.goalType,
      target: target ?? this.target,
      unit: unit ?? this.unit,
      current: current ?? this.current,
      streak: streak ?? this.streak,
      time: time ?? this.time,
      done: done ?? this.done,
    );
  }
}

class HabitGroup {
  final String id;
  final String name;
  final String iconName;
  final HabitColorName color;
  final List<Habit> habits;

  const HabitGroup({
    required this.id,
    required this.name,
    this.iconName = 'fitness_center',
    this.color = HabitColorName.emerald,
    this.habits = const [],
  });
}
