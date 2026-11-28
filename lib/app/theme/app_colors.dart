import 'package:flutter/material.dart';

/// Palette de la charte (vert profond et or) posée sur un fond blanc :
/// le vert et l'or sont des accents, jamais de grands aplats.
class AppColors {
  const AppColors._();
  static const Color green = Color(0xFF0E4B36);
  static const Color greenDark = Color(0xFF0A3828);
  static const Color greenSoft = Color(0xFFE7F0EA);
  static const Color gold = Color(0xFFC09427);
  static const Color goldDeep = Color(0xFF86670F);
  static const Color goldSoft = Color(0xFFF7EFD8);

  /// Fond des écrans.
  static const Color surface = Color(0xFFFFFFFF);

  /// Fond des champs, puces et zones groupées (gris très clair, légèrement vert).
  static const Color mist = Color(0xFFF4F6F3);

  /// Cartes : blanches, détachées du fond par une ombre légère.
  static const Color card = Color(0xFFFFFFFF);

  /// Traits fins (séparateurs, contours discrets).
  static const Color border = Color(0xFFE6E9E4);
  static const Color anthracite = Color(0xFF1A1F21);
  static const Color muted = Color(0xFF6B7471);
  static const Color error = Color(0xFFC62828);
  static const Color errorSoft = Color(0xFFFCEAEA);
}
