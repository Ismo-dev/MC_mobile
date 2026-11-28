import 'package:flutter/material.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/utils/date_format.dart';
import 'package:mlc_mobile/core/widgets/app_avatar.dart';
import 'package:mlc_mobile/core/widgets/app_card.dart';
import 'package:mlc_mobile/core/widgets/stamp_badge.dart';
import 'package:mlc_mobile/core/widgets/status_badge.dart';
import 'package:mlc_mobile/features/mise_en_relation/domain/mise_en_relation_models.dart';

BadgeTone relationTone(RelationStatus s) => switch (s) {
  RelationStatus.acceptee => BadgeTone.success,
  RelationStatus.refusee => BadgeTone.neutral,
  RelationStatus.enAttente => BadgeTone.accent,
};

IconData relationIcon(RelationStatus s) => switch (s) {
  RelationStatus.acceptee => Icons.handshake_rounded,
  RelationStatus.refusee => Icons.block_rounded,
  RelationStatus.enAttente => Icons.hourglass_top_rounded,
};

/// Interlocuteur affiché : l'organisation pour une demande reçue, le talent (pseudonyme tant
/// qu'il n'a pas accepté) pour une demande envoyée.
String interlocuteur(MiseEnRelation r, {required bool recue}) {
  final nom = recue ? r.senderName : r.recipientName;
  return nom == null || nom.isEmpty
      ? (recue ? 'Organisation' : 'Profil anonymisé')
      : nom;
}

/// Ligne d'une demande de mise en relation.
class RelationTile extends StatelessWidget {
  const RelationTile({
    super.key,
    required this.relation,
    required this.recue,
    this.onTap,
  });
  final MiseEnRelation relation;
  final bool recue;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final nom = interlocuteur(relation, recue: recue);
    final anonyme = nom.startsWith('Profil');
    return AppCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          anonyme
              ? Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.lock_outline_rounded,
                    color: AppColors.muted,
                    size: 20,
                  ),
                )
              : AppAvatar(name: nom, size: 44),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        nom,
                        style: text.titleSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      formatDateFr(relation.requestedAt),
                      style: text.labelSmall?.copyWith(color: AppColors.muted),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  relation.message,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall?.copyWith(color: AppColors.muted),
                ),
                const SizedBox(height: AppSpace.xs),
                StampBadge(
                  label: relation.status.label,
                  icon: relationIcon(relation.status),
                  tone: relationTone(relation.status),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
