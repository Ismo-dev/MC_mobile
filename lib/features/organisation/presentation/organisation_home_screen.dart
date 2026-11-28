import 'package:flutter/material.dart';
import 'package:mlc_mobile/core/widgets/app_avatar.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';
import 'package:mlc_mobile/features/notifications/presentation/notification_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/widgets/app_banner.dart';
import 'package:mlc_mobile/core/widgets/app_button.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/espace_couverture.dart';
import 'package:mlc_mobile/core/widgets/reveal.dart';
import 'package:mlc_mobile/core/widgets/section_header.dart';
import 'package:mlc_mobile/core/widgets/state_views.dart';
import 'package:mlc_mobile/features/home/presentation/blocks/notifications_block.dart';
import 'package:mlc_mobile/features/organisation/domain/organisation_models.dart';
import 'package:mlc_mobile/features/organisation/presentation/besoin_widgets.dart';
import 'package:mlc_mobile/features/organisation/presentation/organisation_providers.dart';

/// Accueil de l'organisation : statut du compte, besoins par état, actions de recrutement, derniers besoins.
class OrganisationHomeScreen extends ConsumerWidget {
  const OrganisationHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profil = ref.watch(organisationProfilProvider);
    final tableau = ref.watch(organisationTableauProvider);
    final besoins = ref.watch(besoinsProvider);
    final nonLues = ref.watch(unreadNotificationCountProvider).value ?? 0;
    final nom = profil.asData?.value.nom ?? 'Mon organisation';
    return EspaceAccueil(
      titre: nom,
      leading: AppAvatar(name: nom, size: 48),
      trailing: RoundIconButton(
        icon: nonLues > 0
            ? AppIcons.notificationsActive
            : AppIcons.notifications,
        tooltip: 'Notifications',
        badge: nonLues,
        onPressed: () => context.push('/notifications'),
      ),
      onRefresh: () async {
        ref
          ..invalidate(organisationProfilProvider)
          ..invalidate(organisationTableauProvider)
          ..invalidate(besoinsProvider);
        await ref
            .read(organisationTableauProvider.future)
            .catchError(
              (_) => const OrganisationTableauDeBord(
                statut: StatutOrganisation.enAttente,
                brouillons: 0,
                ouverts: 0,
                clotures: 0,
              ),
            );
      },
      couverture: Reveal(
        child: CarteVedette(
          onTap: () => context.push('/organisation/besoins'),
          semanticLabel: 'Mes besoins',
          child: ChiffresVedette(
            titre: 'Mes besoins',
            chiffres: [
              (
                tableau.asData == null
                    ? '–'
                    : '${tableau.asData!.value.ouverts}',
                'Publiés',
              ),
              (
                tableau.asData == null
                    ? '–'
                    : '${tableau.asData!.value.brouillons}',
                'Brouillons',
              ),
              (
                tableau.asData == null
                    ? '–'
                    : '${tableau.asData!.value.clotures}',
                'Clôturés',
              ),
            ],
          ),
        ),
      ),
      children: [
        if (profil.asData?.value case final p?) ...[_BandeauStatut(profil: p)],
        const SectionHeader(title: 'Recruter'),
        ActionsRapides(
          actions: [
            ActionRapide(
              icon: AppIcons.add,
              label: 'Publier un besoin',
              onTap: () => context.push('/organisation/besoins/nouveau'),
            ),
            ActionRapide(
              icon: AppIcons.talents,
              label: 'Chercher des talents',
              onTap: () => context.push('/talents'),
            ),
            ActionRapide(
              icon: AppIcons.relations,
              label: 'Mises en relation',
              onTap: () => context.push('/relations'),
            ),
            ActionRapide(
              icon: AppIcons.document,
              label: 'Pièces',
              onTap: () => context.push('/organisation/documents'),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.xl),
        SectionHeader(
          title: 'Derniers besoins',
          actionLabel: 'Tout voir',
          onAction: () => context.push('/organisation/besoins'),
        ),
        besoins.when(
          loading: () => const SkeletonCard(),
          error: (e, _) => ErrorView(
            error: e,
            onRetry: () => ref.invalidate(besoinsProvider),
          ),
          data: (items) => items.isEmpty
              ? EmptyView(
                  icon: AppIcons.opportunites,
                  title: 'Aucun besoin publié',
                  message: 'Décrivez les compétences que vous cherchez : nous vous proposerons des talents.',
                  actionLabel: 'Publier un besoin',
                  onAction: () => context.push('/organisation/besoins/nouveau'),
                )
              : Column(
                  children: [
                    for (final b in items.take(3)) ...[
                      BesoinCard(
                        besoin: b,
                        onTap: () =>
                            context.push('/organisation/besoins/${b.id}'),
                      ),
                      const SizedBox(height: AppSpace.sm),
                    ],
                  ],
                ),
        ),
        const SizedBox(height: AppSpace.xl),
        const NotificationsBlock(),
      ],
    );
  }
}

/// Statut de vérification : tant que l'organisation n'est pas approuvée, elle ne peut que préparer des brouillons.
class _BandeauStatut extends StatelessWidget {
  const _BandeauStatut({required this.profil});
  final OrganisationProfil profil;

  @override
  Widget build(BuildContext context) {
    final message = switch (profil.statut) {
      StatutOrganisation.approuvee when !profil.dossierComplet =>
        'Votre organisation est approuvée. Complétez votre dossier : il manque '
            '${profil.documentsManquants.length} pièce${profil.documentsManquants.length > 1 ? 's' : ''}.',
      StatutOrganisation.approuvee => null,
      StatutOrganisation.enAttente =>
        'Votre organisation est en cours de vérification. Vous pouvez préparer vos besoins en brouillon ; '
            'ils seront publiables après l’approbation.',
      StatutOrganisation.rejetee =>
        'Votre organisation n’a pas été approuvée${profil.motifStatut == null ? '.' : ' : ${profil.motifStatut}'}',
      StatutOrganisation.suspendue =>
        'Votre organisation est suspendue${profil.motifStatut == null ? '.' : ' : ${profil.motifStatut}'}',
    };
    if (message == null) return const SizedBox.shrink();
    final aDocuments = !profil.dossierComplet;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InfoBanner(
            tone: InfoTone.accent,
            icon: profil.statut == StatutOrganisation.approuvee
                ? AppIcons.document
                : Icons.hourglass_top_rounded,
            message: message,
          ),
          if (aDocuments) ...[
            const SizedBox(height: AppSpace.xs),
            Align(
              alignment: Alignment.centerLeft,
              child: AppButton(
                label: 'Compléter mon dossier',
                dense: true,
                variant: AppButtonVariant.ghost,
                icon: AppIcons.arrowRight,
                onPressed: () => context.push('/organisation/documents'),
              ),
            ),
          ],
          if (profil.statut == StatutOrganisation.rejetee ||
              profil.statut == StatutOrganisation.suspendue)
            Text(
              'Corrigez votre profil ou vos pièces, puis contactez l’administration.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: AppColors.muted),
            ),
        ],
      ),
    );
  }
}
