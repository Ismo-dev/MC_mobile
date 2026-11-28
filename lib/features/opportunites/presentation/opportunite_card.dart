import 'package:flutter/material.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_theme.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/utils/date_format.dart';
import 'package:mlc_mobile/core/widgets/app_card.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/stamp_badge.dart';
import 'package:mlc_mobile/core/widgets/status_badge.dart';
import 'package:mlc_mobile/features/opportunites/domain/opportunite_models.dart';

IconData opportuniteIcon(OpportuniteType t) => switch (t) {
  OpportuniteType.formationGratuite => AppIcons.training,
  OpportuniteType.bourse => AppIcons.scholarship,
  OpportuniteType.programme => AppIcons.program,
  OpportuniteType.appelCandidature => AppIcons.callForApplications,
  OpportuniteType.concours => AppIcons.competition,
  OpportuniteType.insertion => AppIcons.experiences,
  OpportuniteType.accompagnement => AppIcons.support,
  OpportuniteType.autre => AppIcons.opportunityCategory,
};

/// Jours restants avant la clôture (null si pas de date).
int? joursRestants(Opportunite o) =>
    o.expirationDate?.difference(DateTime.now()).inDays;

/// Carte d'une offre : type, titre, lieu, échéance (urgente à 5 jours), proximité et candidature.
class OpportuniteCard extends StatelessWidget {
  const OpportuniteCard({super.key, required this.item, this.onTap});
  final Opportunite item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final jours = joursRestants(item);
    final urgent = jours != null && jours >= 0 && jours <= 5;
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.goldSoft,
                  borderRadius: BorderRadius.circular(AppRadius.field),
                ),
                child: Icon(
                  opportuniteIcon(item.type),
                  color: AppColors.goldDeep,
                  size: 22,
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.type.label.toUpperCase(),
                      style: text.labelSmall?.copyWith(
                        color: AppColors.goldDeep,
                        letterSpacing: .8,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.title,
                      style: text.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          Wrap(
            spacing: AppSpace.sm,
            runSpacing: AppSpace.xxs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if ((item.localite ?? '').isNotEmpty)
                _Meta(icon: AppIcons.location, label: item.localite!),
              if (item.expirationDate != null)
                _Meta(
                  icon: AppIcons.calendar,
                  label: urgent
                      ? (jours == 0
                            ? 'Clôture aujourd’hui'
                            : 'Plus que $jours jour${jours > 1 ? 's' : ''}')
                      : 'Jusqu’au ${formatDateFr(item.expirationDate!)}',
                  color: urgent ? AppColors.error : null,
                ),
            ],
          ),
          if (item.dejaPostule || (item.proximite?.estLocale ?? false)) ...[
            const SizedBox(height: AppSpace.sm),
            Wrap(
              spacing: AppSpace.xs,
              runSpacing: AppSpace.xxs,
              children: [
                if (item.proximite?.estLocale ?? false)
                  StampBadge(
                    label: item.proximite!.label,
                    icon: Icons.near_me_outlined,
                    tone: BadgeTone.success,
                  ),
                if (item.dejaPostule)
                  const StampBadge(
                    label: 'Candidature envoyée',
                    icon: Icons.send_rounded,
                    tone: BadgeTone.accent,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.label, this.color});
  final IconData icon;
  final String label;
  final Color? color;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 15, color: color ?? AppColors.muted),
      const SizedBox(width: 4),
      Flexible(
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: color ?? AppColors.muted),
        ),
      ),
    ],
  );
}
