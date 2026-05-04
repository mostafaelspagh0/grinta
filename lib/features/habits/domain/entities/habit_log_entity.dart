enum LogStatus { completed, skipped, partial }

class HabitLogEntity {
  final String id;
  final String habitId;
  final DateTime logDate;
  final LogStatus status;
  final double? countValue;
  final int? durationSeconds;
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String deviceId;
  final String syncStatus;

  const HabitLogEntity({
    required this.id,
    required this.habitId,
    required this.logDate,
    required this.status,
    this.countValue,
    this.durationSeconds,
    this.note,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.deviceId,
    this.syncStatus = 'pending',
  });

  bool get isCompleted => status == LogStatus.completed;

  double get progress {
    if (countValue != null) return countValue!;
    if (durationSeconds != null) return durationSeconds!.toDouble();
    return isCompleted ? 1.0 : 0.0;
  }

  HabitLogEntity copyWith({
    String? id,
    String? habitId,
    DateTime? logDate,
    LogStatus? status,
    double? countValue,
    int? durationSeconds,
    String? note,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    String? deviceId,
    String? syncStatus,
  }) {
    return HabitLogEntity(
      id: id ?? this.id,
      habitId: habitId ?? this.habitId,
      logDate: logDate ?? this.logDate,
      status: status ?? this.status,
      countValue: countValue ?? this.countValue,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      deviceId: deviceId ?? this.deviceId,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }
}
