import 'package:flutter/material.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_theme.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/widgets/app_card.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/features/validations/domain/validation_statut.dart';
import 'package:mlc_mobile/shared/widgets/validation_status_badge.dart';

/// Ligne de preuve : type (ex. « Certificat »), compétence liée, date, et statut de sa validation.
class PreuveTile extends StatelessWidget {
  const PreuveTile({
    super.key,
    required this.typeLabel,
    required this.competenceNom,
    required this.dateLabel,
    this.statut,
    this.onTap,
  });
  final String typeLabel;
  final String competenceNom;
  final String dateLabel;
  final ValidationStatut? statut;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AppCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.greenSoft,
              borderRadius: BorderRadius.circular(AppRadius.field),
            ),
            child: const Icon(AppIcons.document, color: AppColors.green),
          ),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(typeLabel, style: text.titleSmall),
                Text(
                  competenceNom,
                  style: text.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpace.xxs),
                Text(
                  dateLabel,
                  style: text.labelSmall?.copyWith(color: AppColors.muted),
                ),
              ],
            ),
          ),
          if (statut != null) ...[
            const SizedBox(width: AppSpace.xs),
            ValidationStatusBadge(statut!),
          ],
        ],
      ),
    );
  }
}
