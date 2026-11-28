import 'package:flutter/material.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_theme.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';

/// Ligne de liste : pastille d'icône, titre, sous-titre, élément de fin (chevron par défaut si cliquable).
class AppListTile extends StatelessWidget {
  const AppListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.leading,
    this.trailing,
    this.onTap,
    this.iconColor = AppColors.green,
    this.iconBackground = AppColors.mist,
    this.destructive = false,
  });
  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color iconColor;
  final Color iconBackground;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final lead =
        leading ??
        (icon == null
            ? null
            : Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: destructive ? AppColors.errorSoft : iconBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: AppIconSize.md - 2,
                  color: destructive ? AppColors.error : iconColor,
                ),
              ));
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.field),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.sm,
            vertical: AppSpace.sm - 2,
          ),
          child: Row(
            children: [
              if (lead != null) ...[
                ExcludeSemantics(child: lead),
                const SizedBox(width: AppSpace.sm),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: text.titleSmall?.copyWith(
                        color: destructive
                            ? AppColors.error
                            : AppColors.anthracite,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: text.bodySmall?.copyWith(color: AppColors.muted),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: AppSpace.xs),
                trailing!,
              ] else if (onTap != null)
                const ExcludeSemantics(
                  child: Icon(AppIcons.chevron, color: AppColors.muted),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Groupe de lignes dans une carte blanche à ombre légère, séparées par un trait fin.
class AppListGroup extends StatelessWidget {
  const AppListGroup({super.key, required this.children, this.title});
  final List<Widget> children;
  final String? title;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (title != null)
        Padding(
          padding: const EdgeInsets.only(
            left: AppSpace.xxs,
            bottom: AppSpace.xs,
          ),
          child: Text(
            title!,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: AppColors.muted, fontWeight: FontWeight.w700),
          ),
        ),
      DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: const Color(0xFFEDEFEB)),
          boxShadow: AppShadow.card,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.xxs),
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const Divider(indent: 64, endIndent: 12, height: 1),
                children[i],
              ],
            ],
          ),
        ),
      ),
    ],
  );
}
