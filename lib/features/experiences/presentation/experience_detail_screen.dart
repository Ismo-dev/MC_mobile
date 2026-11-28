import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/core/errors/app_failure.dart';
import 'package:mlc_mobile/core/utils/date_format.dart';
import 'package:mlc_mobile/core/utils/snackbars.dart';
import 'package:mlc_mobile/core/widgets/app_button.dart';
import 'package:mlc_mobile/core/widgets/app_dialogs.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/app_list_tile.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';
import 'package:mlc_mobile/core/widgets/facts_card.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/widgets/section_header.dart';
import 'package:mlc_mobile/core/widgets/state_views.dart';
import 'package:mlc_mobile/features/competences/domain/citoyen_competence.dart';
import 'package:mlc_mobile/features/competences/presentation/competences_providers.dart';
import 'package:mlc_mobile/features/experiences/domain/experience_models.dart';
import 'package:mlc_mobile/features/experiences/presentation/experience_providers.dart';

/// Route : /experiences/:id — fiche d'une expérience : poste, employeur, période, description,
/// compétences mobilisées ; « Modifier » en bas, « Supprimer » dans le menu.
class ExperienceDetailScreen extends ConsumerWidget {
  const ExperienceDetailScreen({super.key, this.id});
  final String? id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = this.id;
    if (id == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const ErrorView(error: NotFoundFailure()),
      );
    }
    final value = ref.watch(experienceDetailProvider(id));
    return value.when(
      loading: () =>
          Scaffold(appBar: AppBar(), body: const LoadingView(lines: 4)),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorView(
          error: e,
          onRetry: () => ref.invalidate(experienceDetailProvider(id)),
        ),
      ),
      data: (e) => _Content(experience: e),
    );
  }
}

class _Content extends ConsumerWidget {
  const _Content({required this.experience});
  final Experience experience;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Supprimer cette expérience ?',
      message: 'Cette action est définitive.',
      confirmLabel: 'Supprimer',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    final done = await ref
        .read(experienceActionsProvider.notifier)
        .delete(experience.id);
    if (!context.mounted) return;
    if (done) {
      showSuccess(context, 'Expérience supprimée');
      Navigator.of(context).maybePop();
    } else {
      showError(
        context,
        failureMessage(
          ref.read(experienceActionsProvider).error ?? const UnknownFailure(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final busy = ref.watch(experienceActionsProvider).isLoading;
    final competenceOptions = ref.watch(competencesProvider);
    final e = experience;
    return AppPage(
      eyebrow: e.reconversion ? 'Expérience · reconversion' : 'Expérience',
      title: e.titre,
      subtitle: e.entreprise,
      actions: [
        MenuSuppression(
          label: 'Supprimer',
          enabled: !busy,
          onSelected: () => _delete(context, ref),
        ),
      ],
      bottomBar: BottomActionBar(
        child: AppButton(
          label: 'Modifier',
          icon: AppIcons.edit,
          onPressed: busy
              ? null
              : () => context.push('/experiences/${e.id}/modifier'),
        ),
      ),
      slivers: [
        SliverBody(
          spacing: AppSpace.lg,
          children: [
            FactsCard(
              facts: [
                Fact(
                  'Début',
                  formatDateFr(e.dateDebut),
                  icon: AppIcons.calendar,
                ),
                Fact(
                  'Fin',
                  e.enCours
                      ? 'En cours'
                      : (e.dateFin == null
                            ? 'Non précisée'
                            : formatDateFr(e.dateFin!)),
                  icon: Icons.flag_outlined,
                ),
              ],
            ),
            if (e.description != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(title: 'Ce que j’y faisais'),
                  Text(e.description!, style: text.bodyLarge),
                ],
              ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SectionHeader(title: 'Compétences mobilisées'),
                if (e.competences.isEmpty)
                  Text(
                    'Aucune compétence liée. Modifiez l’expérience pour en ajouter.',
                    style: text.bodyMedium?.copyWith(color: AppColors.muted),
                  )
                else
                  AppListGroup(
                    children: [
                      for (final c in e.competences)
                        AppListTile(
                          icon: AppIcons.competences,
                          iconColor: AppColors.green,
                          iconBackground: AppColors.greenSoft,
                          title: _competenceLabel(c, competenceOptions),
                          onTap: () => context.push(
                            '/competences/${c.citoyenCompetenceId}',
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

String _competenceLabel(
  ExperienceCompetence link,
  AsyncValue<List<CitoyenCompetence>> options,
) {
  for (final option in options.asData?.value ?? const <CitoyenCompetence>[]) {
    if (option.id == link.citoyenCompetenceId) return option.competenceNom;
  }
  return link.nom.isEmpty ? 'Compétence liée' : link.nom;
}
