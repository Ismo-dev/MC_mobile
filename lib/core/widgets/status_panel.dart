import 'package:flutter/material.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';

enum PanelTone { success, pending, danger, neutral }

/// Panneau d'état d'une fiche (validation, preuve, demande) : pastille d'icône, état en gras,
/// explication dessous. Couleur selon le ton, toujours doublée du texte.
class StatusPanel extends StatelessWidget {
  const StatusPanel({
    super.key,
    required this.tone,
    required this.title,
    this.message,
    this.icon,
  });
  final PanelTone tone;
  final String title;
  final String? message;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final (bg, fg, defaut) = switch (tone) {
      PanelTone.success => (
        AppColors.greenSoft,
        AppColors.green,
        Icons.verified_rounded,
      ),
      PanelTone.pending => (
        AppColors.goldSoft,
        AppColors.goldDeep,
        Icons.hourglass_top_rounded,
      ),
      PanelTone.danger => (
        AppColors.errorSoft,
        AppColors.error,
        Icons.cancel_rounded,
      ),
      PanelTone.neutral => (
        AppColors.mist,
        AppColors.muted,
        Icons.info_outline_rounded,
      ),
    };
    return Semantics(
      container: true,
      label: message == null ? title : '$title. $message',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpace.md),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(icon ?? defaut, color: fg, size: 22),
            ),
            const SizedBox(width: AppSpace.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 2),
                  Text(title, style: text.titleMedium?.copyWith(color: fg)),
                  if (message != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      message!,
                      style: text.bodyMedium?.copyWith(
                        color: AppColors.anthracite,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
