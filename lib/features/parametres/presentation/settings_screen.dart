import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/app/router/routes.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/errors/app_failure.dart';
import 'package:mlc_mobile/core/media/secure_image.dart';
import 'package:mlc_mobile/core/widgets/app_avatar.dart';
import 'package:mlc_mobile/core/widgets/app_button.dart';
import 'package:mlc_mobile/core/widgets/app_card.dart';
import 'package:mlc_mobile/core/widgets/app_dialogs.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/app_list_tile.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';
import 'package:mlc_mobile/features/admin/presentation/admin_providers.dart';
import 'package:mlc_mobile/features/auth/presentation/auth_providers.dart';
import 'package:mlc_mobile/features/evaluateur/presentation/evaluateur_providers.dart';
import 'package:mlc_mobile/features/passport/presentation/passport_providers.dart';

/// Onglet « Plus » : le compte, les espaces selon le rôle, les réglages de l'application.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static String _libelleRole(String? role) => switch (role) {
    'ORGANISATION' => 'Organisation',
    'ADMIN' => 'Administration',
    'SUPER_ADMIN' => 'Super administration',
    'CENTRE_ADMIN' => 'Administration de centre',
    'AGENT_TERRAIN' => 'Agent de terrain',
    _ => 'Citoyen',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(currentRoleProvider).value;
    final citoyen = role == null || role == 'CITOYEN';
    final isAdmin = role == 'ADMIN' || role == 'SUPER_ADMIN';
    final isCentreAdmin = role == 'CENTRE_ADMIN';
    final isOrganisation = role == 'ORGANISATION';
    final isAgent = role == 'AGENT_TERRAIN';
    final isEvaluator =
        ref.watch(evaluatorCentresProvider).value?.isNotEmpty == true;
    final profil = citoyen ? ref.watch(passportProvider).asData?.value : null;
    final text = Theme.of(context).textTheme;

    return AppPage(
      title: 'Plus',
      showBack: false,
      slivers: [
        SliverBody(
          spacing: AppSpace.lg,
          children: [
            if (citoyen)
              AppCard(
                onTap: () => context.go('/passeport'),
                child: Row(
                  children: [
                    AppAvatar(
                      name: profil?.nomComplet ?? '',
                      image: imageDepuisUrl(ref, profil?.photoUrl),
                      size: 52,
                    ),
                    const SizedBox(width: AppSpace.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profil?.nomComplet ?? 'Mon passeport',
                            style: text.titleMedium,
                          ),
                          Text(
                            profil == null
                                ? _libelleRole(role)
                                : 'N° ${profil.codePasseport}',
                            style: text.labelMedium?.copyWith(
                              color: AppColors.goldDeep,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(AppIcons.chevron, color: AppColors.muted),
                  ],
                ),
              )
            else
              Text(
                _libelleRole(role),
                style: text.titleMedium?.copyWith(color: AppColors.muted),
              ),
            AppListGroup(
              title: 'Mon compte',
              children: [
                AppListTile(
                  icon: AppIcons.person,
                  title: 'Coordonnées',
                  subtitle: 'Téléphone et adresse e-mail',
                  onTap: () => context.push('/parametres/compte'),
                ),
                if (citoyen) ...[
                  AppListTile(
                    icon: AppIcons.location,
                    title: 'Lieu de vie',
                    subtitle: 'Commune, quartier, ou diaspora',
                    onTap: () => context.push('/passeport/localisation'),
                  ),
                  AppListTile(
                    icon: Icons.my_location_rounded,
                    title: 'Position et consentement',
                    subtitle: 'Aucune position n’est enregistrée',
                    onTap: () => context.push('/parametres/localisation'),
                  ),
                ],
                AppListTile(
                  icon: AppIcons.lock,
                  title: 'Sécurité',
                  subtitle: 'Mot de passe',
                  onTap: () => context.push('/parametres/securite'),
                ),
              ],
            ),
            if (citoyen)
              AppListGroup(
                title: 'Mes échanges',
                children: [
                  AppListTile(
                    icon: AppIcons.relations,
                    title: 'Mises en relation',
                    subtitle: 'Demandes des organisations',
                    onTap: () => context.push('/relations'),
                  ),
                  AppListTile(
                    icon: Icons.rate_review_outlined,
                    title: 'Contester ou corriger',
                    subtitle: 'Une décision ou une information de mon profil',
                    onTap: () => context.push('/parametres/corrections'),
                  ),
                ],
              ),
            if (isOrganisation)
              AppListGroup(
                title: 'Mon organisation',
                children: [
                  AppListTile(
                    icon: Icons.apartment_rounded,
                    title: 'Profil de l’organisation',
                    subtitle: 'Identité juridique, siège, responsable',
                    onTap: () => context.push('/organisation/profil'),
                  ),
                  AppListTile(
                    icon: AppIcons.document,
                    title: 'Pièces justificatives',
                    subtitle: 'RCCM, NIF, statuts…',
                    onTap: () => context.push('/organisation/documents'),
                  ),
                  AppListTile(
                    icon: AppIcons.relations,
                    title: 'Mises en relation',
                    subtitle: 'Vos demandes aux talents',
                    onTap: () => context.push('/relations'),
                  ),
                  AppListTile(
                    icon: AppIcons.opportunites,
                    title: 'Offres et opportunités',
                    subtitle: 'Formations, appels, programmes',
                    onTap: () => context.go('/opportunites'),
                  ),
                ],
              ),
            if (isAgent)
              AppListGroup(
                title: 'Terrain',
                children: [
                  AppListTile(
                    icon: Icons.person_add_alt_1_rounded,
                    title: 'Inscrire un citoyen',
                    subtitle: 'Avec son code de consentement',
                    onTap: () => context.push('/agent/inscription'),
                  ),
                ],
              ),
            if (isEvaluator || isCentreAdmin || isAdmin)
              AppListGroup(
                title: 'Espaces professionnels',
                children: [
                  if (isEvaluator)
                    AppListTile(
                      icon: AppIcons.validations,
                      title: 'Espace évaluateur',
                      subtitle: 'Demandes à évaluer dans mon centre',
                      onTap: () => context.push('/evaluateur'),
                    ),
                  if (isCentreAdmin)
                    AppListTile(
                      icon: AppIcons.training,
                      title: 'Évaluateurs du centre',
                      subtitle: 'Désignations et habilitations',
                      onTap: () => context.push('/centre-admin/evaluateurs'),
                    ),
                  if (isAdmin)
                    AppListTile(
                      icon: Icons.admin_panel_settings_outlined,
                      iconColor: AppColors.goldDeep,
                      iconBackground: AppColors.goldSoft,
                      title: 'Administration',
                      subtitle:
                          'Utilisateurs, organisations, validations, tests',
                      onTap: () => context.push('/admin'),
                    ),
                ],
              ),
            AppListGroup(
              title: 'Application',
              children: [
                AppListTile(
                  icon: AppIcons.tune,
                  title: 'Préférences',
                  subtitle: 'Notifications et économie de données',
                  onTap: () => context.push('/parametres/preferences'),
                ),
                AppListTile(
                  icon: AppIcons.document,
                  title: 'Conditions d’utilisation',
                  onTap: () => context.push('/parametres/conditions'),
                ),
              ],
            ),
            AppButton(
              label: 'Se déconnecter',
              icon: AppIcons.logout,
              variant: AppButtonVariant.danger,
              onPressed: () => _logout(context, ref),
            ),
            Text(
              'MaliCompétences · le passeport de vos compétences',
              textAlign: TextAlign.center,
              style: text.bodySmall?.copyWith(color: AppColors.muted),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final yes = await confirmDialog(
      context,
      title: 'Se déconnecter ?',
      message: 'Vous devrez vous reconnecter pour accéder à votre compte.',
      confirmLabel: 'Déconnexion',
      destructive: true,
    );
    if (!yes || !context.mounted) return;
    try {
      await ref.read(authControllerProvider.notifier).logout();
      if (context.mounted) context.go(AppRoutes.login);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(failureMessage(error))));
      }
    }
  }
}
