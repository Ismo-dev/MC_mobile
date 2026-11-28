import 'package:flutter/material.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/widgets/app_card.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/status_badge.dart';

/// Ligne d'expérience : pavé de l'année de début (serif), poste, employeur, période, badges.
/// Paramètres simples : indépendante du modèle Experience.
class ExperienceTile extends StatelessWidget {
  const ExperienceTile({
    super.key,
    required this.titre,
    required this.periodLabel,
    this.entreprise,
    this.annee,
    this.enCours = false,
    this.reconversion = false,
    this.onTap,
  });
  final String titre;
  final String periodLabel;
  final String? entreprise;

  /// Année de début, affichée dans le pavé de gauche.
  final int? annee;
  final bool enCours;
  final bool reconversion;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AppCard(
      onTap: onTap,
      semanticLabel:
          '$titre${entreprise == null ? '' : ', $entreprise'}, $periodLabel',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: enCours ? AppColors.greenSoft : AppColors.mist,
              borderRadius: BorderRadius.circular(16),
            ),
            child: annee == null
                ? Icon(
                    AppIcons.experiences,
                    color: enCours ? AppColors.green : AppColors.muted,
                  )
                : Text(
                    '$annee',
                    style: text.titleMedium?.copyWith(
                      color: enCours ? AppColors.green : AppColors.anthracite,
                      fontFamily: 'Fraunces',
                    ),
                  ),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titre, style: text.titleMedium),
                if (entreprise != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    entreprise!,
                    style: text.bodyMedium?.copyWith(
                      color: AppColors.anthracite,
                    ),
                  ),
                ],
                const SizedBox(height: 2),
                Text(
                  periodLabel,
                  style: text.bodySmall?.copyWith(color: AppColors.muted),
                ),
                if (enCours || reconversion) ...[
                  const SizedBox(height: AppSpace.xs),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      if (enCours)
                        const StatusBadge(
                          label: 'En cours',
                          tone: BadgeTone.success,
                        ),
                      if (reconversion)
                        const StatusBadge(
                          label: 'Reconversion',
                          tone: BadgeTone.accent,
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (onTap != null)
            const Padding(
              padding: EdgeInsets.only(top: 16),
              child: Icon(AppIcons.chevron, color: AppColors.muted),
            ),
        ],
      ),
    );
  }
}
