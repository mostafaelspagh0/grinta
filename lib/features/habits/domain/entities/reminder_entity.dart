class ReminderEntity {
  final String id;
  final String habitId;
  final int hour;
  final int minute;
  final List<int> daysOfWeek; // 1=Mon .. 7=Sun; empty = all days
  final bool isEnabled;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String deviceId;
  final String syncStatus;

  const ReminderEntity({
    required this.id,
    required this.habitId,
    required this.hour,
    required this.minute,
    this.daysOfWeek = const [1, 2, 3, 4, 5, 6, 7],
    this.isEnabled = true,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.deviceId,
    this.syncStatus = 'pending',
  });

  String get timeDisplay {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}
