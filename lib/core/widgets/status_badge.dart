import 'package:flutter/material.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';

/// Or = confiance/progression ; vert = acquis ; rouge = erreur/rejet uniquement.
enum BadgeTone { neutral, accent, success, error }

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.tone = BadgeTone.neutral,
  });
  final String label;
  final BadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = badgeColors(tone);
    // Garde sa largeur naturelle même dans une colonne étirée.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: fg, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

/// Couleurs (fond, texte) d'une tonalité : contraste du texte ≥ 4,5:1 sur son fond.
(Color, Color) badgeColors(BadgeTone tone) => switch (tone) {
  BadgeTone.neutral => (AppColors.mist, AppColors.anthracite),
  BadgeTone.accent => (AppColors.goldSoft, AppColors.goldDeep),
  BadgeTone.success => (AppColors.greenSoft, AppColors.green),
  BadgeTone.error => (AppColors.errorSoft, AppColors.error),
};
