import 'package:flutter/material.dart';
import 'package:mlc_mobile/core/widgets/field_label.dart';
import 'package:mlc_mobile/features/opportunites/presentation/opportunite_card.dart';
import 'package:mlc_mobile/core/widgets/app_list_tile.dart';
import 'package:mlc_mobile/core/widgets/app_banner.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/core/errors/app_failure.dart';
import 'package:mlc_mobile/core/utils/date_format.dart';
import 'package:mlc_mobile/core/utils/snackbars.dart';
import 'package:mlc_mobile/core/widgets/app_button.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/state_views.dart';
import 'package:mlc_mobile/features/opportunites/domain/opportunite_models.dart';
import 'package:mlc_mobile/features/opportunites/presentation/opportunite_providers.dart';

/// Détail d'une opportunité : localité concernée, proximité avec le citoyen et candidature.
class OpportuniteDetailScreen extends ConsumerWidget {
  const OpportuniteDetailScreen({super.key, this.id});
  final String? id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final oppId = id;
    if (oppId == null || oppId.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: const ErrorView(error: NotFoundFailure('Identifiant manquant.')),
      );
    }
    final oppAsync = ref.watch(opportuniteDetailProvider(oppId));
    return oppAsync.when(
      loading: () =>
          Scaffold(appBar: AppBar(), body: const LoadingView(lines: 3)),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorView(
          error: e,
          onRetry: () => ref.invalidate(opportuniteDetailProvider(oppId)),
        ),
      ),
      data: (opp) {
        final text = Theme.of(context).textTheme;
        final jours = joursRestants(opp);
        final urgent = jours != null && jours >= 0 && jours <= 5;
        return AppPage(
          title: opp.title,
          subtitle: opp.type.label,
          bottomBar: BottomActionBar(
            child: opp.dejaPostule
                ? InfoBanner(
                    tone: opp.statutCandidature == 'NON_RETENUE'
                        ? InfoTone.accent
                        : InfoTone.success,
                    icon: opp.statutCandidature == 'RETENUE'
                        ? Icons.celebration_outlined
                        : Icons.send_rounded,
                    message: switch (opp.statutCandidature) {
                      'RETENUE' => 'Votre candidature a été retenue. Vous serez contacté prochainement.',
                      'NON_RETENUE' =>
                        'Votre candidature n’a pas été retenue cette fois-ci.',
                      _ => 'Candidature envoyée. Vous serez prévenu de la suite par notification.',
                    },
                  )
                : AppButton(
                    label: 'Postuler',
                    icon: AppIcons.arrowRight,
                    onPressed: () => _postuler(context, ref, opp),
                  ),
          ),
          slivers: [
            SliverBody(
              children: [
                if (urgent)
                  InfoBanner(
                    tone: InfoTone.accent,
                    icon: AppIcons.clock,
                    message: jours == 0
                        ? 'Les candidatures ferment aujourd’hui.'
                        : 'Les candidatures ferment dans $jours jour${jours > 1 ? 's' : ''} (le ${formatDateFr(opp.expirationDate!)}).',
                  ),
                if (opp.proximite?.estLocale ?? false)
                  InfoBanner(
                    icon: Icons.near_me_outlined,
                    message:
                        '${opp.proximite!.label} : en tant qu’habitant de la localité, votre candidature est présentée en priorité.',
                  ),
                Text(opp.description, style: text.bodyLarge),
                AppListGroup(
                  title: 'En bref',
                  children: [
                    AppListTile(
                      icon: AppIcons.location,
                      title: opp.localite ?? 'Tout le Mali',
                      subtitle: 'Localité concernée',
                    ),
                    if (opp.categoryName != null)
                      AppListTile(
                        icon: AppIcons.opportunityCategory,
                        title: opp.categoryName!,
                        subtitle: 'Catégorie',
                      ),
                    AppListTile(
                      icon: AppIcons.calendar,
                      title: formatDateFr(opp.publishedAt),
                      subtitle: 'Publiée le',
                    ),
                    if (opp.expirationDate != null)
                      AppListTile(
                        icon: AppIcons.clock,
                        title: formatDateFr(opp.expirationDate!),
                        subtitle: 'Clôture des candidatures',
                      ),
                    if (opp.externalUrl != null && opp.externalUrl!.isNotEmpty)
                      AppListTile(
                        icon: Icons.link_rounded,
                        title: 'Lien de l’annonce',
                        subtitle: 'Toucher pour copier',
                        trailing: const Icon(
                          AppIcons.copy,
                          color: AppColors.muted,
                          size: 20,
                        ),
                        onTap: () {
                          Clipboard.setData(
                            ClipboardData(text: opp.externalUrl!),
                          );
                          showSuccess(context, 'Lien de l’annonce copié.');
                        },
                      ),
                  ],
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Future<void> _postuler(
    BuildContext context,
    WidgetRef ref,
    Opportunite opp,
  ) async {
    final message = TextEditingController();
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheet) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          20 + MediaQuery.of(sheet).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Postuler', style: Theme.of(sheet).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(opp.title, style: const TextStyle(color: AppColors.muted)),
            const SizedBox(height: 16),
            const FieldLabel('Message (facultatif)'),
            TextField(
              controller: message,
              maxLines: 4,
              maxLength: 2000,
              decoration: const InputDecoration(
                hintText: 'Présentez-vous en quelques mots : expérience, disponibilité…',
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Votre profil (compétences et localité) est transmis avec la candidature.',
              style: TextStyle(fontSize: 12, color: AppColors.muted),
            ),
            const SizedBox(height: 16),
            AppButton(
              label: 'Envoyer ma candidature',
              onPressed: () => Navigator.of(sheet).pop(true),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !context.mounted) return;
    try {
      await ref
          .read(opportuniteRepositoryProvider)
          .postuler(opp.id, message: message.text);
      ref.invalidate(opportuniteDetailProvider(opp.id));
      if (context.mounted) showSuccess(context, 'Candidature envoyée.');
    } catch (e) {
      if (context.mounted) showError(context, failureMessage(e));
    }
  }
}
