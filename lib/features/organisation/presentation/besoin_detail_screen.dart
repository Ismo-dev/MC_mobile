import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/errors/app_failure.dart';
import 'package:mlc_mobile/core/utils/date_format.dart';
import 'package:mlc_mobile/core/utils/snackbars.dart';
import 'package:mlc_mobile/core/widgets/app_banner.dart';
import 'package:mlc_mobile/core/widgets/app_button.dart';
import 'package:mlc_mobile/core/widgets/app_card.dart';
import 'package:mlc_mobile/core/widgets/app_dialogs.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';
import 'package:mlc_mobile/core/widgets/reveal.dart';
import 'package:mlc_mobile/core/widgets/section_header.dart';
import 'package:mlc_mobile/core/widgets/state_views.dart';
import 'package:mlc_mobile/features/organisation/domain/organisation_models.dart';
import 'package:mlc_mobile/features/organisation/presentation/besoin_widgets.dart';
import 'package:mlc_mobile/features/organisation/presentation/organisation_providers.dart';
import 'package:mlc_mobile/shared/widgets/competence_card.dart';

/// Fiche d'un besoin : ce qui est recherché, les actions selon son état, puis les talents suggérés.
class BesoinDetailScreen extends ConsumerStatefulWidget {
  const BesoinDetailScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<BesoinDetailScreen> createState() => _BesoinDetailScreenState();
}

class _BesoinDetailScreenState extends ConsumerState<BesoinDetailScreen> {
  bool _action = false;

  Future<void> _executer(Future<void> Function() action, String succes) async {
    setState(() => _action = true);
    try {
      await action();
      if (mounted) showSuccess(context, succes);
    } on AppFailure catch (e) {
      if (mounted) showError(context, e.message);
    } finally {
      if (mounted) setState(() => _action = false);
    }
  }

  Future<void> _publier(Besoin b) async {
    final profil = await ref.read(organisationProfilProvider.future);
    final repo = ref.read(organisationRepositoryProvider);
    await _executer(() async {
      await repo.modifierBesoin(
        b.id,
        profil.id,
        BesoinSaisie(
          titre: b.titre,
          description: b.description,
          statut: StatutBesoin.ouvert,
          dateDebut: b.dateDebut,
          dateFin: b.dateFin,
          competences: b.competences,
          regionId: b.regionId,
          communeId: b.communeId,
        ),
      );
      rafraichirBesoins(ref, id: b.id);
    }, 'Besoin publié.');
  }

