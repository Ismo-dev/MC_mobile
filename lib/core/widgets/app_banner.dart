import 'package:flutter/material.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/errors/app_failure.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';

/// Message d'erreur d'un formulaire : icône + texte sur fond rouge pâle, annoncé aux lecteurs d'écran.
class FormErrorBanner extends StatelessWidget {
  const FormErrorBanner({super.key, required this.error});
  final Object error;
  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      padding: const EdgeInsets.all(AppSpace.sm),
      decoration: BoxDecoration(
        color: AppColors.errorSoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(AppIcons.error, color: AppColors.error, size: 20),
          const SizedBox(width: AppSpace.xs),
          Expanded(
            child: Text(
              failureMessage(error),
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: AppColors.error),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Bandeau d'information (vert pâle) : confirmations et explications.
class InfoBanner extends StatelessWidget {
  const InfoBanner({
    super.key,
    required this.message,
    this.icon = AppIcons.check,
    this.tone = InfoTone.success,
  });
  final String message;
  final IconData icon;
  final InfoTone tone;
  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      InfoTone.success => (AppColors.greenSoft, AppColors.green),
      InfoTone.accent => (AppColors.goldSoft, AppColors.goldDeep),
    };
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpace.sm),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: fg, size: 20),
            const SizedBox(width: AppSpace.xs),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: fg),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum InfoTone { success, accent }
