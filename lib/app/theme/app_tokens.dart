import 'package:flutter/widgets.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';

/// Espacements sur une grille de 4 dp. Tout écart à cette échelle doit être justifié.
class AppSpace {
  const AppSpace._();
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  /// Marge latérale des écrans (téléphone). Les tablettes centrent le contenu à [contentMaxWidth].
  static const double gutter = 20;
  static const double contentMaxWidth = 640;

  /// Marge latérale qui centre une colonne de [contentMaxWidth] sur grand écran (jamais moins que [gutter]).
  static double inset(
    BuildContext context, {
    double maxWidth = contentMaxWidth,
  }) {
    final w = MediaQuery.sizeOf(context).width;
    return w > maxWidth + 2 * gutter ? (w - maxWidth) / 2 : gutter;
  }
}

/// Tailles d'icônes (une seule famille : Material Symbols arrondis, contour).
class AppIconSize {
  const AppIconSize._();
  static const double sm = 18;
  static const double md = 22;
  static const double lg = 28;
  static const double xl = 40;
}

/// Durées et courbes : courtes, la sortie plus rapide que l'entrée.
class AppMotion {
  const AppMotion._();
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration base = Duration(milliseconds: 220);
  static const Duration slow = Duration(milliseconds: 320);
  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;

  /// Décalage entre deux éléments d'une liste qui apparaissent l'un après l'autre (plafonné).
  static Duration stagger(int index) =>
      Duration(milliseconds: 40 * (index < 8 ? index : 8));
}

/// Ombres très douces et neutres : elles détachent les cartes blanches du fond blanc.
class AppShadow {
  const AppShadow._();
  static const List<BoxShadow> card = [
    BoxShadow(color: Color(0x0A1A1F21), blurRadius: 14, offset: Offset(0, 2)),
  ];
  static const List<BoxShadow> raised = [
    BoxShadow(color: Color(0x121A1F21), blurRadius: 24, offset: Offset(0, 6)),
  ];
}

/// Dégradés de la charte (vert profond), pour les couvertures et en-têtes.
class AppGradients {
  const AppGradients._();
  static const LinearGradient cover = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.green, AppColors.greenDark],
  );
}
