import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'habit_providers.dart';

/// Lightweight gamification: XP = total completed habit logs across all habits.
/// Level curve uses a gentle quadratic so progress accelerates then slows.
class LevelInfo {
  final int level;
  final int xp;
  final int xpForCurrentLevel;
  final int xpForNextLevel;
  final String title;

  const LevelInfo({
    required this.level,
    required this.xp,
    required this.xpForCurrentLevel,
    required this.xpForNextLevel,
    required this.title,
  });

  double get progress {
    final span = (xpForNextLevel - xpForCurrentLevel).clamp(1, 1 << 30);
    final into = (xp - xpForCurrentLevel).clamp(0, span);
    return into / span;
  }

  int get xpToNext => xpForNextLevel - xp;

  static const _titles = [
    'Sprout',
    'Seedling',
    'Sapling',
    'Pathfinder',
    'Striver',
    'Trailblazer',
    'Achiever',
    'Champion',
    'Visionary',
    'Legend',
  ];

  static String _titleFor(int level) {
    if (level <= 0) return _titles.first;
    if (level >= _titles.length) return _titles.last;
    return _titles[level];
  }

  /// xp required to **reach** the start of [level]. xpRequired(0)=0.
  static int xpRequired(int level) => 5 * level * level;

  factory LevelInfo.fromXp(int xp) {
    var level = 0;
    while (xpRequired(level + 1) <= xp) {
      level++;
    }
    return LevelInfo(
      level: level,
      xp: xp,
      xpForCurrentLevel: xpRequired(level),
      xpForNextLevel: xpRequired(level + 1),
      title: _titleFor(level),
    );
  }
}

/// Total completed-log count across every active habit.
final totalXpProvider = FutureProvider<int>((ref) async {
  final habits = await ref.watch(activeHabitsProvider.future);
  final logRepo = ref.watch(habitLogRepositoryProvider);
  var total = 0;
  for (final h in habits) {
    final logs = await logRepo.getAllLogsForHabit(h.id);
    total += logs.where((l) => l.isCompleted).length;
  }
  return total;
});

final levelInfoProvider = FutureProvider<LevelInfo>((ref) async {
  final xp = await ref.watch(totalXpProvider.future);
  return LevelInfo.fromXp(xp);
});
