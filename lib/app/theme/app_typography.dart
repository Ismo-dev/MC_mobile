import 'package:flutter/material.dart';

/// Deux familles seulement, embarquées dans assets/fonts (voir pubspec.yaml) :
/// - Fraunces : titres et chiffres (voix « document / passeport »)
/// - Plus Jakarta Sans : interface et texte courant (graisses 400, 500, 700)
class AppFonts {
  const AppFonts._();
  static const String display = 'Fraunces';
  static const String body = 'PlusJakartaSans';
}

class AppTypography {
  const AppTypography._();

  static TextStyle _display(double size, {double height = 1.15}) => TextStyle(
    fontFamily: AppFonts.display,
    fontSize: size,
    height: height,
    fontWeight: FontWeight.w600,
    // Fraunces est variable : graisse et « optical size » réglées pour l'écran.
    fontVariations: [
      const FontVariation('wght', 600),
      FontVariation('opsz', size.clamp(9, 144).toDouble()),
    ],
    letterSpacing: -0.3,
  );

  static TextStyle _body(
    double size, {
    FontWeight weight = FontWeight.w400,
    double height = 1.45,
  }) => TextStyle(
    fontFamily: AppFonts.body,
    fontSize: size,
    fontWeight: weight,
    height: height,
  );

  static TextTheme textTheme() => TextTheme(
    displayMedium: _display(40, height: 1.1),
    displaySmall: _display(32, height: 1.12),
    headlineMedium: _display(28),
    headlineSmall: _display(24),
    titleLarge: _display(20, height: 1.25),
    titleMedium: _body(16, weight: FontWeight.w700, height: 1.35),
    titleSmall: _body(15, weight: FontWeight.w500, height: 1.35),
    bodyLarge: _body(16, height: 1.55),
    bodyMedium: _body(15, height: 1.5),
    bodySmall: _body(13, height: 1.45),
    labelLarge: _body(15, weight: FontWeight.w700, height: 1.2),
    labelMedium: _body(13, weight: FontWeight.w500, height: 1.2),
    labelSmall: _body(12, weight: FontWeight.w500, height: 1.2),
  );
}
