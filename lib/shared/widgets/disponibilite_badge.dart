import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:mlc_mobile/core/widgets/status_badge.dart';
import 'package:mlc_mobile/features/passport/domain/passport_models.dart';

/// Seul endroit qui décide de la couleur d'une disponibilité (passeport, résultats de recherche).
class DisponibiliteBadge extends StatelessWidget {
  const DisponibiliteBadge(this.value, {super.key});
  final Disponibilite value;

  @override
  Widget build(BuildContext context) => StatusBadge(
    label: value.label,
    tone: switch (value) {
      Disponibilite.disponible => BadgeTone.success,
      Disponibilite.bientot => BadgeTone.accent,
      Disponibilite.indisponible => BadgeTone.neutral,
    },
  );
}

/// Pastille de couleur d'une disponibilité sur fond sombre (couverture) : vert clair, or, gris.
Color disponibiliteColor(Disponibilite value) => switch (value) {
  Disponibilite.disponible => const Color(0xFF7BD389),
  Disponibilite.bientot => AppColors.gold,
  Disponibilite.indisponible => const Color(0xFFB8C0BC),
};
