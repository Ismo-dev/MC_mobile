import 'package:flutter/material.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_theme.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/widgets/app_card.dart';

/// Tuile d'action d'un accueil : pastille d'icône, titre et une ligne d'explication.
/// À placer dans une [TileGrid] pour des hauteurs égales.
class ActionTile extends StatelessWidget {
  const ActionTile({
    super.key,
    required this.titre,
    required this.sousTitre,
    required this.icon,
    required this.onTap,
  });
  final String titre;
  final String sousTitre;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AppCard(
      onTap: onTap,
      semanticLabel: '$titre. $sousTitre',
      padding: const EdgeInsets.all(AppSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.greenSoft,
              borderRadius: BorderRadius.circular(AppRadius.field),
            ),
            child: Icon(icon, color: AppColors.green, size: AppIconSize.md),
          ),
          const SizedBox(height: AppSpace.sm),
          Text(titre, style: text.titleSmall, maxLines: 2),
          const SizedBox(height: 2),
          Text(
            sousTitre,
            style: text.bodySmall?.copyWith(color: AppColors.muted),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
