import 'package:flutter/material.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/core/widgets/stamp_badge.dart';
import 'package:mlc_mobile/core/widgets/status_badge.dart';
import 'package:mlc_mobile/features/competences/domain/citoyen_competence.dart';

/// Couleur d'accent (liseré de carte) d'un état de compétence : seul endroit où elle est décidée.
Color etatAccentColor(EtatCompetence etat) => switch (etat) {
  EtatCompetence.validee => AppColors.green,
  EtatCompetence.testee => AppColors.gold,
  EtatCompetence.enCours || EtatCompetence.aRevalider => AppColors.goldSoft,
  EtatCompetence.rejetee => AppColors.error,
  EtatCompetence.nonVerifiee => AppColors.border,
};

BadgeTone etatTone(EtatCompetence etat) => switch (etat) {
  EtatCompetence.validee => BadgeTone.success,
  EtatCompetence.testee ||
  EtatCompetence.enCours ||
  EtatCompetence.aRevalider => BadgeTone.accent,
  EtatCompetence.rejetee => BadgeTone.error,
  EtatCompetence.nonVerifiee => BadgeTone.neutral,
};

IconData etatIcon(EtatCompetence etat) => switch (etat) {
  EtatCompetence.validee => Icons.verified_rounded,
  EtatCompetence.testee => Icons.task_alt_rounded,
  EtatCompetence.enCours => Icons.hourglass_top_rounded,
  EtatCompetence.aRevalider => Icons.update_rounded,
  EtatCompetence.rejetee => Icons.cancel_outlined,
  EtatCompetence.nonVerifiee => Icons.radio_button_unchecked_rounded,
};

/// Tampon d'état d'une compétence (icône + libellé, jamais la couleur seule).
class EtatBadge extends StatelessWidget {
  const EtatBadge(this.etat, {super.key, this.large = false});
  final EtatCompetence etat;
  final bool large;

  @override
  Widget build(BuildContext context) => StampBadge(
    label: etat.label,
    icon: etatIcon(etat),
    tone: etatTone(etat),
    large: large,
  );
}