  Future<void> _cloturer(Besoin b) async {
    final ok = await confirmDialog(
      context,
      title: 'Clôturer ce besoin ?',
      message: 'Il ne sera plus proposé aux talents. Les mises en relation déjà faites sont conservées.',
      confirmLabel: 'Clôturer',
    );
    if (!ok || !mounted) return;
    await _executer(() async {
      await ref.read(organisationRepositoryProvider).cloturerBesoin(b.id);
      rafraichirBesoins(ref, id: b.id);
    }, 'Besoin clôturé.');
  }

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(besoinProvider(widget.id));
    return value.when(
      loading: () =>
          Scaffold(appBar: AppBar(), body: const LoadingView(lines: 4)),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorView(
          error: e,
          onRetry: () => ref.invalidate(besoinProvider(widget.id)),
        ),
      ),
      data: (b) => _page(b),
    );
  }

  Widget _page(Besoin b) {
    final text = Theme.of(context).textTheme;
    final peutPublier =
        ref.watch(organisationProfilProvider).asData?.value.peutPublier ??
        false;
    return AppPage(
      title: b.titre,
      subtitle: b.zone,
      onRefresh: () async {
        ref
          ..invalidate(correspondancesProvider(b.id))
          ..invalidate(besoinProvider(b.id));
        await ref.read(besoinProvider(b.id).future);
      },
      actions: [
        if (b.statut != StatutBesoin.cloture)
          RoundIconButton(
            tooltip: 'Modifier',
            icon: AppIcons.edit,
            onPressed: _action
                ? null
                : () => context.push('/organisation/besoins/${b.id}/modifier'),
          ),
        // La suppression est réservée à l'administration : l'organisation clôture un besoin publié.
        if (b.statut == StatutBesoin.ouvert) const SizedBox(width: AppSpace.xs),
        PopupMenuButton<String>(
          tooltip: 'Plus d’actions',
          enabled: !_action,
          style: IconButton.styleFrom(
            backgroundColor: AppColors.mist,
            fixedSize: const Size(44, 44),
          ),
          icon: const Icon(Icons.more_horiz_rounded, size: 20),
          onSelected: (_) => _cloturer(b),
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'cloturer', child: Text('Clôturer le besoin')),
          ],
        ),
      ],
      bottomBar: b.statut == StatutBesoin.brouillon
          ? BottomActionBar(
              child: AppButton(
                label: 'Publier le besoin',
                icon: Icons.campaign_rounded,
                isLoading: _action,
                onPressed: peutPublier ? () => _publier(b) : null,
              ),
            )
          : null,
      slivers: [
        SliverBody(
          spacing: AppSpace.lg,
          children: [
            Row(
              children: [
                StatutBesoinBadge(b.statut),
                const Spacer(),
                if (b.dateCreation != null)
                  Text(
                    'Créé le ${formatDateFr(b.dateCreation!)}',
                    style: text.labelSmall?.copyWith(color: AppColors.muted),
                  ),
              ],
            ),
            if (b.statut == StatutBesoin.brouillon && !peutPublier)
              const InfoBanner(
                tone: InfoTone.accent,
                icon: Icons.hourglass_top_rounded,
                message: 'Vous pourrez publier ce besoin dès que votre organisation sera approuvée.',
              ),
            if (b.description != null)
              Text(b.description!, style: text.bodyLarge),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Recherché', style: text.titleMedium),
                  const SizedBox(height: AppSpace.xs),
                  for (final c in b.competences)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpace.xxs,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              c.competenceNom,
                              style: text.bodyMedium,
                            ),
                          ),
                          Semantics(
                            label: 'niveau ${c.niveauMinimum.label} minimum',
                            child: NiveauPoints(c.niveauMinimum),
                          ),
                          const SizedBox(width: AppSpace.xs),
                          SizedBox(
                            width: 40,
                            child: Text(
                              '× ${c.quantite}',
                              textAlign: TextAlign.end,
                              style: text.labelLarge,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (b.dateDebut != null || b.dateFin != null) ...[
                    const Divider(height: AppSpace.lg),
                    Row(
                      children: [
                        const Icon(
                          AppIcons.calendar,
                          size: 18,
                          color: AppColors.muted,
                        ),
                        const SizedBox(width: AppSpace.xs),
                        Expanded(
                          child: Text(
                            [
                              if (b.dateDebut != null)
                                'Du ${formatDateFr(b.dateDebut!)}',
                              if (b.dateFin != null)
                                'au ${formatDateFr(b.dateFin!)}',
                            ].join(' '),
                            style: text.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpace.xl)),
        if (b.statut == StatutBesoin.ouvert)
          ..._suggestions(b)
        else
          _aPublier(b),
      ],
    );
  }

  Widget _aPublier(Besoin b) => SliverToBoxAdapter(
    child: EmptyView(
      icon: AppIcons.talents,
      title: b.statut == StatutBesoin.cloture
          ? 'Besoin clôturé'
          : 'Talents suggérés',
      message: b.statut == StatutBesoin.cloture
          ? 'Ce besoin n’est plus proposé. Vos mises en relation restent dans l’onglet dédié.'
          : 'Publiez le besoin pour voir les talents qui lui correspondent.',
    ),
  );

  List<Widget> _suggestions(Besoin b) {
    final value = ref.watch(correspondancesProvider(b.id));
    return [
      SliverToBoxAdapter(
        child: SectionHeader(
          title: value.asData == null
              ? 'Talents suggérés'
              : 'Talents suggérés (${value.asData!.value.length})',
        ),
      ),
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(bottom: AppSpace.sm),
          child: Text(
            'Classés par correspondance\u00a0: compétences 40\u00a0%, vérification 30\u00a0%, proximité 20\u00a0%, expérience 10\u00a0%. '
            'Les talents restent anonymes jusqu’à ce qu’ils acceptent votre demande.',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: AppColors.muted),
          ),
        ),
      ),
      ...value.when(
        loading: () => [const SliverToBoxAdapter(child: SkeletonCard())],
        error: (e, _) => [
          SliverToBoxAdapter(
            child: ErrorView(
              error: e,
              onRetry: () => ref.invalidate(correspondancesProvider(b.id)),
            ),
          ),
        ],
        data: (items) => items.isEmpty
            ? [
                SliverToBoxAdapter(
                  child: EmptyView(
                    icon: AppIcons.talents,
                    title: 'Aucun talent pour l’instant',
                    message: 'Élargissez le lieu ou baissez le niveau demandé, ou cherchez directement.',
                    actionLabel: 'Rechercher des talents',
                    onAction: () => context.push('/talents'),
                  ),
                ),
              ]
            : [
                SliverList.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpace.sm),
                  itemBuilder: (_, i) => Reveal(
                    index: i,
                    child: CorrespondanceCard(
                      correspondance: items[i],
                      rang: i + 1,
                      onTap: () =>
                          context.push('/talents/${items[i].talentId}'),
                    ),
                  ),
                ),
              ],
      ),
    ];
  }
}
