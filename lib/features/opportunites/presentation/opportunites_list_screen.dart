import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/paginated_list_view.dart';
import 'package:mlc_mobile/features/opportunites/domain/opportunite_models.dart';
import 'package:mlc_mobile/features/opportunites/presentation/opportunite_card.dart';
import 'package:mlc_mobile/features/opportunites/presentation/opportunite_providers.dart';

/// Offres : formations, bourses, programmes… filtrées par catégorie et par proximité, d'un seul geste.
class OpportunitesListScreen extends ConsumerWidget {
  const OpportunitesListScreen({super.key});

  static const _categories = <(OpportuniteType?, String)>[
    (null, 'Toutes'),
    (OpportuniteType.formationGratuite, 'Formations'),
    (OpportuniteType.bourse, 'Bourses'),
    (OpportuniteType.programme, 'Programmes'),
    (OpportuniteType.appelCandidature, 'Appels'),
    (OpportuniteType.concours, 'Concours'),
    (OpportuniteType.accompagnement, 'Accompagnement'),
    (OpportuniteType.insertion, 'Insertion'),
    (OpportuniteType.autre, 'Autres'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final type = ref.watch(opportuniteTypeFilterProvider);
    final presDeChezMoi = ref.watch(opportunitePresDeChezMoiProvider);
    final text = Theme.of(context).textTheme;
    final inset = AppSpace.inset(context);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                inset,
                AppSpace.md,
                inset,
                AppSpace.xs,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Offres', style: text.headlineMedium),
                        Text(
                          'Formations, bourses et programmes pour vous',
                          style: text.bodyMedium?.copyWith(
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 52,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(
                  horizontal: inset,
                  vertical: AppSpace.xs,
                ),
                children: [
                  FilterChip(
                    avatar: Icon(
                      Icons.near_me_outlined,
                      size: 16,
                      color: presDeChezMoi ? Colors.white : AppColors.muted,
                    ),
                    label: const Text('Près de chez moi'),
                    selected: presDeChezMoi,
                    onSelected: (v) =>
                        ref
                                .read(opportunitePresDeChezMoiProvider.notifier)
                                .state =
                            v,
                  ),
                  const SizedBox(width: AppSpace.xs),
                  Container(
                    width: 1,
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    color: AppColors.border,
                  ),
                  const SizedBox(width: AppSpace.xs),
                  for (final c in _categories) ...[
                    ChoiceChip(
                      avatar: c.$1 == null
                          ? null
                          : Icon(
                              opportuniteIcon(c.$1!),
                              size: 16,
                              color: type == c.$1
                                  ? Colors.white
                                  : AppColors.muted,
                            ),
                      label: Text(c.$2),
                      selected: type == c.$1,
                      onSelected: (_) =>
                          ref
                                  .read(opportuniteTypeFilterProvider.notifier)
                                  .state =
                              c.$1,
                    ),
                    const SizedBox(width: AppSpace.xs),
                  ],
                ],
              ),
            ),
            Expanded(
              child: PaginatedListView<Opportunite>(
                key: ValueKey('$type-$presDeChezMoi'),
                pageSize: 20,
                emptyTitle: 'Aucune offre pour l’instant',
                emptyMessage: presDeChezMoi
                    ? 'Rien dans votre commune ni votre région pour le moment. Élargissez à tout le Mali.'
                    : 'Aucune offre dans cette catégorie pour le moment. Revenez bientôt.',
                emptyIcon: AppIcons.opportunites,
                emptyActionLabel: presDeChezMoi ? 'Voir tout le Mali' : null,
                onEmptyAction: presDeChezMoi
                    ? () =>
                          ref
                                  .read(
                                    opportunitePresDeChezMoiProvider.notifier,
                                  )
                                  .state =
                              false
                    : null,
                fetchPage: (page, size) => ref
                    .read(opportuniteRepositoryProvider)
                    .list(
                      type: type,
                      presDeChezMoi: presDeChezMoi,
                      page: page,
                      size: size,
                    ),
                itemBuilder: (context, item) => OpportuniteCard(
                  item: item,
                  onTap: () => context.push('/opportunites/${item.id}'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
