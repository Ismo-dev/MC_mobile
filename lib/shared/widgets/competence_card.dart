import 'package:flutter/material.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/widgets/app_card.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/status_badge.dart';
import 'package:mlc_mobile/features/competences/domain/citoyen_competence.dart';
import 'package:mlc_mobile/shared/widgets/etat_badge.dart';

/// Carte de compétence (listes, accueil, passeport, profil anonymisé) : nom, secteur, niveau en points,
/// tampon d'état et barre d'avancement de la vérification.
class CompetenceCard extends StatelessWidget {
  const CompetenceCard({super.key, required this.item, this.onTap});
  final CitoyenCompetence item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AppCard(
      onTap: onTap,
      semanticLabel:
          '${item.competenceNom}, niveau ${item.niveau.label}, ${item.etat.label}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.competenceNom,
                      style: text.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (item.secteurNom != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        item.secteurNom!,
                        style: text.bodySmall?.copyWith(color: AppColors.muted),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpace.xs),
              EtatBadge(item.etat),
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          Row(
            children: [
              NiveauPoints(item.niveau),
              const SizedBox(width: AppSpace.xs),
              Text(
                item.niveau.label,
                style: text.labelMedium?.copyWith(color: AppColors.muted),
              ),
              const Spacer(),
              if (item.nombrePreuves > 0) ...[
                const Icon(AppIcons.preuves, size: 16, color: AppColors.muted),
                const SizedBox(width: 4),
                Text(
                  '${item.nombrePreuves}',
                  style: text.labelMedium?.copyWith(color: AppColors.muted),
                ),
              ],
              if (onTap != null) ...[
                const SizedBox(width: AppSpace.xs),
                const Icon(AppIcons.chevron, color: AppColors.muted, size: 20),
              ],
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: item.etat.progression,
              minHeight: 4,
              backgroundColor: AppColors.mist,
              color: item.etat == EtatCompetence.testee
                  ? AppColors.gold
                  : badgeColors(etatTone(item.etat)).$2,
              semanticsLabel: 'Avancement de la vérification',
            ),
          ),
        ],
      ),
    );
  }
}

/// Niveau en trois points (débutant, intermédiaire, expert), comme une échelle.
class NiveauPoints extends StatelessWidget {
  const NiveauPoints(this.niveau, {super.key});
  final Niveau niveau;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < Niveau.values.length; i++) ...[
          if (i > 0) const SizedBox(width: 3),
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i <= niveau.index ? AppColors.gold : AppColors.border,
            ),
          ),
        ],
      ],
    ),
  );
}
