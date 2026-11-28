import 'package:flutter/material.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/utils/date_format.dart';
import 'package:mlc_mobile/core/widgets/app_card.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/progress_ring.dart';
import 'package:mlc_mobile/core/widgets/stamp_badge.dart';
import 'package:mlc_mobile/core/widgets/status_badge.dart';
import 'package:mlc_mobile/features/organisation/domain/organisation_models.dart';

/// Tampon d'état d'un besoin (icône + libellé).
class StatutBesoinBadge extends StatelessWidget {
  const StatutBesoinBadge(this.statut, {super.key});
  final StatutBesoin statut;

  @override
  Widget build(BuildContext context) => switch (statut) {
    StatutBesoin.ouvert => StampBadge(
      label: statut.label,
      icon: Icons.campaign_rounded,
      tone: BadgeTone.success,
    ),
    StatutBesoin.brouillon => StampBadge(
      label: statut.label,
      icon: AppIcons.edit,
      tone: BadgeTone.accent,
    ),
    StatutBesoin.cloture => StampBadge(
      label: statut.label,
      icon: Icons.task_alt_rounded,
    ),
  };
}

/// Carte d'un besoin : titre, état, compétences recherchées, zone et période.
class BesoinCard extends StatelessWidget {
  const BesoinCard({super.key, required this.besoin, this.onTap});
  final Besoin besoin;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final b = besoin;
    final competences = b.competences.map((c) => c.competenceNom).toList();
    return AppCard(
      onTap: onTap,
      accentColor: b.statut == StatutBesoin.ouvert ? AppColors.green : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  b.titre,
                  style: text.titleMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpace.xs),
              StatutBesoinBadge(b.statut),
            ],
          ),
          if (competences.isNotEmpty) ...[
            const SizedBox(height: AppSpace.xs),
            Text(
              competences.join(' · '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: text.bodyMedium,
            ),
          ],
          const SizedBox(height: AppSpace.sm),
          Wrap(
            spacing: AppSpace.md,
            runSpacing: AppSpace.xxs,
            children: [
              _Info(icon: AppIcons.location, label: b.zone),
              _Info(
                icon: AppIcons.person,
                label: '${b.postes} poste${b.postes > 1 ? 's' : ''}',
              ),
              if (b.dateFin != null)
                _Info(
                  icon: AppIcons.calendar,
                  label: 'Jusqu’au ${formatDateFr(b.dateFin!)}',
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 16, color: AppColors.muted),
      const SizedBox(width: 4),
      Text(
        label,
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: AppColors.muted),
      ),
    ],
  );
}

/// Talent suggéré pour un besoin : score, compétences trouvées ou manquantes, détail du calcul.
class CorrespondanceCard extends StatelessWidget {
  const CorrespondanceCard({
    super.key,
    required this.correspondance,
    required this.rang,
    this.onTap,
  });
  final CorrespondanceTalent correspondance;
  final int rang;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final c = correspondance;
    final t = c.talent;
    final lieu = [
      t?.communeName,
      t?.regionName,
    ].whereType<String>().where((s) => s.isNotEmpty).join(', ');
    return AppCard(
      onTap: onTap,
      semanticLabel: 'Talent $rang, correspondance ${c.score} sur 100',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ProgressRing(value: c.score / 100, size: 52, label: '${c.score}'),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Talent n° $rang', style: text.titleMedium),
                    if (lieu.isNotEmpty)
                      Text(
                        lieu,
                        style: text.labelMedium?.copyWith(
                          color: AppColors.muted,
                        ),
                      ),
                    if (t != null)
                      Text(
                        t.availability.label,
                        style: text.labelMedium?.copyWith(
                          color: AppColors.goldDeep,
                        ),
                      ),
                  ],
                ),
              ),
              const Icon(AppIcons.chevron, color: AppColors.muted),
            ],
          ),
          if (c.correspondantes.isNotEmpty || c.manquantes.isNotEmpty) ...[
            const SizedBox(height: AppSpace.sm),
            Wrap(
              spacing: AppSpace.xxs,
              runSpacing: AppSpace.xxs,
              children: [
                for (final nom in c.correspondantes)
                  StampBadge(
                    label: nom,
                    icon: AppIcons.check,
                    tone: BadgeTone.success,
                  ),
                for (final nom in c.manquantes)
                  StampBadge(label: nom, icon: AppIcons.close),
              ],
            ),
          ],
          const SizedBox(height: AppSpace.sm),
          _Criteres(c),
        ],
      ),
    );
  }
}

/// Les quatre critères du score, chacun sur 100 (pondérés 40/30/20/10).
class _Criteres extends StatelessWidget {
  const _Criteres(this.c);
  final CorrespondanceTalent c;

  @override
  Widget build(BuildContext context) {
    final criteres = [
      ('Compétences', c.scoreCompetences),
      ('Vérification', c.scoreVerification),
      ('Proximité', c.scoreProximite),
      ('Expérience', c.scoreExperience),
    ];
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        for (final (nom, valeur) in criteres)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              children: [
                SizedBox(
                  width: 92,
                  child: Text(
                    nom,
                    style: text.labelSmall?.copyWith(color: AppColors.muted),
                  ),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: valeur.clamp(0, 100) / 100,
                      minHeight: 6,
                      color: AppColors.green,
                      backgroundColor: AppColors.greenSoft,
                    ),
                  ),
                ),
                SizedBox(
                  width: 36,
                  child: Text(
                    '$valeur',
                    textAlign: TextAlign.end,
                    style: text.labelSmall,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
