import 'package:flutter/material.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/widgets/app_list_tile.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';
import 'package:mlc_mobile/core/widgets/facts_card.dart';
import 'package:mlc_mobile/core/widgets/status_panel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/core/errors/app_failure.dart';
import 'package:mlc_mobile/core/utils/date_format.dart';
import 'package:mlc_mobile/core/widgets/app_button.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/state_views.dart';
import 'package:mlc_mobile/features/validations/domain/validation_models.dart';
import 'package:mlc_mobile/features/validations/domain/validation_statut.dart';
import 'package:mlc_mobile/features/validations/presentation/validation_labels.dart';
import 'package:mlc_mobile/features/validations/presentation/validation_providers.dart';
import 'package:mlc_mobile/shared/widgets/validation_status_badge.dart';
import 'package:mlc_mobile/features/contestations/presentation/contester_sheet.dart';

/// Route : /validations/:id. Lecture seule, avec un raccourci pour refaire une demande après un refus.
class ValidationDetailScreen extends ConsumerWidget {
  const ValidationDetailScreen({super.key, this.id});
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
    final value = ref.watch(validationDetailProvider(id));
    return value.when(
      loading: () =>
          Scaffold(appBar: AppBar(), body: const LoadingView(lines: 4)),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorView(
          error: e,
          onRetry: () => ref.invalidate(validationDetailProvider(id)),
        ),
      ),
      data: (v) => _Content(validation: v),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.validation});
  final Validation validation;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final v = validation;
    final tone = switch (v.statut) {
      ValidationStatut.approuvee => PanelTone.success,
      ValidationStatut.enAttente => PanelTone.pending,
      ValidationStatut.rejetee => PanelTone.danger,
    };
    final decidee = v.statut != ValidationStatut.enAttente;
    return AppPage(
      eyebrow: v.type.label,
      title: v.competenceNom,
      bottomBar: v.statut == ValidationStatut.rejetee
          ? BottomActionBar(
              child: AppButton(
                label: 'Demander une nouvelle validation',
                onPressed: () => context.push(
                  '/validations/demander?competenceId=${v.citoyenCompetenceId}${v.preuveId != null ? '&preuveId=${v.preuveId}' : ''}',
                ),
              ),
            )
          : null,
      slivers: [
        SliverBody(
          spacing: AppSpace.md,
          children: [
            StatusPanel(
              tone: tone,
              icon: validationIcon(v.statut),
              title: v.statut.label,
              message: validationStatutHelp(v.statut),
            ),
            FactsCard(
              facts: [
                Fact(
                  'Demandée le',
                  formatDateFr(v.dateDemande),
                  icon: AppIcons.calendar,
                ),
                Fact(
                  'Décision',
                  v.dateDecision == null
                      ? 'En attente'
                      : formatDateFr(v.dateDecision!),
                  icon: Icons.gavel_rounded,
                ),
                if (v.validateurLabel != null)
                  Fact(
                    'Examinée par',
                    v.validateurLabel!,
                    icon: Icons.apartment_rounded,
                  ),
              ],
            ),
            if (v.commentaire != null)
              Container(
                padding: const EdgeInsets.all(AppSpace.md),
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(
                      color: validationAccentColor(v.statut),
                      width: 3,
                    ),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Commentaire de l’évaluateur',
                      style: text.labelMedium?.copyWith(color: AppColors.muted),
                    ),
                    const SizedBox(height: AppSpace.xxs),
                    Text(
                      '« ${v.commentaire!} »',
                      style: text.bodyLarge?.copyWith(
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            AppListGroup(
              title: 'Liée à',
              children: [
                AppListTile(
                  icon: AppIcons.competences,
                  iconColor: AppColors.green,
                  iconBackground: AppColors.greenSoft,
                  title: v.competenceNom,
                  subtitle: 'Voir la compétence',
                  onTap: () =>
                      context.push('/competences/${v.citoyenCompetenceId}'),
                ),
                if (v.preuveId != null)
                  AppListTile(
                    icon: AppIcons.preuves,
                    title: 'Preuve associée',
                    onTap: () => context.push('/preuves/${v.preuveId}'),
                  ),
              ],
            ),
            if (decidee)
              // Une décision n'est jamais modifiée : la contester demande un réexamen et, si elle est acceptée,
              // une nouvelle décision est enregistrée.
              AppButton(
                label: 'Contester cette décision',
                icon: Icons.rate_review_outlined,
                variant: AppButtonVariant.ghost,
                onPressed: () => ouvrirContestation(
                  context,
                  validationId: v.id,
                  competenceNom: v.competenceNom,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
