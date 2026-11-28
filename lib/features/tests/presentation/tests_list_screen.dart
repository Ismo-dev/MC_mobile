import 'package:flutter/material.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_theme.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/widgets/app_banner.dart';
import 'package:mlc_mobile/core/widgets/app_card.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/paginated_list_view.dart';
import 'package:mlc_mobile/core/widgets/stamp_badge.dart';
import 'package:mlc_mobile/core/widgets/status_badge.dart';
import 'package:mlc_mobile/features/tests/domain/test_numerique_models.dart';
import 'package:mlc_mobile/features/tests/presentation/test_numerique_providers.dart';

class TestsListScreen extends ConsumerWidget {
  const TestsListScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(),
    body: PaginatedListView<TestNumerique>(
      pageSize: 20,
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PageHeading(title: 'Tests numériques'),
          const SizedBox(height: AppSpace.md),
          const InfoBanner(
            tone: InfoTone.accent,
            icon: AppIcons.tests,
            message:
                'Un test réussi vous donne le badge « Compétence testée » et devient une preuve. '
                'Ce n’est pas une certification officielle.',
          ),
        ],
      ),
      emptyTitle: 'Aucun test pour l’instant',
      emptyMessage:
          'Les tests apparaissent ici pour les compétences de votre passeport.',
      emptyIcon: AppIcons.tests,
      emptyActionLabel: 'Déclarer une compétence',
      onEmptyAction: () => context.push('/competences/ajouter'),
      fetchPage: (page, size) => ref
          .read(testNumeriqueRepositoryProvider)
          .list(page: page, size: size),
      itemBuilder: (context, item) =>
          TestCard(test: item, onTap: () => context.push('/tests/${item.id}')),
    ),
  );
}

/// Carte d'un test : titre, compétence, durée, nombre de questions et dernier résultat.
class TestCard extends StatelessWidget {
  const TestCard({super.key, required this.test, this.onTap});
  final TestNumerique test;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final dernier = test.lastResult;
    return AppCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.goldSoft,
              borderRadius: BorderRadius.circular(AppRadius.field),
            ),
            child: const Icon(AppIcons.tests, color: AppColors.goldDeep),
          ),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(test.title, style: text.titleMedium),
                const SizedBox(height: 2),
                Text(
                  test.competenceName,
                  style: text.bodySmall?.copyWith(color: AppColors.muted),
                ),
                const SizedBox(height: AppSpace.xs),
                Wrap(
                  spacing: AppSpace.sm,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (test.durationMinutes != null)
                      _Meta(
                        icon: AppIcons.clock,
                        label: '${test.durationMinutes} min',
                      ),
                    if (test.questionCount > 0)
                      _Meta(
                        icon: Icons.help_outline_rounded,
                        label: '${test.questionCount} questions',
                      ),
                    if (dernier != null)
                      StampBadge(
                        label: dernier.passed
                            ? 'Réussi · ${dernier.score.toStringAsFixed(0)} %'
                            : 'À retenter · ${dernier.score.toStringAsFixed(0)} %',
                        icon: dernier.passed
                            ? Icons.task_alt_rounded
                            : Icons.refresh_rounded,
                        tone: dernier.passed
                            ? BadgeTone.success
                            : BadgeTone.neutral,
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (onTap != null)
            const Icon(AppIcons.chevron, color: AppColors.muted),
        ],
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.label});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 15, color: AppColors.muted),
      const SizedBox(width: 4),
      Text(
        label,
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: AppColors.muted),
      ),
    ],
  );
}
