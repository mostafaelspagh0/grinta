import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/grit_colors.dart';

/// Activity heatmap. Cells auto-size to fill the available width based on
/// the number of weeks in [intensities] (length must be a multiple of 7).
/// Layout: 7 rows × N columns, with month labels along the top, day-of-week
/// labels (M, W, F) on the left, and a Less–More legend underneath.
class GritHeatmapGrid extends StatelessWidget {
  /// Daily intensities (0.0–1.0), oldest first, newest last.
  /// Length must be a multiple of 7 — one column per week, week-aligned so
  /// the last column is the current week.
  final List<double> intensities;
  final Color? color;
  final double gap;
  final bool showLegend;
  final bool showMonthLabels;

  const GritHeatmapGrid({
    super.key,
    required this.intensities,
    this.color,
    this.gap = 4,
    this.showLegend = true,
    this.showMonthLabels = true,
  });

  static const _dayLabels = ['M', '', 'W', '', 'F', '', ''];
  static const _monthShort = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  // Width reserved for the day-of-week labels column.
  static const double _dayLabelWidth = 14;
  static const double _dayLabelGap = 6;

  @override
  Widget build(BuildContext context) {
    final base = color ?? HabitTagColor.emerald.bg;
    final empty = context.colors.surfaceContainer;

    final cells = List<double>.from(intensities);
    final totalDays = cells.length;
    if (totalDays == 0 || totalDays % 7 != 0) {
      return const SizedBox.shrink();
    }
    final columns = totalDays ~/ 7;
    final completed = cells.where((v) => v > 0).length;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final daysAfterToday = 7 - today.weekday;
    final start = today.add(Duration(days: daysAfterToday + 1)).subtract(
          Duration(days: totalDays),
        );
    final todayIndex = totalDays - 1 - daysAfterToday;

    return LayoutBuilder(
      builder: (ctx, constraints) {
        final available =
            constraints.maxWidth - _dayLabelWidth - _dayLabelGap;
        final cellSize =
            ((available - gap * (columns - 1)) / columns).clamp(8.0, 22.0);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showMonthLabels) ...[
              _MonthLabels(
                start: start,
                columns: columns,
                cellSize: cellSize,
                gap: gap,
                leftPad: _dayLabelWidth + _dayLabelGap,
                color: context.colors.onSurfaceVariant,
              ),
              const SizedBox(height: 4),
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: _dayLabelWidth,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(7, (row) {
                      return SizedBox(
                        height: cellSize + (row < 6 ? gap : 0),
                        child: Text(
                          _dayLabels[row],
                          style: GoogleFonts.inter(
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            color: context.colors.onSurfaceVariant,
                            height: 1,
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(width: _dayLabelGap),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(7, (row) {
                    return Padding(
                      padding: EdgeInsets.only(bottom: row < 6 ? gap : 0),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(columns, (col) {
                          final index = col * 7 + row;
                          final intensity = cells[index];
                          final isToday = index == todayIndex;
                          final fill = intensity == 0
                              ? empty
                              : Color.lerp(
                                  base.withValues(alpha: 0.25),
                                  base,
                                  _intensityT(intensity),
                                )!;
                          return Padding(
                            padding: EdgeInsets.only(
                                right: col < columns - 1 ? gap : 0),
                            child: Container(
                              width: cellSize,
                              height: cellSize,
                              decoration: BoxDecoration(
                                color: fill,
                                borderRadius:
                                    BorderRadius.circular(cellSize * 0.28),
                                border: isToday
                                    ? Border.all(
                                        color: context.colors.onSurface,
                                        width: 1.4,
                                      )
                                    : null,
                                boxShadow: intensity >= 0.75
                                    ? [
                                        BoxShadow(
                                          color: base.withValues(alpha: 0.35),
                                          blurRadius: 4,
                                          offset: const Offset(0, 2),
                                        ),
                                      ]
                                    : null,
                              ),
                            ),
                          );
                        }),
                      ),
                    );
                  }),
                ),
              ],
            ),
            if (showLegend) ...[
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(
                    left: _dayLabelWidth + _dayLabelGap),
                child: Row(
                  children: [
                    Text(
                      '$completed of $totalDays days',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Less',
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 6),
                    ...List.generate(5, (i) {
                      final t = i / 4.0;
                      final fill = t == 0
                          ? empty
                          : Color.lerp(
                              base.withValues(alpha: 0.25),
                              base,
                              t,
                            )!;
                      return Padding(
                        padding: const EdgeInsets.only(right: 3),
                        child: Container(
                          width: 11,
                          height: 11,
                          decoration: BoxDecoration(
                            color: fill,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      );
                    }),
                    const SizedBox(width: 3),
                    Text(
                      'More',
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  double _intensityT(double v) {
    if (v <= 0) return 0;
    if (v <= 0.25) return 0.35;
    if (v <= 0.5) return 0.55;
    if (v <= 0.75) return 0.78;
    return 1.0;
  }
}

class _MonthLabels extends StatelessWidget {
  final DateTime start;
  final int columns;
  final double cellSize;
  final double gap;
  final double leftPad;
  final Color color;

  const _MonthLabels({
    required this.start,
    required this.columns,
    required this.cellSize,
    required this.gap,
    required this.leftPad,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    // For each column compute the month of the Monday it represents. Emit a
    // label only when the month changes from the previous column.
    final labels = <_MonthLabel>[];
    int? lastMonth;
    for (int col = 0; col < columns; col++) {
      final mondayOfCol = start.add(Duration(days: col * 7));
      if (lastMonth != mondayOfCol.month && col > 0) {
        labels.add(_MonthLabel(col, GritHeatmapGrid._monthShort[mondayOfCol.month - 1]));
      } else if (col == 0) {
        labels.add(_MonthLabel(col, GritHeatmapGrid._monthShort[mondayOfCol.month - 1]));
      }
      lastMonth = mondayOfCol.month;
    }

    return SizedBox(
      height: 14,
      child: Stack(
        clipBehavior: Clip.none,
        children: labels.map((m) {
          final left = leftPad + m.col * (cellSize + gap);
          return Positioned(
            left: left,
            top: 0,
            child: Text(
              m.label,
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: color,
                letterSpacing: 0.3,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _MonthLabel {
  final int col;
  final String label;
  const _MonthLabel(this.col, this.label);
}
