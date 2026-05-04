import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/habit_entity.dart';
import 'habit_providers.dart';

class HabitFormState {
  final String name;
  final String iconKey;
  final String colorValue;
  final FrequencyType frequencyType;
  final List<int> specificDays;
  final int timesPerWeek;
  final GoalType goalType;
  final double targetCount;
  final int targetDurationSeconds;
  final bool isValid;

  const HabitFormState({
    this.name = '',
    this.iconKey = 'fitness_center',
    this.colorValue = 'emerald',
    this.frequencyType = FrequencyType.daily,
    this.specificDays = const [1, 2, 3, 4, 5],
    this.timesPerWeek = 3,
    this.goalType = GoalType.check,
    this.targetCount = 1,
    this.targetDurationSeconds = 1200,
    this.isValid = false,
  });

  HabitFormState copyWith({
    String? name,
    String? iconKey,
    String? colorValue,
    FrequencyType? frequencyType,
    List<int>? specificDays,
    int? timesPerWeek,
    GoalType? goalType,
    double? targetCount,
    int? targetDurationSeconds,
  }) {
    final newName = name ?? this.name;
    return HabitFormState(
      name: newName,
      iconKey: iconKey ?? this.iconKey,
      colorValue: colorValue ?? this.colorValue,
      frequencyType: frequencyType ?? this.frequencyType,
      specificDays: specificDays ?? this.specificDays,
      timesPerWeek: timesPerWeek ?? this.timesPerWeek,
      goalType: goalType ?? this.goalType,
      targetCount: targetCount ?? this.targetCount,
      targetDurationSeconds: targetDurationSeconds ?? this.targetDurationSeconds,
      isValid: newName.trim().isNotEmpty,
    );
  }
}

class HabitFormNotifier extends Notifier<HabitFormState> {
  @override
  HabitFormState build() => const HabitFormState();

  void loadHabit(HabitEntity habit) {
    state = HabitFormState(
      name: habit.name,
      iconKey: habit.iconKey,
      colorValue: habit.colorValue,
      frequencyType: habit.frequencyType,
      specificDays: habit.frequencyConfig.specificDays.isEmpty
          ? [1, 2, 3, 4, 5]
          : habit.frequencyConfig.specificDays,
      timesPerWeek: habit.frequencyConfig.timesPerWeek > 0
          ? habit.frequencyConfig.timesPerWeek
          : 3,
      goalType: habit.goalType,
      targetCount: habit.targetCount ?? 1,
      targetDurationSeconds: habit.targetDurationSeconds ?? 1200,
      isValid: true,
    );
  }

  void setName(String v) => state = state.copyWith(name: v);
  void setIconKey(String v) => state = state.copyWith(iconKey: v);
  void setColorValue(String v) => state = state.copyWith(colorValue: v);
  void setFrequencyType(FrequencyType v) => state = state.copyWith(frequencyType: v);
  void setSpecificDays(List<int> v) => state = state.copyWith(specificDays: v);
  void setTimesPerWeek(int v) => state = state.copyWith(timesPerWeek: v);
  void setGoalType(GoalType v) => state = state.copyWith(goalType: v);
  void setTargetCount(double v) => state = state.copyWith(targetCount: v);
  void setTargetDurationSeconds(int v) => state = state.copyWith(targetDurationSeconds: v);

  Future<void> save(WidgetRef ref, {String? existingId}) async {
    if (!state.isValid) return;
    final repo = ref.read(habitRepositoryProvider);
    const uuid = Uuid();
    final config = switch (state.frequencyType) {
      FrequencyType.daily => FrequencyConfig.daily(),
      FrequencyType.specificDays => FrequencyConfig.specificDays(state.specificDays),
      FrequencyType.timesPerWeek => FrequencyConfig.timesPerWeek(state.timesPerWeek),
    };
    final now = DateTime.now();
    final habit = HabitEntity(
      id: existingId ?? uuid.v4(),
      name: state.name.trim(),
      iconKey: state.iconKey,
      colorValue: state.colorValue,
      frequencyType: state.frequencyType,
      frequencyConfig: config,
      goalType: state.goalType,
      targetCount: state.goalType == GoalType.count ? state.targetCount : null,
      targetDurationSeconds: state.goalType == GoalType.timer ? state.targetDurationSeconds : null,
      createdAt: now,
      updatedAt: now,
      deviceId: 'local',
    );
    if (existingId != null) {
      await repo.updateHabit(habit);
    } else {
      await repo.createHabit(habit);
    }
    ref.invalidate(activeHabitsProvider);
  }
}

final habitFormProvider = NotifierProvider<HabitFormNotifier, HabitFormState>(
  HabitFormNotifier.new,
);
