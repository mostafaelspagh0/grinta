import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../src/theme/grit_colors.dart';

class GritTheme {
  GritTheme._();

  /// Native-feeling page transitions per platform.
  /// iOS / macOS get the Cupertino slide + edge swipe-back gesture; Android
  /// uses the predictive-back transition (falls back to zoom on older OSes).
  static const PageTransitionsTheme _transitions = PageTransitionsTheme(
    builders: {
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
      TargetPlatform.fuchsia: ZoomPageTransitionsBuilder(),
      TargetPlatform.linux: ZoomPageTransitionsBuilder(),
      TargetPlatform.windows: ZoomPageTransitionsBuilder(),
    },
  );

  static ThemeData get light {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: GritColors.light.bg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: GritColors.primary,
        brightness: Brightness.light,
        surface: GritColors.light.surface,
        onSurface: GritColors.light.onSurface,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: GritColors.light.bg,
        foregroundColor: GritColors.light.onBg,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: GoogleFonts.manrope(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: GritColors.light.onBg,
        ),
      ),
      textTheme: GoogleFonts.interTextTheme(base.textTheme).copyWith(
        displayLarge: GoogleFonts.manrope(fontWeight: FontWeight.w800),
        displayMedium: GoogleFonts.manrope(fontWeight: FontWeight.w800),
        displaySmall: GoogleFonts.manrope(fontWeight: FontWeight.w800),
        headlineLarge: GoogleFonts.manrope(fontWeight: FontWeight.w700),
        headlineMedium: GoogleFonts.manrope(fontWeight: FontWeight.w700),
        headlineSmall: GoogleFonts.manrope(fontWeight: FontWeight.w700),
        titleLarge: GoogleFonts.manrope(fontWeight: FontWeight.w700),
        titleMedium: GoogleFonts.manrope(fontWeight: FontWeight.w600),
        titleSmall: GoogleFonts.manrope(fontWeight: FontWeight.w600),
      ),
      dividerTheme: DividerThemeData(color: GritColors.light.outlineVariant),
      cardTheme: CardThemeData(
        color: GritColors.light.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: GritColors.light.outlineVariant),
        ),
      ),
      pageTransitionsTheme: _transitions,
      extensions: const [GritColors.light],
    );
  }

  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: GritColors.dark.bg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: GritColors.primary,
        brightness: Brightness.dark,
        surface: GritColors.dark.surface,
        onSurface: GritColors.dark.onSurface,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: GritColors.dark.bg,
        foregroundColor: GritColors.dark.onBg,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: GoogleFonts.manrope(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: GritColors.dark.onBg,
        ),
      ),
      textTheme: GoogleFonts.interTextTheme(base.textTheme).copyWith(
        displayLarge: GoogleFonts.manrope(fontWeight: FontWeight.w800),
        displayMedium: GoogleFonts.manrope(fontWeight: FontWeight.w800),
        displaySmall: GoogleFonts.manrope(fontWeight: FontWeight.w800),
        headlineLarge: GoogleFonts.manrope(fontWeight: FontWeight.w700),
        headlineMedium: GoogleFonts.manrope(fontWeight: FontWeight.w700),
        headlineSmall: GoogleFonts.manrope(fontWeight: FontWeight.w700),
        titleLarge: GoogleFonts.manrope(fontWeight: FontWeight.w700),
        titleMedium: GoogleFonts.manrope(fontWeight: FontWeight.w600),
        titleSmall: GoogleFonts.manrope(fontWeight: FontWeight.w600),
      ),
      cardTheme: CardThemeData(
        color: GritColors.dark.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: GritColors.dark.outlineVariant),
        ),
      ),
      dividerTheme: DividerThemeData(color: GritColors.dark.outlineVariant),
      pageTransitionsTheme: _transitions,
      extensions: const [GritColors.dark],
    );
  }
}
