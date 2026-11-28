import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/widgets/app_avatar.dart';
import 'package:mlc_mobile/core/widgets/app_button.dart';
import 'package:mlc_mobile/core/widgets/app_card.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';
import 'package:mlc_mobile/core/widgets/stamp_badge.dart';
import 'package:mlc_mobile/core/widgets/state_views.dart';
import 'package:mlc_mobile/core/widgets/status_badge.dart';
import 'package:mlc_mobile/features/organisation/domain/organisation_models.dart';
import 'package:mlc_mobile/features/organisation/presentation/organisation_providers.dart';

/// Profil de l'organisation : présentation, identité juridique, coordonnées et responsable.
class OrganisationProfilScreen extends ConsumerWidget {
  const OrganisationProfilScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(organisationProfilProvider);
    return value.when(
      loading: () =>
          Scaffold(appBar: AppBar(), body: const LoadingView(lines: 4)),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorView(
          error: e,
          onRetry: () => ref.invalidate(organisationProfilProvider),
        ),
      ),
      data: (p) => _Profil(profil: p),
    );
  }
}

class _Profil extends ConsumerWidget {
  const _Profil({required this.profil});
  final OrganisationProfil profil;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final p = profil;
    final numeros = <(String, String?)>[
      ('RCCM', p.numeroRccm),
      ('NIF', p.nif),
      ('INPS', p.numeroInps),
      ('Récépissé', p.numeroRecepisse),
      ('Accord-cadre', p.numeroAccordCadre),
      ('Acte de création', p.referenceActe),
    ].where((e) => e.$2 != null).toList();
    return AppPage(
      title: 'Mon organisation',
      onRefresh: () async {
        ref.invalidate(organisationProfilProvider);
        await ref.read(organisationProfilProvider.future);
      },
      bottomBar: BottomActionBar(
        child: AppButton(
          label: 'Modifier le profil',
          icon: AppIcons.edit,
          onPressed: () => context.push('/organisation/profil/modifier'),
        ),
      ),
      slivers: [
        SliverBody(
          spacing: AppSpace.lg,
          children: [
            Row(
              children: [
                AppAvatar(name: p.sigle ?? p.nom, size: 56),
                const SizedBox(width: AppSpace.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.nom, style: text.titleLarge),
                      if (p.type != null)
                        Text(
                          p.type!.label,
                          style: text.labelMedium?.copyWith(
                            color: AppColors.muted,
                          ),
                        ),
                      const SizedBox(height: AppSpace.xxs),
                      _StatutBadge(p.statut),
                    ],
                  ),
                ),
              ],
            ),
            if (p.description != null)
              Text(p.description!, style: text.bodyLarge),
            AppCard(
              onTap: () => context.push('/organisation/documents'),
              child: Row(
                children: [
                  Icon(
                    p.dossierComplet
                        ? Icons.task_alt_rounded
                        : AppIcons.document,
                    color: p.dossierComplet
                        ? AppColors.green
                        : AppColors.goldDeep,
                  ),
                  const SizedBox(width: AppSpace.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Pièces justificatives', style: text.titleSmall),
                        Text(
                          p.dossierComplet
                              ? 'Dossier complet · ${p.nombreDocuments} pièce${p.nombreDocuments > 1 ? 's' : ''}'
                              : '${p.documentsManquants.length} pièce${p.documentsManquants.length > 1 ? 's' : ''} obligatoire'
                                    '${p.documentsManquants.length > 1 ? 's' : ''} à déposer',
                          style: text.bodySmall?.copyWith(
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(AppIcons.chevron, color: AppColors.muted),
                ],
              ),
            ),
            _Bloc(
              titre: 'Identité',
              lignes: [
                ('Secteur d’activité', p.secteurActivite),
                ('Forme juridique', p.formeJuridique),
                ('Effectif', p.effectif?.toString()),
                for (final (nom, valeur) in numeros) (nom, valeur),
              ],
            ),
            _Bloc(
              titre: 'Coordonnées',
              lignes: [
                (
                  'Siège',
                  [
                    p.adresse,
                    p.communeNom,
                    p.regionNom,
                  ].whereType<String>().join(', '),
                ),
                ('Téléphone', p.telephone),
                ('E-mail', p.email),
                ('Site web', p.siteWeb),
              ],
            ),
            _Bloc(
              titre: 'Responsable légal',
              lignes: [
                ('Nom', p.responsableNom),
                ('Fonction', p.responsableFonction),
                ('Téléphone', p.responsableTelephone),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _StatutBadge extends StatelessWidget {
  const _StatutBadge(this.statut);
  final StatutOrganisation statut;

  @override
  Widget build(BuildContext context) => switch (statut) {
    StatutOrganisation.approuvee => StampBadge(
      label: statut.label,
      icon: Icons.verified_rounded,
      tone: BadgeTone.success,
    ),
    StatutOrganisation.enAttente => StampBadge(
      label: statut.label,
      icon: Icons.hourglass_top_rounded,
      tone: BadgeTone.accent,
    ),
    _ => StampBadge(
      label: statut.label,
      icon: AppIcons.error,
      tone: BadgeTone.error,
    ),
  };
}

class _Bloc extends StatelessWidget {
  const _Bloc({required this.titre, required this.lignes});
  final String titre;
  final List<(String, String?)> lignes;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final remplies = lignes
        .where((l) => l.$2 != null && l.$2!.isNotEmpty)
        .toList();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(titre, style: text.titleMedium),
          const SizedBox(height: AppSpace.xs),
          if (remplies.isEmpty)
            Text(
              'Non renseigné',
              style: text.bodyMedium?.copyWith(color: AppColors.muted),
            )
          else
            for (final (nom, valeur) in remplies)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpace.xxs),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 128,
                      child: Text(
                        nom,
                        style: text.labelMedium?.copyWith(
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                    Expanded(child: Text(valeur!, style: text.bodyMedium)),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}
