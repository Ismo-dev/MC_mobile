import 'package:flutter/material.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/widgets/app_list_tile.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';
import 'package:mlc_mobile/core/widgets/facts_card.dart';
import 'package:mlc_mobile/core/widgets/status_panel.dart';
import 'package:mlc_mobile/features/portfolio/presentation/portfolio_media_preview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/core/errors/app_failure.dart';
import 'package:mlc_mobile/core/media/ouvrir_fichier.dart';
import 'package:mlc_mobile/core/utils/snackbars.dart';
import 'package:mlc_mobile/core/utils/date_format.dart';
import 'package:mlc_mobile/core/widgets/app_button.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/state_views.dart';
import 'package:mlc_mobile/features/preuves/domain/preuve_models.dart';
import 'package:mlc_mobile/features/preuves/presentation/preuve_providers.dart';
import 'package:mlc_mobile/features/validations/domain/validation_statut.dart';

/// Route : /preuves/:id
/// Un document (PDF, Word…) s'ouvre avec l'application de l'appareil ; une image s'affiche directement.

class PreuveDetailScreen extends ConsumerWidget {
  const PreuveDetailScreen({super.key, this.id});
  final String? id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = this.id;
    if (id == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const ErrorView(error: NotFoundFailure()),
      );
    }
    final value = ref.watch(preuveDetailProvider(id));
    return value.when(
      loading: () =>
          Scaffold(appBar: AppBar(), body: const LoadingView(lines: 4)),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorView(
          error: e,
          onRetry: () => ref.invalidate(preuveDetailProvider(id)),
        ),
      ),
      data: (p) => _Content(preuve: p),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.preuve});
  final Preuve preuve;

  static (PanelTone, String, String) _etat(ValidationStatut? s) => switch (s) {
    null => (
      PanelTone.neutral,
      'Pas encore examinée',
      'Demandez une validation pour faire confirmer cette preuve.',
    ),
    ValidationStatut.enAttente => (
      PanelTone.pending,
      'En cours d’examen',
      'Un évaluateur examine cette preuve.',
    ),
    ValidationStatut.approuvee => (
      PanelTone.success,
      'Preuve confirmée',
      'Elle appuie votre compétence.',
    ),
    ValidationStatut.rejetee => (
      PanelTone.danger,
      'Preuve refusée',
      'Vous pouvez en ajouter une autre ou redemander une validation.',
    ),
  };

  @override
  Widget build(BuildContext context) {
    final statut = preuve.statut;
    final (tone, titre, message) = _etat(statut);
    final redemander = statut == null || statut == ValidationStatut.rejetee;
    return AppPage(
      eyebrow: 'Preuve',
      title: preuve.type.label,
      subtitle: preuve.competenceNom,
      bottomBar: redemander
          ? BottomActionBar(
              child: AppButton(
                label: statut == null
                    ? 'Demander une validation'
                    : 'Demander une nouvelle validation',
                onPressed: () => context.push(
                  '/validations/demander?competenceId=${preuve.citoyenCompetenceId}&preuveId=${preuve.id}',
                ),
              ),
            )
          : null,
      slivers: [
        SliverBody(
          spacing: AppSpace.md,
          children: [
            StatusPanel(tone: tone, title: titre, message: message),
            FactsCard(
              facts: [
                Fact(
                  'Ajoutée le',
                  formatDateFr(preuve.date),
                  icon: AppIcons.calendar,
                ),
                Fact(
                  'Fichier',
                  preuve.fichierNom ?? 'Non disponible',
                  icon: AppIcons.document,
                ),
              ],
            ),
            if (preuve.isImage && preuve.fichierUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                // Fichier privé : chargé avec le jeton de connexion (une NetworkImage échouerait).
                child: PortfolioMediaPreview(
                  url: preuve.fichierUrl!,
                  height: 240,
                  width: double.infinity,
                  cacheWidth:
                      800, // jamais l'image pleine résolution en mémoire
                ),
              ),
            if (!preuve.isImage && preuve.fichierUrl != null)
              _BoutonOuvrir(url: preuve.fichierUrl!, nom: preuve.fichierNom),
            const SizedBox(height: AppSpace.xs),
            AppListGroup(
              title: 'Liée à',
              children: [
                AppListTile(
                  icon: AppIcons.competences,
                  iconColor: AppColors.green,
                  iconBackground: AppColors.greenSoft,
                  title: preuve.competenceNom,
                  subtitle: 'Voir la compétence',
                  onTap: () => context.push(
                    '/competences/${preuve.citoyenCompetenceId}',
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

/// Télécharge puis ouvre le document de la preuve.
class _BoutonOuvrir extends ConsumerStatefulWidget {
  const _BoutonOuvrir({required this.url, this.nom});
  final String url;
  final String? nom;

  @override
  ConsumerState<_BoutonOuvrir> createState() => _BoutonOuvrirState();
}

class _BoutonOuvrirState extends ConsumerState<_BoutonOuvrir> {
  bool _enCours = false;

  Future<void> _ouvrir() async {
    setState(() => _enCours = true);
    try {
      await ouvrirFichierProtege(ref, widget.url, nom: widget.nom);
    } catch (e) {
      if (mounted) showError(context, failureMessage(e));
    } finally {
      if (mounted) setState(() => _enCours = false);
    }
  }

  @override
  Widget build(BuildContext context) => AppButton(
    label: 'Ouvrir le document',
    icon: Icons.open_in_new,
    variant: AppButtonVariant.secondary,
    isLoading: _enCours,
    onPressed: _ouvrir,
  );
}
