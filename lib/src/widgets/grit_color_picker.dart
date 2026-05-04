import 'package:flutter/material.dart';
import '../theme/grit_colors.dart';
import '../models/habit.dart';

class GritColorPicker extends StatelessWidget {
  final HabitColorName selected;
  final ValueChanged<HabitColorName>? onChanged;

  const GritColorPicker({
    super.key,
    required this.selected,
    this.onChanged,
  });

  static const _colors = [
    (HabitColorName.emerald, HabitTagColor.emerald),
    (HabitColorName.cobalt, HabitTagColor.cobalt),
    (HabitColorName.violet, HabitTagColor.violet),
    (HabitColorName.rose, HabitTagColor.rose),
    (HabitColorName.amber, HabitTagColor.amber),
    (HabitColorName.teal, HabitTagColor.teal),
    (HabitColorName.slate, HabitTagColor.slate),
    (HabitColorName.pink, HabitTagColor.pink),
    (HabitColorName.lime, HabitTagColor.lime),
    (HabitColorName.indigo, HabitTagColor.indigo),
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: _colors.map((entry) {
        final (name, tag) = entry;
        final isSelected = name == selected;
        return GestureDetector(
          onTap: onChanged != null ? () => onChanged!(name) : null,
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: tag.bg,
              border: isSelected
                  ? Border.all(
                      color: context.colors.bg,
                      width: 3,
                    )
                  : null,
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: tag.bg,
                        spreadRadius: 2,
                        blurRadius: 0,
                      ),
                    ]
                  : null,
            ),
            child: isSelected
                ? const Icon(Icons.check, size: 14, color: Colors.white)
                : null,
          ),
        );
      }).toList(),
    );
  }
}
