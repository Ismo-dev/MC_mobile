import 'package:flutter/material.dart';
import 'package:mlc_mobile/shared/widgets/competence_card.dart';
import 'package:mlc_mobile/app/theme/app_theme.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/core/errors/app_failure.dart';
import 'package:mlc_mobile/core/utils/snackbars.dart';
import 'package:mlc_mobile/core/widgets/app_button.dart';
import 'package:mlc_mobile/core/widgets/progressive_choice.dart';
import 'package:mlc_mobile/core/utils/date_format.dart';
import 'package:mlc_mobile/core/widgets/app_card.dart';
import 'package:mlc_mobile/core/widgets/section_header.dart';
import 'package:mlc_mobile/core/widgets/state_views.dart';
import 'package:mlc_mobile/features/competences/domain/citoyen_competence.dart';
import 'package:mlc_mobile/features/competences/presentation/competences_providers.dart';
import 'package:mlc_mobile/features/preuves/presentation/preuve_providers.dart';
import 'package:mlc_mobile/shared/widgets/etat_badge.dart';
import 'package:mlc_mobile/shared/widgets/preuve_tile.dart';

import 'package:mlc_mobile/features/validations/presentation/validation_labels.dart';
import 'package:mlc_mobile/features/validations/presentation/validation_providers.dart';
import 'package:mlc_mobile/shared/widgets/validation_tile.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/features/tests/domain/test_numerique_models.dart';
import 'package:mlc_mobile/features/tests/presentation/test_numerique_providers.dart';

/// Route : /competences/:id
class CompetenceDetailScreen extends ConsumerWidget {
  const CompetenceDetailScreen({super.key, this.id});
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
    final value = ref.watch(competenceDetailProvider(id));
    return value.when(
      loading: () =>
          Scaffold(appBar: AppBar(), body: const LoadingView(lines: 3)),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorView(
          error: e,
          onRetry: () => ref.invalidate(competenceDetailProvider(id)),
        ),
      ),
      data: (c) => AppPage(
        title: c.competenceNom,
        subtitle: c.secteurNom,
        onRefresh: () async => ref.refresh(competenceDetailProvider(id).future),
        slivers: [
          SliverBody(spacing: AppSpace.lg, children: _sections(context, c)),
        ],
      ),
    );
  }

  List<Widget> _sections(BuildContext context, CitoyenCompetence item) => [
    Wrap(
      spacing: AppSpace.xs,
      runSpacing: AppSpace.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        EtatBadge(item.etat, large: true),
        _Puce(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              NiveauPoints(item.niveau),
              const SizedBox(width: 6),
              Text(
                item.niveau.label,
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ],
          ),
        ),
        if (item.parcours != null)
          _Puce(
            child: Text(
              item.parcours!.label,
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ),
      ],
    ),
    _Avancement(item: item),
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Preuves',
          actionLabel: item.parcours == null ? null : 'Ajouter',
          onAction: item.parcours == null
              ? null
              : () => context.push('/preuves/ajouter?competenceId=${item.id}'),
        ),
        if (item.parcours == null)
          _ParcoursChooser(item: item)
        else ...[
          _ProofsGuide(item: item),
          const SizedBox(height: AppSpace.sm),
          _ProofsBlock(competenceId: item.id),
        ],
      ],
    ),
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(title: 'Test numérique'),
        _TestsBlock(competenceId: item.competenceId),
      ],
    ),
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Validations',
          actionLabel: item.etat.peutDemanderValidation ? 'Demander' : null,
          onAction: item.etat.peutDemanderValidation
              ? () => context.push(
                  '/validations/demander?competenceId=${item.id}',
                )
              : null,
        ),
        _ValidationsBlock(competenceId: item.id),
      ],
    ),
    Text(
      'Déclarée le ${formatDateFr(item.dateDeclaration)}',
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodySmall
          ?.copyWith(color: AppColors.muted),
    ),
  ];
}

class _Puce extends StatelessWidget {
  const _Puce({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(AppRadius.badge),
      border: Border.all(color: AppColors.border),
    ),
    child: child,
  );
}

/// Frise de vérification : déclarée → en cours → testée → validée, et la prochaine action utile.
class _Avancement extends StatelessWidget {
  const _Avancement({required this.item});
  final CitoyenCompetence item;

  static const _jalons = [
    (EtatCompetence.nonVerifiee, 'Déclarée'),
    (EtatCompetence.enCours, 'En cours'),
    (EtatCompetence.testee, 'Testée'),
    (EtatCompetence.validee, 'Validée'),
  ];

  int get _rang => switch (item.etat) {
    EtatCompetence.nonVerifiee || EtatCompetence.rejetee => 0,
    EtatCompetence.enCours || EtatCompetence.aRevalider => 1,
    EtatCompetence.testee => 2,
    EtatCompetence.validee => 3,
  };

