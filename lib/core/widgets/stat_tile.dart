import 'package:flutter/material.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_theme.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';

/// Chiffre clé (serif) et son libellé. [onDark] pour une couverture verte.
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.value,
    required this.label,
    this.icon,
    this.onDark = false,
    this.onTap,
  });
  final String value;
  final String label;
  final IconData? icon;
  final bool onDark;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final fg = onDark ? Colors.white : AppColors.anthracite;
    final sub = onDark ? Colors.white.withValues(alpha: .78) : AppColors.muted;
    final body = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.md,
        vertical: AppSpace.md - 2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: AppIconSize.sm,
              color: onDark ? AppColors.gold : AppColors.green,
            ),
            const SizedBox(height: 6),
          ],
          Text(value, style: text.headlineSmall?.copyWith(color: fg)),
          const SizedBox(height: 2),
          Text(
            label,
            style: text.labelMedium?.copyWith(color: sub),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
    return Semantics(
      label: '$value $label',
      button: onTap != null,
      excludeSemantics: true,
      child: Material(
        color: onDark ? Colors.white.withValues(alpha: .10) : AppColors.mist,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card - 4),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: body),
      ),
    );
  }
}
