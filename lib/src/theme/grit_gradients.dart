import 'package:flutter/material.dart';

/// Vibrant gradient palette used across cards, badges, and accent surfaces.
class GritGradients {
  GritGradients._();

  // Hero gradients — used on big cards / progress / level
  static const sunrise = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF7E5F), Color(0xFFFEB47B), Color(0xFFFFD66B)],
    stops: [0.0, 0.55, 1.0],
  );

  static const cosmic = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF7C3AED), Color(0xFFDB2777), Color(0xFFF59E0B)],
    stops: [0.0, 0.55, 1.0],
  );

  static const ocean = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF06B6D4), Color(0xFF3B82F6), Color(0xFF8B5CF6)],
    stops: [0.0, 0.55, 1.0],
  );

  static const aurora = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF10B981), Color(0xFF06B6D4), Color(0xFF8B5CF6)],
    stops: [0.0, 0.55, 1.0],
  );

  static const ember = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFEF4444), Color(0xFFF59E0B)],
  );

  static const meadow = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF34D399), Color(0xFF10B981), Color(0xFF059669)],
  );

  /// Subtle background wash for the main scaffold.
  static const skyWash = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFFF1E6), Color(0xFFFDE7F3), Color(0xFFE0E7FF)],
    stops: [0.0, 0.5, 1.0],
  );

  static const skyWashDark = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF1A0F2E), Color(0xFF0F1729), Color(0xFF0A0E1A)],
    stops: [0.0, 0.5, 1.0],
  );

  /// Map a habit color name to a complementary gradient pair.
  static LinearGradient forHabitColor(String name) => switch (name) {
    'cobalt' => const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF60A5FA), Color(0xFF2563EB)],
    ),
    'violet' => const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFA78BFA), Color(0xFF7C3AED)],
    ),
    'rose' => const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFFB7185), Color(0xFFE11D48)],
    ),
    'amber' => const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFFBBF24), Color(0xFFF59E0B)],
    ),
    'teal' => const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF2DD4BF), Color(0xFF0D9488)],
    ),
    'slate' => const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF64748B), Color(0xFF334155)],
    ),
    'pink' => const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFF472B6), Color(0xFFDB2777)],
    ),
    'lime' => const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFA3E635), Color(0xFF65A30D)],
    ),
    'indigo' => const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF818CF8), Color(0xFF4338CA)],
    ),
    _ => const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF34D399), Color(0xFF059669)],
    ),
  };
}