  (String, IconData, String)? get _action => switch (item.etat) {
    EtatCompetence.nonVerifiee => (
      'Voir comment la faire valider',
      AppIcons.arrowRight,
      '/competences/${item.id}/parcours',
    ),
    EtatCompetence.enCours => (
      'Suivre mes demandes',
      AppIcons.validations,
      '/validations',
    ),
    EtatCompetence.testee => (
      'Faire valider par un centre',
      AppIcons.validations,
      '/validations/demander?competenceId=${item.id}',
    ),
    EtatCompetence.rejetee => (
      'Réessayer la validation',
      Icons.refresh_rounded,
      '/competences/${item.id}/parcours',
    ),
    EtatCompetence.aRevalider => (
      'Faire revalider',
      Icons.update_rounded,
      '/validations/demander?competenceId=${item.id}',
    ),
    EtatCompetence.validee => null,
  };

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final action = _action;
    return AppCard(
      tone: item.etat == EtatCompetence.validee
          ? AppCardTone.soft
          : AppCardTone.plain,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Où en est cette compétence ?', style: text.titleMedium),
          const SizedBox(height: AppSpace.md),
          Semantics(
            label: 'Étape actuelle : ${item.etat.label}',
            excludeSemantics: true,
            child: Row(
              children: [
                for (var i = 0; i < _jalons.length; i++) ...[
                  if (i > 0)
                    Expanded(
                      child: Container(
                        height: 3,
                        margin: const EdgeInsets.only(bottom: 22),
                        color: i <= _rang ? AppColors.green : AppColors.border,
                      ),
                    ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedContainer(
                        duration: AppMotion.base,
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i < _rang
                              ? AppColors.green
                              : (i == _rang
                                    ? (item.etat == EtatCompetence.rejetee
                                          ? AppColors.error
                                          : AppColors.gold)
                                    : AppColors.card),
                          border: Border.all(
                            color: i <= _rang
                                ? Colors.transparent
                                : AppColors.border,
                            width: 2,
                          ),
                        ),
                        child: Icon(
                          i < _rang
                              ? AppIcons.check
                              : (i == _rang ? etatIcon(item.etat) : null),
                          size: 15,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _jalons[i].$2,
                        style: text.labelSmall?.copyWith(
                          color: i <= _rang
                              ? AppColors.anthracite
                              : AppColors.muted,
                          fontWeight: i == _rang
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpace.md),
          Text(
            item.etat.description,
            style: text.bodyMedium?.copyWith(color: AppColors.muted),
          ),
          if (action != null) ...[
            const SizedBox(height: AppSpace.md),
            AppButton(
              label: action.$1,
              icon: action.$2,
              variant: item.etat == EtatCompetence.enCours
                  ? AppButtonVariant.tonal
                  : AppButtonVariant.primary,
              onPressed: () => context.push(action.$3),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProofsBlock extends ConsumerWidget {
  const _ProofsBlock({required this.competenceId});
  final String competenceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(preuvesForCompetenceProvider(competenceId));
    return value.when(
      loading: () => const SizedBox(height: 80, child: LoadingView()),
      error: (e, _) => SizedBox(
        height: 160,
        child: ErrorView(
          error: e,
          onRetry: () =>
              ref.invalidate(preuvesForCompetenceProvider(competenceId)),
        ),
      ),
      data: (items) => items.isEmpty
          ? const _PendingBlock('Aucune preuve jointe pour le moment.')
          : Column(
              children: [
                for (final p in items) ...[
                  PreuveTile(
                    typeLabel: p.type.label,
                    competenceNom: p.competenceNom,
                    dateLabel: formatDateFr(p.date),
                    statut: p.statut,
                    onTap: () => context.push('/preuves/${p.id}'),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
    );
  }
}

class _PendingBlock extends StatelessWidget {
  const _PendingBlock(this.message);
  final String message;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Text(
      message,
      style: Theme.of(context).textTheme.bodyMedium
          ?.copyWith(color: AppColors.muted),
    ),
  );
}

class _ValidationsBlock extends ConsumerWidget {
  const _ValidationsBlock({required this.competenceId});
  final String competenceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(validationsForCompetenceProvider(competenceId));
    return value.when(
      loading: () => const SizedBox(height: 80, child: LoadingView()),
      error: (e, _) => SizedBox(
        height: 160,
        child: ErrorView(
          error: e,
          onRetry: () =>
              ref.invalidate(validationsForCompetenceProvider(competenceId)),
        ),
      ),
      data: (items) => items.isEmpty
          ? const _PendingBlock(
              "Aucune validation pour l'instant. Ajoutez une preuve, puis demandez une validation.",
            )
          : Column(
              children: [
                for (final v in items) ...[
                  ValidationTile(
                    typeLabel: v.type.label,
                    statut: v.statut,
                    dateLabel: validationDateLabel(v),
                    validateurLabel: v.validateurLabel,
                    onTap: () => context.push('/validations/${v.id}'),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
    );
  }
}

/// Rappel des preuves attendues selon le secteur, avec les actions possibles.
class _ProofsGuide extends StatelessWidget {
  const _ProofsGuide({required this.item});
  final CitoyenCompetence item;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final informel = item.parcours == Parcours.informel;
    final validee = item.etat == EtatCompetence.validee;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(item.parcours!.label, style: text.titleSmall),
          const SizedBox(height: 4),
          Text(
            informel
                ? "Joignez le certificat délivré par un centre professionnel. Vous n'avez pas de certificat mais vous maîtrisez le métier ? Passez un test de validation dans un centre."
                : 'Joignez votre diplôme, certificat, attestation ou attestation de stage.',
            style: text.bodySmall?.copyWith(color: AppColors.muted),
          ),
          if (!validee) ...[
            const SizedBox(height: 12),
            AppButton(
              label: informel
                  ? 'Ajouter un certificat de centre'
                  : 'Ajouter une preuve',
              onPressed: () =>
                  context.push('/preuves/ajouter?competenceId=${item.id}'),
            ),
            if (informel) ...[
              const SizedBox(height: 8),
              AppButton(
                label: 'Sans certificat : passer un test au centre',
                variant: AppButtonVariant.secondary,
                onPressed: () => context.push(
                  '/validations/demander?competenceId=${item.id}&test=1',
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

/// Compétence déclarée avant l'arrivée des secteurs : le citoyen indique d'abord comment il a appris.
class _ParcoursChooser extends ConsumerStatefulWidget {
  const _ParcoursChooser({required this.item});
  final CitoyenCompetence item;

  @override
  ConsumerState<_ParcoursChooser> createState() => _ParcoursChooserState();
}

class _ParcoursChooserState extends ConsumerState<_ParcoursChooser> {
  late Parcours? _choice = widget.item.parcoursPossibles.length == 1
      ? widget.item.parcoursPossibles.first
      : null;

  Future<void> _save() async {
    final ok = await ref
        .read(parcoursControllerProvider.notifier)
        .submit(widget.item.id, _choice!);
    if (ok && mounted) showSuccess(context, 'Secteur enregistré');
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(parcoursControllerProvider);
    final busy = state.isLoading;
    final possibles = widget.item.parcoursPossibles;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _PendingBlock(
          'Pour joindre vos preuves, indiquez d\'abord comment vous avez appris cette compétence.',
        ),
        const SizedBox(height: 12),
        ProgressiveChoice<Parcours>(
          options: possibles,
          selected: _choice,
          enabled: !busy,
          singleNote: Parcours.noteUnique(possibles),
          titleOf: (p) => p.label,
          descriptionOf: (p) => p.description,
          detailsOf: (p) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _PendingBlock(
              'Preuves acceptées : ${p.preuves.map((t) => t.label.toLowerCase()).join(', ')}.',
            ),
          ),
          onChanged: (p) => setState(() => _choice = p),
        ),
        if (state.hasError) ...[
          Text(
            failureMessage(state.error!),
            style: const TextStyle(color: AppColors.error),
          ),
          const SizedBox(height: 8),
        ],
        AnimatedOpacity(
          opacity: _choice == null ? .5 : 1,
          duration: const Duration(milliseconds: 250),
          child: AppButton(
            label: 'Enregistrer',
            onPressed: _choice == null ? null : _save,
            isLoading: busy,
          ),
        ),
      ],
    );
  }
}

/// Tests numériques proposés pour cette compétence : un test réussi (60 % ou plus) devient une preuve.
class _TestsBlock extends ConsumerWidget {
  const _TestsBlock({required this.competenceId});
  final String competenceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(testsForCompetenceProvider(competenceId));
    final text = Theme.of(context).textTheme;
    return value.when(
      loading: () => const SizedBox(height: 80, child: LoadingView()),
      error: (e, _) => SizedBox(
        height: 160,
        child: ErrorView(
          error: e,
          onRetry: () =>
              ref.invalidate(testsForCompetenceProvider(competenceId)),
        ),
      ),
      data: (tests) => tests.isEmpty
          ? const _PendingBlock(
              "Aucun test numérique n'est encore proposé pour cette compétence.",
            )
          : Column(
              children: [
                for (final TestNumerique t in tests) ...[
                  AppCard(
                    onTap: () => context.push('/tests/${t.id}'),
                    child: Row(
                      children: [
                        const Icon(
                          AppIcons.tests,
                          color: AppColors.green,
                          size: 26,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(t.title, style: text.titleSmall),
                              const SizedBox(height: 2),
                              Text(
                                t.lastResult == null
                                    ? 'Réussi à 60 % ou plus, il devient une preuve de cette compétence.'
                                    : t.lastResult!.passed
                                    ? 'Réussi (${t.lastResult!.score.toStringAsFixed(0)} %) : preuve ajoutée.'
                                    : 'Dernier score : ${t.lastResult!.score.toStringAsFixed(0)} %. Vous pouvez retenter.',
                                style: text.bodySmall?.copyWith(
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          t.lastResult == null ? 'Passer' : 'Retenter',
                          style: text.labelLarge?.copyWith(
                            color: AppColors.green,
                          ),
                        ),
                        const Icon(AppIcons.chevron, color: AppColors.muted),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
    );
  }
}
