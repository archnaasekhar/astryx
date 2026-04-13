import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ─── Wizard Mode (Base Focus) ─── warm gold, dreamy, light-leaning dark
class WizardPalette {
  static const background    = Color(0xFF0D0B08);
  static const backgroundAlt = Color(0xFF13100B);
  static const surface       = Color(0xFF1A1610);
  static const surfaceAlt    = Color(0xFF221D14);

  static const orbCore       = Color(0xFFF5C842);
  static const orbMid        = Color(0xFFD4922A);
  static const orbOuter      = Color(0xFF8B5E1A);
  static const orbGlow       = Color(0xFFF0B830);

  static const textPrimary   = Color(0xFFEDD98A);
  static const textSecondary = Color(0xFF8A7A52);
  static const textMuted     = Color(0xFF4A4232);

  static const accent        = Color(0xFFD4922A);
  static const chipBorder    = Color(0xFF3A3020);
  static const divider       = Color(0xFF2A2418);
}

// ─── Witch Mode (Deep Focus) ─── deep purple, intense, near-black
class WitchPalette {
  static const background    = Color(0xFF080610);
  static const backgroundAlt = Color(0xFF0D0A18);
  static const surface       = Color(0xFF120F1E);
  static const surfaceAlt    = Color(0xFF18142A);

  static const orbCore       = Color(0xFF9B6FD4);
  static const orbMid        = Color(0xFF5B2D9E);
  static const orbOuter      = Color(0xFF2A1060);
  static const orbGlow       = Color(0xFF7B4FC8);

  static const textPrimary   = Color(0xFFC4A8E8);
  static const textSecondary = Color(0xFF6A5288);
  static const textMuted     = Color(0xFF3A2C52);

  static const accent        = Color(0xFF7B4FC8);
  static const chipBorder    = Color(0xFF2A1E40);
  static const divider       = Color(0xFF1A1428);
}

class AstryxTheme {
  static ThemeData wizardTheme() {
    return _buildTheme(
      background: WizardPalette.background,
      surface: WizardPalette.surface,
      primary: WizardPalette.orbCore,
      textPrimary: WizardPalette.textPrimary,
    );
  }

  static ThemeData witchTheme() {
    return _buildTheme(
      background: WitchPalette.background,
      surface: WitchPalette.surface,
      primary: WitchPalette.orbCore,
      textPrimary: WitchPalette.textPrimary,
    );
  }

  static ThemeData _buildTheme({
    required Color background,
    required Color surface,
    required Color primary,
    required Color textPrimary,
  }) {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      colorScheme: ColorScheme.dark(
        surface: surface,
        primary: primary,
        onPrimary: Colors.black,
        onSurface: textPrimary,
      ),
      textTheme: GoogleFonts.jostTextTheme(
        ThemeData.dark().textTheme,
      ).apply(
        bodyColor: textPrimary,
        displayColor: textPrimary,
      ),
      useMaterial3: true,
    );
  }

  // Title font — slightly mystical, editorial
  static TextStyle titleStyle({required bool isWitch}) {
    return GoogleFonts.cinzel(
      fontSize: 18,
      letterSpacing: 6,
      fontWeight: FontWeight.w400,
      color: isWitch ? WitchPalette.textPrimary : WizardPalette.textPrimary,
    );
  }

  static TextStyle timerStyle({required bool isWitch}) {
    return GoogleFonts.jost(
      fontSize: 52,
      fontWeight: FontWeight.w200,
      letterSpacing: 4,
      color: isWitch ? WitchPalette.textPrimary : WizardPalette.textPrimary,
      height: 1,
    );
  }

  static TextStyle labelStyle({required bool isWitch, double size = 11}) {
    return GoogleFonts.jost(
      fontSize: size,
      fontWeight: FontWeight.w400,
      letterSpacing: 2.5,
      color: isWitch ? WitchPalette.textSecondary : WizardPalette.textSecondary,
    );
  }

  static TextStyle statValueStyle({required bool isWitch}) {
    return GoogleFonts.jost(
      fontSize: 16,
      fontWeight: FontWeight.w300,
      letterSpacing: 1,
      color: isWitch ? WitchPalette.textPrimary : WizardPalette.textPrimary,
    );
  }
}
