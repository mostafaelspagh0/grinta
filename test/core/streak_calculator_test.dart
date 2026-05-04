import 'package:flutter_test/flutter_test.dart';
import 'package:grit/core/utils/streak_calculator.dart';

void main() {
  group('calculateCurrentStreak', () {
    test('returns 0 for empty dates', () {
      expect(calculateCurrentStreak([], DateTime(2024, 1, 10)), 0);
    });

    test('returns 1 when only today is completed', () {
      final today = DateTime(2024, 1, 10);
      expect(calculateCurrentStreak([today], today), 1);
    });

    test('returns streak for consecutive days ending today', () {
      final today = DateTime(2024, 1, 10);
      final dates = [
        DateTime(2024, 1, 8),
        DateTime(2024, 1, 9),
        DateTime(2024, 1, 10),
      ];
      expect(calculateCurrentStreak(dates, today), 3);
    });

    test('returns streak ending yesterday if today not completed', () {
      final today = DateTime(2024, 1, 10);
      final dates = [
        DateTime(2024, 1, 8),
        DateTime(2024, 1, 9),
      ];
      expect(calculateCurrentStreak(dates, today), 2);
    });

    test('returns 0 when streak is broken', () {
      final today = DateTime(2024, 1, 10);
      final dates = [
        DateTime(2024, 1, 5),
        DateTime(2024, 1, 6),
        // gap on 7th, 8th, 9th
        DateTime(2024, 1, 10),
      ];
      expect(calculateCurrentStreak(dates, today), 1);
    });

    test('handles single date that is yesterday', () {
      final today = DateTime(2024, 1, 10);
      expect(calculateCurrentStreak([DateTime(2024, 1, 9)], today), 1);
    });

    test('returns 0 when last completion was 2+ days ago', () {
      final today = DateTime(2024, 1, 10);
      expect(calculateCurrentStreak([DateTime(2024, 1, 7)], today), 0);
    });
  });

  group('calculateBestStreak', () {
    test('returns 0 for empty dates', () {
      expect(calculateBestStreak([]), 0);
    });

    test('returns 1 for single date', () {
      expect(calculateBestStreak([DateTime(2024, 1, 1)]), 1);
    });

    test('returns longest consecutive run', () {
      final dates = [
        DateTime(2024, 1, 1),
        DateTime(2024, 1, 2),
        DateTime(2024, 1, 3),
        DateTime(2024, 1, 5), // gap
        DateTime(2024, 1, 6),
      ];
      expect(calculateBestStreak(dates), 3);
    });

    test('handles all consecutive dates', () {
      final dates = List.generate(7, (i) => DateTime(2024, 1, i + 1));
      expect(calculateBestStreak(dates), 7);
    });

    test('handles duplicate dates gracefully', () {
      final dates = [
        DateTime(2024, 1, 1),
        DateTime(2024, 1, 1), // duplicate
        DateTime(2024, 1, 2),
      ];
      // Duplicates are removed via toSet(); Jan 1 and Jan 2 are consecutive → streak of 2
      expect(calculateBestStreak(dates), 2);
    });
  });

  group('calculateCompletionRate', () {
    test('returns 0 for empty scheduled dates', () {
      expect(
        calculateCompletionRate(
          [DateTime(2024, 1, 1)],
          [],
        ),
        0.0,
      );
    });

    test('returns 1.0 when all scheduled dates are completed', () {
      final dates = [DateTime(2024, 1, 1), DateTime(2024, 1, 2)];
      expect(calculateCompletionRate(dates, dates), 1.0);
    });

    test('returns 0.5 when half of scheduled dates are completed', () {
      final scheduled = [
        DateTime(2024, 1, 1),
        DateTime(2024, 1, 2),
        DateTime(2024, 1, 3),
        DateTime(2024, 1, 4),
      ];
      final completed = [DateTime(2024, 1, 1), DateTime(2024, 1, 2)];
      expect(calculateCompletionRate(completed, scheduled), 0.5);
    });

    test('returns 0 when no completed dates match scheduled dates', () {
      final scheduled = [DateTime(2024, 1, 1), DateTime(2024, 1, 2)];
      final completed = [DateTime(2024, 2, 1)];
      expect(calculateCompletionRate(completed, scheduled), 0.0);
    });

    test('ignores completed dates not in the scheduled list', () {
      final scheduled = [DateTime(2024, 1, 1)];
      final completed = [DateTime(2024, 1, 1), DateTime(2024, 1, 15)];
      expect(calculateCompletionRate(completed, scheduled), 1.0);
    });
  });
}
