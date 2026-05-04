import 'package:flutter/material.dart';

/// Maps common string names to Material [IconData].
class GritIcons {
  GritIcons._();

  static const _map = <String, IconData>{
    'fitness_center': Icons.fitness_center,
    'directions_run': Icons.directions_run,
    'self_improvement': Icons.self_improvement,
    'water_drop': Icons.water_drop,
    'book': Icons.book,
    'bed': Icons.bed,
    'restaurant': Icons.restaurant,
    'favorite': Icons.favorite,
    'star': Icons.star,
    'school': Icons.school,
    'music_note': Icons.music_note,
    'brush': Icons.brush,
    'code': Icons.code,
    'savings': Icons.savings,
    'eco': Icons.eco,
    'pets': Icons.pets,
    'local_cafe': Icons.local_cafe,
    'nights_stay': Icons.nights_stay,
    'wb_sunny': Icons.wb_sunny,
    'timer': Icons.timer,
    'check_circle': Icons.check_circle,
    'trending_up': Icons.trending_up,
    'emoji_events': Icons.emoji_events,
    'psychology': Icons.psychology,
    'sports': Icons.sports,
    'add_task': Icons.add_task,
    'task_alt': Icons.task_alt,
  };

  static IconData fromName(String name) =>
      _map[name] ?? Icons.radio_button_unchecked;
}
