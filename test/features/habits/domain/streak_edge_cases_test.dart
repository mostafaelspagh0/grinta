import 'package:flutter_test/flutter_test.dart';
import 'package:grit/core/utils/streak_calculator.dart';

void main() {
  group('streak edge cases', () {
    test('single date in the distant past gives 0 current streak', () {
      final today = DateTime(2024, 6, 1);
      final dates = [DateTime(2024, 1, 1)];
      expect(calculateCurrentStreak(dates, today), 0);
    });

    test('100-day streak is counted correctly', () {
      // Build dates via pure calendar arithmetic (DateTime(y,m,d) + day increment)
      // to avoid DST-induced drift from Duration.days arithmetic, which can produce
      // duplicate or skipped calendar days across spring-forward/fall-back boundaries.
      // Range: 2025-01-01 .. 2025-04-10 (100 days, no DST complications).
      final dates = <DateTime>[];
      int y = 2025, m = 1, d = 1;
      for (int i = 0; i < 100; i++) {
        dates.add(DateTime(y, m, d));
        d++;
        final next = DateTime(y, m, d);
        y = next.year; m = next.month; d = next.day;
      }
      final today = dates.last;
      expect(calculateCurrentStreak(dates, today), 100);
      expect(calculateBestStreak(dates), 100);
    });

    test('best streak across two separated runs picks the longer one', () {
      final run1 = List.generate(5, (i) => DateTime(2024, 1, i + 1));
      final run2 = List.generate(10, (i) => DateTime(2024, 3, i + 1));
      expect(calculateBestStreak([...run1, ...run2]), 10);
    });
  });
}
