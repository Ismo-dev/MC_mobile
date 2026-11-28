import 'package:flutter/material.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_theme.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';

/// plain = blanc + ombre légère · soft = fond gris clair, sans ombre · elevated = blanc + ombre plus marquée
/// · outline = blanc + trait fin (cartes empilées dans une liste dense).
enum AppCardTone { plain, soft, elevated, outline }

/// Carte de la charte. [accentColor] ajoute un liseré à gauche qui porte une information
/// (ex. état d'une compétence) ; il est doublé d'un libellé ailleurs dans la carte.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpace.md),
    this.accentColor,
    this.tone = AppCardTone.plain,
    this.semanticLabel,
  });
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color? accentColor;
  final AppCardTone tone;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.card);
    final content = Padding(padding: padding, child: child);
    final decoration = BoxDecoration(
      color: tone == AppCardTone.soft ? AppColors.mist : AppColors.card,
      borderRadius: radius,
      // Les cartes blanches gardent un trait très fin : lisibles même sur un écran peu contrasté.
      border: tone != AppCardTone.soft
          ? Border.all(color: const Color(0xFFEDEFEB))
          : null,
      boxShadow: switch (tone) {
        AppCardTone.plain => AppShadow.card,
        AppCardTone.elevated => AppShadow.raised,
        _ => null,
      },
    );
    return Semantics(
      container: true,
      button: onTap != null,
      label: semanticLabel,
      child: DecoratedBox(
        decoration: decoration,
        child: Material(
          type: MaterialType.transparency,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: accentColor == null
                ? content
                : IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(width: 4, color: accentColor),
                        Expanded(child: content),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
