import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_theme.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/media/secure_image.dart';
import 'package:mlc_mobile/core/widgets/app_avatar.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';
import 'package:mlc_mobile/core/widgets/espace_couverture.dart';
import 'package:mlc_mobile/core/widgets/reveal.dart';
import 'package:mlc_mobile/core/widgets/section_header.dart';
import 'package:mlc_mobile/core/widgets/state_views.dart';
import 'package:mlc_mobile/features/admin/presentation/admin_home_screen.dart';
import 'package:mlc_mobile/features/admin/presentation/admin_providers.dart';
import 'package:mlc_mobile/features/agent/presentation/agent_home_screen.dart';
import 'package:mlc_mobile/features/centre_admin/presentation/centre_admin_evaluateurs_screen.dart';
import 'package:mlc_mobile/features/competences/domain/citoyen_competence.dart';
import 'package:mlc_mobile/features/competences/presentation/competences_providers.dart';
import 'package:mlc_mobile/features/home/presentation/blocks/notifications_block.dart';
import 'package:mlc_mobile/features/home/presentation/blocks/opportunites_block.dart';
import 'package:mlc_mobile/features/notifications/presentation/notification_providers.dart';
import 'package:mlc_mobile/features/organisation/presentation/organisation_home_screen.dart';
import 'package:mlc_mobile/features/parametres/presentation/suggestion_commune_card.dart';
import 'package:mlc_mobile/features/passport/presentation/passport_providers.dart';

/// Accueil selon le rôle du compte : chaque espace a le sien (un citoyen, une organisation,
/// un agent ou un administrateur ne font pas la même chose en ouvrant l'application).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(currentRoleProvider);
    if (role.isLoading && !role.hasValue) {
      return const Scaffold(body: LoadingView(lines: 4));
    }
    return switch (role.value) {
      'ORGANISATION' => const OrganisationHomeScreen(),
      'AGENT_TERRAIN' => const AgentHomeScreen(),
      'ADMIN' || 'SUPER_ADMIN' => const AdminHomeScreen(),
      'CENTRE_ADMIN' => const CentreAdminEvaluateursScreen(),
      _ => const CitoyenHomeScreen(),
    };
  }
}

/// Accueil du citoyen, sur fond blanc : salutation, carte du passeport (complétude, prochaine étape),
/// chiffres clés, actions rapides, puis les nouveautés et les offres.
class CitoyenHomeScreen extends ConsumerWidget {
  const CitoyenHomeScreen({super.key});

