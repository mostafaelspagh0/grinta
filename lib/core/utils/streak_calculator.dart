DateTime _prevDay(DateTime d) => DateTime(d.year, d.month, d.day - 1);

/// Returns the current streak count given sorted (ascending) list of completed dates.
int calculateCurrentStreak(List<DateTime> completedDates, DateTime today) {
  if (completedDates.isEmpty) return 0;
  final sortedDates = completedDates
      .map((d) => DateTime(d.year, d.month, d.day))
      .toSet()
      .toList()
    ..sort();

  int streak = 0;
  DateTime cursor = DateTime(today.year, today.month, today.day);

  // Check today or yesterday (grace period)
  final last = sortedDates.last;
  if (last.isBefore(_prevDay(cursor))) return 0;

  // Walk backwards from today
  for (int i = sortedDates.length - 1; i >= 0; i--) {
    final date = sortedDates[i];
    if (date == cursor || date == _prevDay(cursor)) {
      streak++;
      cursor = _prevDay(cursor);
    } else if (date.isBefore(cursor)) {
      break;
    }
  }
  return streak;
}

int calculateBestStreak(List<DateTime> completedDates) {
  if (completedDates.isEmpty) return 0;
  final sortedDates = completedDates
      .map((d) => DateTime(d.year, d.month, d.day))
      .toSet()
      .toList()
    ..sort();

  int best = 1;
  int current = 1;
  for (int i = 1; i < sortedDates.length; i++) {
    final diff = sortedDates[i].difference(sortedDates[i - 1]).inDays;
    if (diff == 1) {
      current++;
      if (current > best) best = current;
    } else {
      current = 1;
    }
  }
  return best;
}

double calculateCompletionRate(
  List<DateTime> completedDates,
  List<DateTime> scheduledDates,
) {
  if (scheduledDates.isEmpty) return 0.0;
  final completed = completedDates
      .map((d) => DateTime(d.year, d.month, d.day))
      .toSet();
  final scheduled = scheduledDates
      .map((d) => DateTime(d.year, d.month, d.day))
      .toSet();
  final intersection = completed.intersection(scheduled);
  return intersection.length / scheduled.length;
}

/// Returns all dates in [from..to] inclusive where the habit is scheduled.
List<DateTime> getScheduledDates({
  required DateTime from,
  required DateTime to,
  required bool Function(DateTime) isScheduledOn,
}) {
  final result = <DateTime>[];
  var current = DateTime(from.year, from.month, from.day);
  final end = DateTime(to.year, to.month, to.day);
  while (!current.isAfter(end)) {
    if (isScheduledOn(current)) result.add(current);
    current = current.add(const Duration(days: 1));
  }
  return result;
}
