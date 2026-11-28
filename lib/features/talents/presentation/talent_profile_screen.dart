import 'package:flutter/material.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/widgets/app_list_tile.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';
import 'package:mlc_mobile/core/widgets/facts_card.dart';
import 'package:mlc_mobile/core/widgets/field_label.dart';
import 'package:mlc_mobile/core/widgets/section_header.dart';
import 'package:mlc_mobile/core/widgets/status_badge.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/core/errors/app_failure.dart';
import 'package:mlc_mobile/core/utils/snackbars.dart';
import 'package:mlc_mobile/core/widgets/app_button.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/state_views.dart';
import 'package:mlc_mobile/features/mise_en_relation/presentation/mise_en_relation_providers.dart';
import 'package:mlc_mobile/features/talents/presentation/talent_providers.dart';

/// Profil anonymisé d'un talent, vu par une organisation : lieu, disponibilité, compétences,
/// chiffres de confiance et réalisations. Nom et contact restent cachés jusqu'à l'acceptation.
class TalentProfileScreen extends ConsumerWidget {
  const TalentProfileScreen({super.key, this.id});
  final String? id;

  Future<void> _demander(
    BuildContext context,
    WidgetRef ref,
    String talentId,
  ) async {
    final message = await showDialog<String>(
      context: context,
      builder: (ctx) {
        final controller = TextEditingController();
        return AlertDialog(
          title: const Text('Demande de mise en relation'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const FieldLabel('Message (facultatif)'),
              TextField(
                controller: controller,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Présentez votre besoin en quelques mots.',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Annuler'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
              onPressed: () => Navigator.pop(ctx, controller.text),
              child: const Text('Envoyer'),
            ),
          ],
        );
      },
    );
    if (message == null || !context.mounted) return;
    try {
      await ref
          .read(miseEnRelationRepositoryProvider)
          .send(talentId, message: message);
      ref.read(relationsRevisionProvider.notifier).state++;
      if (context.mounted) showSuccess(context, 'Demande envoyée.');
    } catch (e) {
      if (context.mounted) showError(context, failureMessage(e));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final talentId = id;
    if (talentId == null || talentId.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: const ErrorView(error: NotFoundFailure()),
      );
    }
    final value = ref.watch(talentProfileProvider(talentId));
    return value.when(
      loading: () =>
          Scaffold(appBar: AppBar(), body: const LoadingView(lines: 4)),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorView(
          error: e,
          onRetry: () => ref.invalidate(talentProfileProvider(talentId)),
        ),
      ),
      data: (profile) {
        final talent = profile.summary;
        final text = Theme.of(context).textTheme;
        return AppPage(
          eyebrow: 'Profil anonymisé',
          title: 'Talent',
          subtitle: '${talent.communeName}, ${talent.regionName}',
          bottomBar: BottomActionBar(
            child: AppButton(
              label: 'Demander une mise en relation',
              icon: AppIcons.relations,
              onPressed: () => _demander(context, ref, talentId),
            ),
          ),
          slivers: [
            SliverBody(
              spacing: AppSpace.lg,
              children: [
                FactsCard(
                  facts: [
                    Fact(
                      'Disponibilité',
                      talent.availability.label,
                      icon: AppIcons.clock,
                    ),
                    Fact(
                      'Validations',
                      '${talent.validationCount}',
                      icon: AppIcons.validations,
                    ),
                    Fact(
                      'Preuves',
                      '${talent.evidenceCount}',
                      icon: AppIcons.preuves,
                    ),
                    Fact(
                      'Portfolio',
                      talent.hasPortfolio ? 'Présent' : 'Non renseigné',
                      icon: AppIcons.portfolio,
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SectionHeader(
                      title: 'Compétences (${talent.skills.length})',
                    ),
                    AppListGroup(
                      children: [
                        for (final skill in talent.skills)
                          AppListTile(
                            icon: AppIcons.competences,
                            iconColor: skill.validated
                                ? AppColors.green
                                : AppColors.muted,
                            iconBackground: skill.validated
                                ? AppColors.greenSoft
                                : AppColors.mist,
                            title: skill.name,
                            subtitle:
                                'Niveau ${skill.level.label.toLowerCase()}',
                            trailing: skill.validated
                                ? const StatusBadge(
                                    label: 'Vérifiée',
                                    tone: BadgeTone.success,
                                  )
                                : (skill.hasEvidence
                                      ? const StatusBadge(
                                          label: 'Avec preuve',
                                          tone: BadgeTone.accent,
                                        )
                                      : null),
                          ),
                      ],
                    ),
                  ],
                ),
                if (profile.portfolioTitles.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SectionHeader(title: 'Réalisations présentées'),
                      for (final title in profile.portfolioTitles)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpace.xs),
                          child: Row(
                            children: [
                              const Icon(
                                AppIcons.portfolio,
                                size: 18,
                                color: AppColors.muted,
                              ),
                              const SizedBox(width: AppSpace.xs),
                              Expanded(
                                child: Text(title, style: text.bodyMedium),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.shield_outlined,
                      size: 18,
                      color: AppColors.muted,
                    ),
                    const SizedBox(width: AppSpace.xs),
                    Expanded(
                      child: Text(
                        'Le nom et le numéro de ce talent restent cachés tant qu’il n’a pas accepté votre demande.',
                        style: text.bodySmall?.copyWith(color: AppColors.muted),
                      ),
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
}