  Future<void> _actualiser(WidgetRef ref) async {
    ref
      ..invalidate(passportProvider)
      ..invalidate(competencesProvider)
      ..invalidate(recentNotificationsProvider);
    await ref
        .read(competencesProvider.future)
        .catchError((_) => <CitoyenCompetence>[]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final citoyen = ref.watch(passportProvider).asData?.value;
    final nonLues = ref.watch(unreadNotificationCountProvider).value ?? 0;
    return EspaceAccueil(
      titre: citoyen?.prenom ?? 'Bienvenue',
      onRefresh: () => _actualiser(ref),
      leading: Semantics(
        button: true,
        label: 'Ouvrir mon passeport',
        child: GestureDetector(
          onTap: () => context.go('/passeport'),
          child: AppAvatar(
            name: citoyen?.nomComplet ?? '',
            image: imageDepuisUrl(ref, citoyen?.photoUrl),
            size: 48,
          ),
        ),
      ),
      trailing: RoundIconButton(
        icon: nonLues > 0
            ? AppIcons.notificationsActive
            : AppIcons.notifications,
        tooltip: nonLues > 0
            ? '$nonLues notification${nonLues > 1 ? 's' : ''} non lue${nonLues > 1 ? 's' : ''}'
            : 'Notifications',
        badge: nonLues,
        onPressed: () => context.push('/notifications'),
      ),
      couverture: const Reveal(child: _CartePasseport()),
      children: const [
        _Chiffres(),
        SizedBox(height: AppSpace.lg),
        // Proposition de commune (détection ponctuelle, jamais appliquée sans accord).
        SuggestionCommuneBandeau(),
        _ActionsPrincipales(),
        SizedBox(height: AppSpace.xl),
        NotificationsBlock(),
        SizedBox(height: AppSpace.xl),
        OpportunitesBlock(),
      ],
    );
  }
}

/// Carte vert profond du passeport : numéro, complétude (barre or) et prochaine étape.
class _CartePasseport extends ConsumerWidget {
  const _CartePasseport();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final c = ref.watch(profileCompletionProvider).asData?.value;
    final citoyen = ref.watch(passportProvider).asData?.value;
    final suivante = c?.next;
    final pourcent = ((c?.ratio ?? 0) * 100).round();
    return CarteVedette(
      onTap: () => context.go('/passeport'),
      semanticLabel: 'Mon passeport, complété à $pourcent pour cent',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'PASSEPORT DE COMPÉTENCES',
                style: text.labelSmall?.copyWith(
                  color: AppColors.gold,
                  letterSpacing: 1.3,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Icon(
                AppIcons.arrowRight,
                color: Colors.white.withValues(alpha: .7),
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          Text(
            citoyen?.nomComplet ?? ' ',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.headlineSmall?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 2),
          Text(
            citoyen == null ? ' ' : 'N° ${citoyen.codePasseport}',
            style: text.labelLarge?.copyWith(
              color: Colors.white.withValues(alpha: .75),
              letterSpacing: 1,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          Row(
            children: [
              Text(
                c?.isComplete ?? false
                    ? 'Passeport complet'
                    : 'Profil complété',
                style: text.labelMedium?.copyWith(color: Colors.white),
              ),
              const Spacer(),
              Text(
                '$pourcent\u00a0%',
                style: text.labelMedium?.copyWith(
                  color: AppColors.gold,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.xs),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: c?.ratio ?? 0,
              minHeight: 6,
              color: AppColors.gold,
              backgroundColor: Colors.white.withValues(alpha: .14),
            ),
          ),
          if (suivante != null) ...[
            const SizedBox(height: AppSpace.md),
            Material(
              color: Colors.white.withValues(alpha: .10),
              borderRadius: BorderRadius.circular(AppRadius.field),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.field),
                onTap: () => context.push(suivante.route),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.sm,
                    vertical: AppSpace.sm,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: const BoxDecoration(
                          color: AppColors.gold,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.flag_rounded,
                          color: AppColors.green,
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: AppSpace.sm),
                      Expanded(
                        child: Text(
                          suivante.hint,
                          style: text.labelLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const Icon(
                        AppIcons.chevron,
                        color: Colors.white,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Trois chiffres clés sur fond gris clair : déclarées, vérifiées, en cours.
class _Chiffres extends ConsumerWidget {
  const _Chiffres();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final comps = ref.watch(competencesProvider);
    final items = comps.asData?.value;
    if (comps.hasError && items == null) return const SizedBox.shrink();
    final verifiees = items?.where((c) => c.etat.estVerifiee).length;
    final enCours = items
        ?.where((c) => c.etat == EtatCompetence.enCours)
        .length;
    Widget chiffre(int? n, String label, String route, Color accent) =>
        Expanded(
          child: Semantics(
            button: true,
            label: '${n ?? 0} $label',
            excludeSemantics: true,
            child: InkWell(
              onTap: () => context.push(route),
              borderRadius: BorderRadius.circular(14),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
                child: Column(
                  children: [
                    n == null
                        ? const SkeletonBox(width: 28, height: 28)
                        : Text(
                            '$n',
                            style: text.headlineMedium?.copyWith(color: accent),
                          ),
                    const SizedBox(height: 2),
                    Text(
                      label,
                      style: text.labelMedium?.copyWith(color: AppColors.muted),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
    Widget trait() => Container(width: 1, height: 36, color: AppColors.border);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs),
      decoration: BoxDecoration(
        color: AppColors.mist,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Row(
        children: [
          chiffre(
            items?.length,
            (items?.length ?? 0) > 1 ? 'Déclarées' : 'Déclarée',
            '/competences',
            AppColors.anthracite,
          ),
          trait(),
          chiffre(
            verifiees,
            (verifiees ?? 0) > 1 ? 'Vérifiées' : 'Vérifiée',
            '/competences',
            AppColors.green,
          ),
          trait(),
          chiffre(enCours, 'En cours', '/validations', AppColors.goldDeep),
        ],
      ),
    );
  }
}

/// Les quatre gestes qui font progresser une compétence, du plus simple au plus engageant.
class _ActionsPrincipales extends StatelessWidget {
  const _ActionsPrincipales();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(title: 'Faire avancer mon passeport'),
        ActionsRapides(
          actions: [
            ActionRapide(
              icon: AppIcons.competences,
              label: 'Déclarer',
              onTap: () => context.push('/competences/ajouter'),
            ),
            ActionRapide(
              icon: AppIcons.preuves,
              label: 'Ajouter une preuve',
              onTap: () => context.push('/preuves/ajouter'),
            ),
            ActionRapide(
              icon: AppIcons.tests,
              label: 'Passer un test',
              onTap: () => context.push('/tests'),
            ),
            ActionRapide(
              icon: AppIcons.validations,
              label: 'Faire valider',
              onTap: () => context.push('/validations/demander'),
            ),
          ],
        ),
      ],
    );
  }
}
