import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mlc_mobile/core/errors/app_failure.dart';
import 'package:mlc_mobile/core/widgets/app_avatar.dart';
import 'package:mlc_mobile/core/widgets/app_list_tile.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';
import 'package:mlc_mobile/core/widgets/status_badge.dart';
import 'package:mlc_mobile/core/widgets/state_views.dart';
import 'package:mlc_mobile/features/admin/presentation/admin_providers.dart';

/// Comptes et rôles (super administration) : identifiant, rôle et état de chaque compte.
class AdminUsersScreen extends ConsumerWidget {
  const AdminUsersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allowed = ref.watch(isSuperAdminProvider).value;
    final users = ref.watch(adminUsersProvider);
    return AppPage(
      eyebrow: 'Super administration',
      title: 'Comptes et rôles',
      onRefresh: () => ref.refresh(adminUsersProvider.future),
      slivers: [
        if (allowed == false)
          const SliverToBoxAdapter(child: ErrorView(error: ForbiddenFailure()))
        else
          ...users.when(
            loading: () => [const SliverToBoxAdapter(child: SkeletonCard())],
            error: (error, _) => [
              SliverToBoxAdapter(
                child: ErrorView(
                  error: error,
                  onRetry: () => ref.invalidate(adminUsersProvider),
                ),
              ),
            ],
            data: (items) => items.isEmpty
                ? [
                    const SliverToBoxAdapter(
                      child: EmptyView(message: 'Aucun compte à afficher.'),
                    ),
                  ]
                : [
                    SliverToBoxAdapter(
                      child: AppListGroup(
                        children: [
                          for (final user in items)
                            AppListTile(
                              leading: AppAvatar(
                                name: user.email?.isNotEmpty == true
                                    ? user.email!
                                    : (user.telephone ?? '?'),
                                size: 40,
                              ),
                              title: user.email?.isNotEmpty == true
                                  ? user.email!
                                  : (user.telephone ?? 'Compte'),
                              subtitle: _roleLabel(user.role),
                              trailing: StatusBadge(
                                label: user.actif ? 'Actif' : 'Désactivé',
                                tone: user.actif
                                    ? BadgeTone.success
                                    : BadgeTone.neutral,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
          ),
      ],
    );
  }

  static String _roleLabel(String role) => switch (role) {
    'CITOYEN' => 'Citoyen',
    'ORGANISATION' => 'Organisation',
    'EVALUATEUR' => 'Évaluateur',
    'ADMIN' => 'Administrateur',
    'SUPER_ADMIN' => 'Super-administrateur',
    'CENTRE_ADMIN' => 'Gestionnaire de centre',
    'INSTITUTION' => 'Institution',
    'AGENT_TERRAIN' => 'Agent de terrain',
    _ => role,
  };
}
