import 'package:flutter/material.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/core/widgets/stamp_badge.dart';
import 'package:mlc_mobile/core/widgets/status_badge.dart';
import 'package:mlc_mobile/features/validations/domain/validation_statut.dart';

/// Couleur d'accent d'un statut de validation : seul endroit où elle est décidée (rouge = rejet uniquement).
Color validationAccentColor(ValidationStatut statut) => switch (statut) {
  ValidationStatut.approuvee => AppColors.green,
  ValidationStatut.enAttente => AppColors.gold,
  ValidationStatut.rejetee => AppColors.error,
};

IconData validationIcon(ValidationStatut statut) => switch (statut) {
  ValidationStatut.approuvee => Icons.verified_rounded,
  ValidationStatut.enAttente => Icons.hourglass_top_rounded,
  ValidationStatut.rejetee => Icons.cancel_outlined,
};

/// Tampon du statut d'une validation (icône + libellé).
class ValidationStatusBadge extends StatelessWidget {
  const ValidationStatusBadge(this.statut, {super.key, this.large = false});
  final ValidationStatut statut;
  final bool large;

  @override
  Widget build(BuildContext context) => StampBadge(
    label: statut.label,
    icon: validationIcon(statut),
    large: large,
    tone: switch (statut) {
      ValidationStatut.approuvee => BadgeTone.success,
      ValidationStatut.enAttente => BadgeTone.accent,
      ValidationStatut.rejetee => BadgeTone.error,
    },
  );
}
