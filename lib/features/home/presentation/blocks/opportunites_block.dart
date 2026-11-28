import 'package:flutter/material.dart';
import 'package:mlc_mobile/core/widgets/state_views.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/features/opportunites/presentation/opportunite_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/core/errors/app_failure.dart';
import 'package:mlc_mobile/core/widgets/app_card.dart';
import 'package:mlc_mobile/core/widgets/section_header.dart';
import 'package:mlc_mobile/features/opportunites/presentation/opportunite_providers.dart';

/// Bloc « Opportunités récentes » pour la page d'accueil.
/// Les trois offres les plus récentes.
class OpportunitesBlock extends ConsumerWidget {
  const OpportunitesBlock({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final oppsAsync = ref.watch(recentOpportunitesProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Offres récentes',
          actionLabel: 'Tout voir',
          onAction: () => context.go('/opportunites'),
        ),
        oppsAsync.when(
          loading: () => const SkeletonCard(),
          error: (e, _) => AppCard(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    failureMessage(e),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                TextButton(
                  onPressed: () => ref.invalidate(recentOpportunitesProvider),
                  child: const Text('Réessayer'),
                ),
              ],
            ),
          ),
          data: (items) => items.isEmpty
              ? AppCard(
                  tone: AppCardTone.soft,
                  child: Text(
                    'Aucune offre pour le moment.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                )
              : Column(
                  children: [
                    for (var i = 0; i < items.length; i++) ...[
                      if (i > 0) const SizedBox(height: AppSpace.sm),
                      OpportuniteCard(
                        item: items[i],
                        onTap: () =>
                            context.push('/opportunites/${items[i].id}'),
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}
