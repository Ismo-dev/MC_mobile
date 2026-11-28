import 'package:flutter/material.dart';
import 'package:mlc_mobile/core/widgets/pill_tab_bar.dart';
import 'package:mlc_mobile/core/widgets/espace_couverture.dart';
import 'package:mlc_mobile/features/notifications/presentation/notification_providers.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/app_list_tile.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/core/errors/app_failure.dart';
import 'package:mlc_mobile/core/widgets/state_views.dart';
import 'package:mlc_mobile/features/admin/presentation/admin_providers.dart';

class AdminHomeScreen extends ConsumerWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final access = ref.watch(isAdminProvider);
    return access.when(
      loading: () =>
          Scaffold(appBar: AppBar(), body: const LoadingView(lines: 3)),
      error: (error, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorView(
          error: error,
          onRetry: () => ref.invalidate(isAdminProvider),
        ),
      ),
      data: (allowed) => allowed
          ? const _TableauDeBord()
          : Scaffold(
              appBar: const TitreBarre(title: 'Administration'),
              body: const _ForbiddenAdminView(),
            ),
    );
  }
}

/// Tableau de bord de l'administration : chiffres clés et accès aux écrans de gestion.
class _TableauDeBord extends ConsumerWidget {
  const _TableauDeBord();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(adminDashboardProvider);
    final superAdmin = ref.watch(isSuperAdminProvider).value ?? false;
    final nonLues = ref.watch(unreadNotificationCountProvider).value ?? 0;
    final d = dashboard.asData?.value;
    String n(int? v) => v == null ? '–' : '$v';
    return EspaceAccueil(
      surTitre: superAdmin ? 'Super administration' : 'Administration',
      titre: 'Pilotage',
      trailing: RoundIconButton(
        icon: nonLues > 0
            ? AppIcons.notificationsActive
            : AppIcons.notifications,
        tooltip: 'Notifications',
        badge: nonLues,
        onPressed: () => context.push('/notifications'),
      ),
      onRefresh: () async => ref.refresh(adminDashboardProvider.future),
      couverture: dashboard.hasError
          ? ErrorView(
              error: dashboard.error!,
              onRetry: () => ref.invalidate(adminDashboardProvider),
            )
          : CarteVedette(
              child: ChiffresVedette(
                titre: 'La plateforme',
                colonnes: 2,
                chiffres: [
                  (n(d?.citoyens), 'Citoyens'),
                  (n(d?.organisations), 'Organisations'),
                  (n(d?.validations), 'Validations'),
                  (n(d?.tests), 'Tests'),
                ],
              ),
            ),
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppListGroup(
              title: 'Gestion',
              children: [
                AppListTile(
                  icon: AppIcons.validations,
                  title: 'Validations',
                  subtitle: 'Demandes de validation',
                  onTap: () => context.push('/admin/validations'),
                ),
                AppListTile(
                  icon: Icons.apartment_outlined,
                  title: 'Organisations',
                  subtitle: 'Dossiers et accréditation',
                  onTap: () => context.push('/admin/organisations'),
                ),
                AppListTile(
                  icon: AppIcons.opportunites,
                  title: 'Offres',
                  subtitle: 'Publication et statuts',
                  onTap: () => context.push('/admin/opportunites'),
                ),
                AppListTile(
                  icon: AppIcons.tests,
                  title: 'Tests numériques',
                  subtitle: 'Banque de QCM',
                  onTap: () => context.push('/admin/tests'),
                ),
                if (superAdmin)
                  AppListTile(
                    icon: Icons.manage_accounts_outlined,
                    iconColor: AppColors.goldDeep,
                    iconBackground: AppColors.goldSoft,
                    title: 'Comptes et rôles',
                    subtitle: 'Réservé à la super administration',
                    onTap: () => context.push('/admin/utilisateurs'),
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _ForbiddenAdminView extends StatelessWidget {
  const _ForbiddenAdminView();

  @override
  Widget build(BuildContext context) =>
      const ErrorView(error: ForbiddenFailure());
}
