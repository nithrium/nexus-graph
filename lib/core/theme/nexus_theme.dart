import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class NexusColors {
  static const Color obsidian = Color(0xFF070B14);
  static const Color surfaceDark = Color(0xFF0D1526);
  static const Color cardDark = Color(0xFF131E36);
  static const Color cardElevated = Color(0xFF192642);
  static const Color borderSubtle = Color(0xFF223052);

  static const Color cyan = Color(0xFF00E5FF);
  static const Color violet = Color(0xFF8B5CF6);
  static const Color emerald = Color(0xFF10B981);
  static const Color amber = Color(0xFFF59E0B);
  static const Color rose = Color(0xFFF43F5E);
  static const Color sky = Color(0xFF38BDF8);

  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);
}

class NexusTheme {
  static ThemeData dark() {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: NexusColors.obsidian,
      colorScheme: const ColorScheme.dark(
        primary: NexusColors.cyan,
        secondary: NexusColors.violet,
        tertiary: NexusColors.emerald,
        surface: NexusColors.surfaceDark,
        error: NexusColors.rose,
        onPrimary: NexusColors.obsidian,
        onSecondary: NexusColors.textPrimary,
        onSurface: NexusColors.textPrimary,
      ),
      textTheme: GoogleFonts.interTextTheme(base.textTheme).apply(
        bodyColor: NexusColors.textPrimary,
        displayColor: NexusColors.textPrimary,
      ),
      cardTheme: CardThemeData(
        color: NexusColors.cardDark,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: NexusColors.borderSubtle, width: 1),
        ),
      ),
      dividerColor: NexusColors.borderSubtle,
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: NexusColors.cardElevated,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: NexusColors.borderSubtle),
        ),
        textStyle: GoogleFonts.inter(
          color: NexusColors.textPrimary,
          fontSize: 12,
        ),
      ),
    );
  }

  static TextStyle display(double size, {FontWeight weight = FontWeight.w700, Color? color}) {
    return GoogleFonts.spaceGrotesk(
      fontSize: size,
      fontWeight: weight,
      color: color ?? NexusColors.textPrimary,
      letterSpacing: -0.4,
    );
  }

  static TextStyle mono(double size, {FontWeight weight = FontWeight.w500, Color? color}) {
    return GoogleFonts.jetBrainsMono(
      fontSize: size,
      fontWeight: weight,
      color: color ?? NexusColors.cyan,
    );
  }
}
