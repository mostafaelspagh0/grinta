import 'package:flutter/material.dart';

@immutable
class GritColors extends ThemeExtension<GritColors> {
  const GritColors({
    required this.bg,
    required this.surface,
    required this.surfaceVariant,
    required this.surfaceContainer,
    required this.surfaceContainerLow,
    required this.surfaceContainerHigh,
    required this.outlineVariant,
    required this.outline,
    required this.onBg,
    required this.onSurface,
    required this.onSurfaceVariant,
  });

  final Color bg;
  final Color surface;
  final Color surfaceVariant;
  final Color surfaceContainer;
  final Color surfaceContainerLow;
  final Color surfaceContainerHigh;
  final Color outlineVariant;
  final Color outline;
  final Color onBg;
  final Color onSurface;
  final Color onSurfaceVariant;

  // Semantic tokens — same in both themes
  static const primary = Color(0xFF16140F);
  static const onPrimary = Color(0xFFFFFFFF);
  static const error = Color(0xFFC93838);
  static const streakOrange = Color(0xFFE9772B);

  static const light = GritColors(
    bg: Color(0xFFF6F4F0),
    surface: Color(0xFFFFFFFF),
    surfaceVariant: Color(0xFFE5E1DA),
    surfaceContainer: Color(0xFFF1EDE7),
    surfaceContainerLow: Color(0xFFF7F3EE),
    surfaceContainerHigh: Color(0xFFEBE7E0),
    outlineVariant: Color(0xFFD6D2CB),
    outline: Color(0xFF8A857D),
    onBg: Color(0xFF1A1916),
    onSurface: Color(0xFF1A1916),
    onSurfaceVariant: Color(0xFF52504C),
  );

  static const dark = GritColors(
    bg: Color(0xFF0D0C0A),
    surface: Color(0xFF1C1A17),
    surfaceVariant: Color(0xFF2A2724),
    surfaceContainer: Color(0xFF232119),
    surfaceContainerLow: Color(0xFF1F1D1A),
    surfaceContainerHigh: Color(0xFF302E2A),
    outlineVariant: Color(0xFF3D3B36),
    outline: Color(0xFF6B6862),
    onBg: Color(0xFFF4F1EC),
    onSurface: Color(0xFFF4F1EC),
    onSurfaceVariant: Color(0xFFA9A5A0),
  );

  static GritColors of(BuildContext context) =>
      Theme.of(context).extension<GritColors>()!;

  @override
  GritColors copyWith({
    Color? bg,
    Color? surface,
    Color? surfaceVariant,
    Color? surfaceContainer,
    Color? surfaceContainerLow,
    Color? surfaceContainerHigh,
    Color? outlineVariant,
    Color? outline,
    Color? onBg,
    Color? onSurface,
    Color? onSurfaceVariant,
  }) => GritColors(
    bg: bg ?? this.bg,
    surface: surface ?? this.surface,
    surfaceVariant: surfaceVariant ?? this.surfaceVariant,
    surfaceContainer: surfaceContainer ?? this.surfaceContainer,
    surfaceContainerLow: surfaceContainerLow ?? this.surfaceContainerLow,
    surfaceContainerHigh: surfaceContainerHigh ?? this.surfaceContainerHigh,
    outlineVariant: outlineVariant ?? this.outlineVariant,
    outline: outline ?? this.outline,
    onBg: onBg ?? this.onBg,
    onSurface: onSurface ?? this.onSurface,
    onSurfaceVariant: onSurfaceVariant ?? this.onSurfaceVariant,
  );

  @override
  GritColors lerp(ThemeExtension<GritColors>? other, double t) {
    if (other is! GritColors) return this;
    return GritColors(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceVariant: Color.lerp(surfaceVariant, other.surfaceVariant, t)!,
      surfaceContainer: Color.lerp(surfaceContainer, other.surfaceContainer, t)!,
      surfaceContainerLow: Color.lerp(surfaceContainerLow, other.surfaceContainerLow, t)!,
      surfaceContainerHigh: Color.lerp(surfaceContainerHigh, other.surfaceContainerHigh, t)!,
      outlineVariant: Color.lerp(outlineVariant, other.outlineVariant, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      onBg: Color.lerp(onBg, other.onBg, t)!,
      onSurface: Color.lerp(onSurface, other.onSurface, t)!,
      onSurfaceVariant: Color.lerp(onSurfaceVariant, other.onSurfaceVariant, t)!,
    );
  }
}

extension GritColorsX on BuildContext {
  GritColors get colors => GritColors.of(this);
}

class HabitTagColor {
  final Color bg;
  final Color soft;
  final Color text;

  const HabitTagColor({
    required this.bg,
    required this.soft,
    required this.text,
  });

  static const emerald = HabitTagColor(bg: Color(0xFF10B981), soft: Color(0xFFD1FAE5), text: Color(0xFF047857));
  static const cobalt = HabitTagColor(bg: Color(0xFF3B82F6), soft: Color(0xFFDBEAFE), text: Color(0xFF1E40AF));
  static const violet = HabitTagColor(bg: Color(0xFF8B5CF6), soft: Color(0xFFEDE9FE), text: Color(0xFF5B21B6));
  static const rose = HabitTagColor(bg: Color(0xFFF43F5E), soft: Color(0xFFFFE4E6), text: Color(0xFF9F1239));
  static const amber = HabitTagColor(bg: Color(0xFFF59E0B), soft: Color(0xFFFEF3C7), text: Color(0xFF92400E));
  static const teal = HabitTagColor(bg: Color(0xFF14B8A6), soft: Color(0xFFCCFBF1), text: Color(0xFF115E59));
  static const slate = HabitTagColor(bg: Color(0xFF475569), soft: Color(0xFFE2E8F0), text: Color(0xFF334155));
  static const pink = HabitTagColor(bg: Color(0xFFEC4899), soft: Color(0xFFFCE7F3), text: Color(0xFF9D174D));
  static const lime = HabitTagColor(bg: Color(0xFF84CC16), soft: Color(0xFFECFCCB), text: Color(0xFF3F6212));
  static const indigo = HabitTagColor(bg: Color(0xFF6366F1), soft: Color(0xFFE0E7FF), text: Color(0xFF3730A3));

  static const all = [emerald, cobalt, violet, rose, amber, teal, slate, pink, lime, indigo];

  static HabitTagColor fromName(String name) => switch (name) {
    'cobalt' => cobalt,
    'violet' => violet,
    'rose' => rose,
    'amber' => amber,
    'teal' => teal,
    'slate' => slate,
    'pink' => pink,
    'lime' => lime,
    'indigo' => indigo,
    _ => emerald,
  };
}
