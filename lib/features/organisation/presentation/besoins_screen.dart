import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';
import 'package:mlc_mobile/core/widgets/reveal.dart';
import 'package:mlc_mobile/core/widgets/state_views.dart';
import 'package:mlc_mobile/features/organisation/domain/organisation_models.dart';
import 'package:mlc_mobile/features/organisation/presentation/besoin_widgets.dart';
import 'package:mlc_mobile/features/organisation/presentation/organisation_providers.dart';

/// Besoins de l'organisation, filtrables par état.
class BesoinsScreen extends ConsumerStatefulWidget {
  const BesoinsScreen({super.key});
  @override
  ConsumerState<BesoinsScreen> createState() => _BesoinsScreenState();
}

class _BesoinsScreenState extends ConsumerState<BesoinsScreen> {
  StatutBesoin? _statut;

  @override
  Widget build(BuildContext context) {
    final besoins = ref.watch(besoinsProvider);
    return AppPage(
      title: 'Mes besoins',
      subtitle: 'Les compétences que vous recherchez',
      onRefresh: () => ref.refresh(besoinsProvider.future),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/organisation/besoins/nouveau'),
        icon: const Icon(AppIcons.add),
        label: const Text('Nouveau besoin'),
      ),
      slivers: [
        SliverToBoxAdapter(
          child: SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
              children: [
                for (final s in <StatutBesoin?>[
                  null,
                  ...StatutBesoin.values,
                ]) ...[
                  ChoiceChip(
                    label: Text(s == null ? 'Tous' : s.label),
                    selected: _statut == s,
                    onSelected: (_) => setState(() => _statut = s),
                  ),
                  const SizedBox(width: AppSpace.xs),
                ],
              ],
            ),
          ),
        ),
        ...besoins.when(
          loading: () => [
            SliverList.list(
              children: const [
                SkeletonCard(),
                SizedBox(height: AppSpace.sm),
                SkeletonCard(),
                SizedBox(height: AppSpace.sm),
                SkeletonCard(),
              ],
            ),
          ],
          error: (e, _) => [
            SliverFillRemaining(
              hasScrollBody: false,
              child: ErrorView(
                error: e,
                onRetry: () => ref.invalidate(besoinsProvider),
              ),
            ),
          ],
          data: (items) {
            final filtres = _statut == null
                ? items
                : items.where((b) => b.statut == _statut).toList();
            if (filtres.isEmpty) {
              return [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyView(
                    icon: AppIcons.opportunites,
                    title: _statut == null ? 'Aucun besoin' : null,
                    message: _statut == null
                        ? 'Décrivez un poste ou une mission : les compétences, le niveau, le lieu. '
                              'Nous vous proposerons des talents.'
                        : 'Aucun besoin « ${_statut!.label.toLowerCase()} ».',
                    actionLabel: _statut == null ? 'Publier un besoin' : null,
                    onAction: _statut == null
                        ? () => context.push('/organisation/besoins/nouveau')
                        : null,
                  ),
                ),
              ];
            }
            return [
              SliverPadding(
                padding: const EdgeInsets.only(top: AppSpace.xs, bottom: 96),
                sliver: SliverList.separated(
                  itemCount: filtres.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpace.sm),
                  itemBuilder: (_, i) => Reveal(
                    index: i,
                    child: BesoinCard(
                      besoin: filtres[i],
                      onTap: () => context.push(
                        '/organisation/besoins/${filtres[i].id}',
                      ),
                    ),
                  ),
                ),
              ),
            ];
          },
        ),
      ],
    );
  }
}
