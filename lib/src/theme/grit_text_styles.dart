import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'grit_colors.dart';

class GritTextStyles {
  GritTextStyles._();

  // --- Display / Headings: Manrope ---

  static TextStyle get displayLarge => GoogleFonts.manrope(
    fontSize: 32,
    fontWeight: FontWeight.w800,
    color: GritColors.light.onSurface,
    height: 1.2,
  );

  static TextStyle get displayMedium => GoogleFonts.manrope(
    fontSize: 26,
    fontWeight: FontWeight.w800,
    color: GritColors.light.onSurface,
    height: 1.25,
  );

  static TextStyle get headingLarge => GoogleFonts.manrope(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: GritColors.light.onSurface,
    height: 1.3,
  );

  static TextStyle get headingMedium => GoogleFonts.manrope(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: GritColors.light.onSurface,
    height: 1.35,
  );

  static TextStyle get headingSmall => GoogleFonts.manrope(
    fontSize: 13,
    fontWeight: FontWeight.w700,
    color: GritColors.light.onSurface,
    height: 1.4,
  );

  static TextStyle get labelLarge => GoogleFonts.manrope(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: GritColors.light.onSurface,
    height: 1.4,
  );

  // --- Body: Inter ---

  static TextStyle get bodyLarge => GoogleFonts.inter(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: GritColors.light.onSurface,
    height: 1.5,
  );

  static TextStyle get bodyMedium => GoogleFonts.inter(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: GritColors.light.onSurface,
    height: 1.5,
  );

  static TextStyle get bodySmall => GoogleFonts.inter(
    fontSize: 11,
    fontWeight: FontWeight.w400,
    color: GritColors.light.onSurfaceVariant,
    height: 1.5,
  );

  static TextStyle get caption => GoogleFonts.inter(
    fontSize: 10,
    fontWeight: FontWeight.w600,
    color: GritColors.light.onSurfaceVariant,
    letterSpacing: 0.5,
    height: 1.4,
  );

  static TextStyle get labelSmall => GoogleFonts.inter(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: GritColors.light.onSurfaceVariant,
    height: 1.4,
  );
}
