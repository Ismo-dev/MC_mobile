import 'package:flutter/material.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_theme.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/utils/date_format.dart';
import 'package:mlc_mobile/core/widgets/app_card.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/features/notifications/domain/notification_models.dart';

IconData notificationIcon(NotificationType type) => switch (type) {
  NotificationType.miseEnRelation => AppIcons.relations,
  NotificationType.validation => AppIcons.validations,
  NotificationType.opportunite => AppIcons.opportunites,
  NotificationType.besoinCompetence => AppIcons.competences,
  NotificationType.systeme => AppIcons.passport,
};

/// Notification : non lue = pastille or et titre en gras (jamais la couleur seule).
class NotificationTile extends StatelessWidget {
  const NotificationTile({
    super.key,
    required this.item,
    this.onTap,
    this.compact = false,
  });
  final AppNotification item;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final nonLue = !item.isRead;
    return AppCard(
      onTap: onTap,
      semanticLabel: '${nonLue ? 'Non lue. ' : ''}${item.title}',
      padding: EdgeInsets.all(compact ? AppSpace.sm : AppSpace.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: nonLue ? AppColors.goldSoft : AppColors.greenSoft,
              borderRadius: BorderRadius.circular(AppRadius.field - 2),
            ),
            child: Icon(
              notificationIcon(item.type),
              size: 20,
              color: nonLue ? AppColors.goldDeep : AppColors.green,
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: (nonLue
                            ? text.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              )
                            : text.titleSmall),
                      ),
                    ),
                    if (nonLue) ...[
                      const SizedBox(width: AppSpace.xs),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.goldDeep,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
                if (!compact && item.message.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    item.message,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(color: AppColors.muted),
                  ),
                ],
                const SizedBox(height: AppSpace.xxs),
                Text(
                  '${item.type.label} · ${formatDateFr(item.receivedAt)}',
                  style: text.labelSmall?.copyWith(color: AppColors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
