import 'package:flutter/material.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_theme.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/widgets/app_card.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/features/validations/domain/validation_statut.dart';
import 'package:mlc_mobile/shared/widgets/validation_status_badge.dart';

/// Ligne de validation (liste, fiche compétence). Avec [competenceNom] : titre = compétence, sous-titre = type.
class ValidationTile extends StatelessWidget {
  const ValidationTile({
    super.key,
    required this.typeLabel,
    required this.statut,
    required this.dateLabel,
    this.competenceNom,
    this.validateurLabel,
    this.onTap,
  });
  final String typeLabel;
  final ValidationStatut statut;
  final String dateLabel;
  final String? competenceNom;
  final String? validateurLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final couleur = validationAccentColor(statut);
    return AppCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: couleur.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(AppRadius.field),
            ),
            child: Icon(
              AppIcons.validations,
              color: statut == ValidationStatut.enAttente
                  ? AppColors.goldDeep
                  : couleur,
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  competenceNom ?? typeLabel,
                  style: text.titleSmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (competenceNom != null)
                  Text(typeLabel, style: text.bodySmall),
                if (validateurLabel != null)
                  Text(
                    validateurLabel!,
                    style: text.bodySmall?.copyWith(color: AppColors.muted),
                  ),
                const SizedBox(height: AppSpace.xxs),
                Text(
                  dateLabel,
                  style: text.labelSmall?.copyWith(color: AppColors.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.xs),
          ValidationStatusBadge(statut),
        ],
      ),
    );
  }
}
