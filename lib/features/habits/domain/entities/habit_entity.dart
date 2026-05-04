import 'dart:convert';

enum FrequencyType { daily, specificDays, timesPerWeek }
enum GoalType { check, count, timer }
enum SyncStatus { pending, synced, syncing, failed }

class FrequencyConfig {
  // For specificDays: days list e.g. [1,2,3,4,5] (Mon=1..Sun=7)
  // For timesPerWeek: timesPerWeek int
  final List<int> specificDays; // empty = daily
  final int timesPerWeek; // 0 = not used

  const FrequencyConfig({this.specificDays = const [], this.timesPerWeek = 0});

  factory FrequencyConfig.daily() => const FrequencyConfig();
  factory FrequencyConfig.specificDays(List<int> days) =>
      FrequencyConfig(specificDays: days);
  factory FrequencyConfig.timesPerWeek(int times) =>
      FrequencyConfig(timesPerWeek: times);

  factory FrequencyConfig.fromJson(String json) {
    final map = jsonDecode(json) as Map<String, dynamic>;
    return FrequencyConfig(
      specificDays: (map['days'] as List?)?.cast<int>() ?? [],
      timesPerWeek: (map['timesPerWeek'] as int?) ?? 0,
    );
  }

  String toJson() => jsonEncode({
    'days': specificDays,
    'timesPerWeek': timesPerWeek,
  });

  bool isScheduledOn(DateTime date) {
    if (specificDays.isEmpty && timesPerWeek == 0) return true; // daily
    if (specificDays.isNotEmpty) return specificDays.contains(date.weekday);
    return true; // timesPerWeek: treat all days as potential
  }
}

class HabitEntity {
  final String id;
  final String name;
  final String? description;
  final String? categoryId;
  final String iconKey;
  final String colorValue;
  final FrequencyType frequencyType;
  final FrequencyConfig frequencyConfig;
  final GoalType goalType;
  final double? targetCount;
  final int? targetDurationSeconds;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String deviceId;
  final SyncStatus syncStatus;

  const HabitEntity({
    required this.id,
    required this.name,
    this.description,
    this.categoryId,
    this.iconKey = 'fitness_center',
    this.colorValue = 'emerald',
    this.frequencyType = FrequencyType.daily,
    this.frequencyConfig = const FrequencyConfig(),
    this.goalType = GoalType.check,
    this.targetCount,
    this.targetDurationSeconds,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.deviceId,
    this.syncStatus = SyncStatus.pending,
  });

  HabitEntity copyWith({
    String? id,
    String? name,
    String? description,
    String? categoryId,
    String? iconKey,
    String? colorValue,
    FrequencyType? frequencyType,
    FrequencyConfig? frequencyConfig,
    GoalType? goalType,
    double? targetCount,
    int? targetDurationSeconds,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    String? deviceId,
    SyncStatus? syncStatus,
  }) {
    return HabitEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      categoryId: categoryId ?? this.categoryId,
      iconKey: iconKey ?? this.iconKey,
      colorValue: colorValue ?? this.colorValue,
      frequencyType: frequencyType ?? this.frequencyType,
      frequencyConfig: frequencyConfig ?? this.frequencyConfig,
      goalType: goalType ?? this.goalType,
      targetCount: targetCount ?? this.targetCount,
      targetDurationSeconds: targetDurationSeconds ?? this.targetDurationSeconds,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      deviceId: deviceId ?? this.deviceId,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }

  bool isScheduledOn(DateTime date) =>
      frequencyConfig.isScheduledOn(date);
}
