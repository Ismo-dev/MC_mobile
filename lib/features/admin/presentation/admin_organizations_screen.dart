import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/widgets/app_avatar.dart';
import 'package:mlc_mobile/core/widgets/app_card.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';
import 'package:mlc_mobile/core/widgets/reveal.dart';
import 'package:mlc_mobile/core/widgets/state_views.dart';
import 'package:mlc_mobile/core/widgets/status_badge.dart';
import 'package:mlc_mobile/features/admin/domain/admin_models.dart';
import 'package:mlc_mobile/features/admin/presentation/admin_providers.dart';

/// Organisations inscrites : nom, contact, présentation et statut de vérification.
class AdminOrganizationsScreen extends ConsumerWidget {
  const AdminOrganizationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final organizations = ref.watch(adminOrganizationsProvider);
    final n = organizations.asData?.value.length;
    return AppPage(
      eyebrow: 'Administration',
      title: 'Organisations',
      subtitle: n == null
          ? null
          : '$n organisation${n > 1 ? 's' : ''} inscrite${n > 1 ? 's' : ''}',
      onRefresh: () => ref.refresh(adminOrganizationsProvider.future),
      slivers: [
        ...organizations.when(
          loading: () => [const SliverToBoxAdapter(child: SkeletonCard())],
          error: (error, _) => [
            SliverToBoxAdapter(
              child: ErrorView(
                error: error,
                onRetry: () => ref.invalidate(adminOrganizationsProvider),
              ),
            ),
          ],
          data: (items) => items.isEmpty
              ? [
                  const SliverToBoxAdapter(
                    child: EmptyView(
                      icon: Icons.apartment_outlined,
                      message: 'Aucune organisation enregistrée.',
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
                      child: _OrganizationCard(item: items[i]),
                    ),
                  ),
                ],
        ),
      ],
    );
  }
}

class _OrganizationCard extends StatelessWidget {
  const _OrganizationCard({required this.item});
  final AdminOrganization item;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final (label, tone) = switch (item.status) {
      'APPROUVEE' => ('Approuvée', BadgeTone.success),
      'REJETEE' => ('Rejetée', BadgeTone.error),
      'SUSPENDUE' => ('Suspendue', BadgeTone.error),
      'EN_ATTENTE' => ('À vérifier', BadgeTone.accent),
      _ => (item.status, BadgeTone.neutral),
    };
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppAvatar(name: item.name, size: 44),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: text.titleMedium),
                if (item.email?.isNotEmpty == true)
                  Text(
                    item.email!,
                    style: text.bodySmall?.copyWith(color: AppColors.muted),
                  ),
                if (item.description?.isNotEmpty == true) ...[
                  const SizedBox(height: AppSpace.xxs),
                  Text(item.description!, style: text.bodyMedium),
                ],
                const SizedBox(height: AppSpace.xs),
                StatusBadge(label: label, tone: tone),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
