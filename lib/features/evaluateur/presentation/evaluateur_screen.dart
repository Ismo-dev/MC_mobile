import 'package:flutter/material.dart';
import 'package:mlc_mobile/core/widgets/field_label.dart';
import 'package:mlc_mobile/core/widgets/status_badge.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_theme.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/errors/app_failure.dart';
import 'package:mlc_mobile/core/utils/date_format.dart';
import 'package:mlc_mobile/core/utils/snackbars.dart';
import 'package:mlc_mobile/core/widgets/app_avatar.dart';
import 'package:mlc_mobile/core/widgets/app_banner.dart';
import 'package:mlc_mobile/core/widgets/app_button.dart';
import 'package:mlc_mobile/core/widgets/app_card.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';
import 'package:mlc_mobile/core/widgets/reveal.dart';
import 'package:mlc_mobile/core/widgets/section_header.dart';
import 'package:mlc_mobile/core/widgets/state_views.dart';
import 'package:mlc_mobile/features/competences/domain/citoyen_competence.dart';
import 'package:mlc_mobile/features/evaluateur/domain/evaluateur_models.dart';
import 'package:mlc_mobile/features/evaluateur/presentation/evaluateur_providers.dart';
import 'package:mlc_mobile/shared/widgets/competence_card.dart';

/// Espace évaluateur : mes centres, puis les demandes à évaluer (valider avec un niveau, ou rejeter).
class EvaluateurScreen extends ConsumerWidget {
  const EvaluateurScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final centres = ref.watch(evaluatorCentresProvider);
    final demandes = ref.watch(demandesEvaluationProvider);
    return AppPage(
      title: 'Espace évaluateur',
      subtitle: 'Les demandes de votre centre',
      onRefresh: () async {
        ref.invalidate(evaluatorCentresProvider);
        ref.invalidate(demandesEvaluationProvider);
        await ref.read(demandesEvaluationProvider.future);
      },
      slivers: [
        SliverToBoxAdapter(
          child: centres.when(
            loading: () => const SkeletonCard(),
            error: (e, _) => ErrorView(
              error: e,
              onRetry: () => ref.invalidate(evaluatorCentresProvider),
            ),
            data: (items) => items.isEmpty
                ? const InfoBanner(
                    tone: InfoTone.accent,
                    icon: Icons.info_outline_rounded,
                    message: 'Aucune désignation active. Demandez à l’administrateur de votre centre de vous désigner.',
                  )
                : Wrap(
                    spacing: AppSpace.xs,
                    runSpacing: AppSpace.xs,
                    children: [
                      for (final c in items)
                        Chip(
                          avatar: const Icon(
                            Icons.verified_user_outlined,
                            size: 18,
                            color: AppColors.green,
                          ),
                          label: Text(
                            c.specialite == null
                                ? c.centreNom
                                : '${c.centreNom} · ${c.specialite}',
                          ),
                        ),
                    ],
                  ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpace.lg)),
        ...demandes.when(
          loading: () => [const SliverToBoxAdapter(child: SkeletonCard())],
          error: (e, _) => [
            SliverToBoxAdapter(
              child: ErrorView(
                error: e,
                onRetry: () => ref.invalidate(demandesEvaluationProvider),
              ),
            ),
          ],
          data: (items) => [
            SliverToBoxAdapter(
              child: SectionHeader(title: 'À évaluer (${items.length})'),
            ),
            if (items.isEmpty)
              const SliverToBoxAdapter(
                child: EmptyView(
                  icon: AppIcons.validations,
                  title: 'Aucune demande',
                  message: 'Les demandes de validation adressées à votre centre apparaîtront ici.',
                ),
              )
            else
              SliverList.separated(
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: AppSpace.sm),
                itemBuilder: (_, i) => Reveal(
                  index: i,
                  child: _CarteDemande(demande: items[i]),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _CarteDemande extends ConsumerWidget {
  const _CarteDemande({required this.demande});
  final DemandeEvaluation demande;

  Future<void> _decider(
    BuildContext context,
    WidgetRef ref,
    bool approuver,
  ) async {
    final decision = await showModalBottomSheet<_Decision>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _FeuilleDecision(demande: demande, approuver: approuver),
    );
    if (decision == null || !context.mounted) return;
    try {
      await ref
          .read(evaluateurRepositoryProvider)
          .decider(
            demande.id,
            approuver: approuver,
            commentaire: decision.commentaire,
            niveauValide: decision.niveau,
          );
      ref.invalidate(demandesEvaluationProvider);
      if (context.mounted) {
        showSuccess(
          context,
          approuver ? 'Compétence validée.' : 'Demande rejetée.',
        );
      }
    } on AppFailure catch (e) {
      if (context.mounted) showError(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AppAvatar(name: demande.citoyenNom, size: 44),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      demande.citoyenNom.isEmpty
                          ? 'Candidat'
                          : demande.citoyenNom,
                      style: text.titleMedium,
                    ),
                    Text(
                      'Demande du ${formatDateFr(demande.dateDemande)}',
                      style: text.labelSmall?.copyWith(color: AppColors.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          Container(
            padding: const EdgeInsets.all(AppSpace.sm),
            decoration: BoxDecoration(
              color: AppColors.mist,
              borderRadius: BorderRadius.circular(AppRadius.field),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatusBadge(label: demande.typeLibelle, tone: BadgeTone.accent),
                const SizedBox(height: AppSpace.xs),
                Text(demande.competenceNom, style: text.titleSmall),
                const SizedBox(height: 4),
                Row(
                  children: [
                    if (demande.niveauDeclare != null) ...[
                      NiveauPoints(demande.niveauDeclare!),
                      const SizedBox(width: 6),
                      Text(
                        'Déclaré ${demande.niveauDeclare!.label.toLowerCase()}',
                        style: text.labelMedium?.copyWith(
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                demande.sansPreuve
                    ? Icons.construction_outlined
                    : AppIcons.document,
                size: 18,
                color: AppColors.muted,
              ),
              const SizedBox(width: AppSpace.xs),
              Expanded(
                child: Text(
                  demande.sansPreuve
                      ? 'Sans certificat (secteur informel) : test pratique à faire passer au centre.'
                      : 'Preuve : ${demande.preuveTitre}${demande.preuveDescription == null ? '' : ' — ${demande.preuveDescription}'}',
                  style: text.bodySmall,
                ),
              ),
            ],
          ),
          if (demande.commentaire != null) ...[
            const SizedBox(height: AppSpace.xs),
            Text(
              'Note : ${demande.commentaire}',
              style: text.bodySmall?.copyWith(color: AppColors.muted),
            ),
          ],
          const SizedBox(height: AppSpace.md),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Rejeter',
                  dense: true,
                  variant: AppButtonVariant.secondary,
                  onPressed: () => _decider(context, ref, false),
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: AppButton(
                  label: 'Valider',
                  dense: true,
                  icon: AppIcons.check,
                  onPressed: () => _decider(context, ref, true),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Decision {
  const _Decision({this.commentaire, this.niveau});
  final String? commentaire;
  final Niveau? niveau;
}

/// Décision : pour valider, le niveau reconnu (par défaut le niveau déclaré) ; pour rejeter, un motif.
class _FeuilleDecision extends StatefulWidget {
  const _FeuilleDecision({required this.demande, required this.approuver});
  final DemandeEvaluation demande;
  final bool approuver;
  @override
  State<_FeuilleDecision> createState() => _FeuilleDecisionState();
}

class _FeuilleDecisionState extends State<_FeuilleDecision> {
  final _commentaire = TextEditingController();
  late Niveau? _niveau = widget.demande.niveauDeclare ?? Niveau.intermediaire;
  String? _erreur;

  @override
  void dispose() {
    _commentaire.dispose();
    super.dispose();
  }

  void _confirmer() {
    if (!widget.approuver && _commentaire.text.trim().isEmpty) {
      setState(
        () => _erreur =
            'Indiquez le motif du rejet : le candidat en sera informé.',
      );
      return;
    }
    Navigator.pop(
      context,
      _Decision(
        commentaire: _commentaire.text,
        niveau: widget.approuver ? _niveau : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpace.gutter,
        0,
        AppSpace.gutter,
        MediaQuery.viewInsetsOf(context).bottom + AppSpace.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.approuver ? 'Valider la compétence' : 'Rejeter la demande',
            style: text.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            '${widget.demande.competenceNom} · ${widget.demande.citoyenNom}',
            style: text.bodyMedium?.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: AppSpace.lg),
          if (widget.approuver) ...[
            const FieldLabel('Niveau reconnu'),
            SegmentedButton<Niveau>(
              segments: [
                for (final n in Niveau.values)
                  ButtonSegment(value: n, label: Text(n.label)),
              ],
              selected: {_niveau!},
              onSelectionChanged: (s) => setState(() => _niveau = s.first),
            ),
            const SizedBox(height: AppSpace.md),
          ],
          FieldLabel(
            widget.approuver ? 'Commentaire (facultatif)' : 'Motif du rejet',
          ),
          TextField(
            controller: _commentaire,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: widget.approuver
                  ? 'Ce que vous avez observé'
                  : 'Le candidat lira ce motif',
              errorText: _erreur,
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          AppButton(
            label: widget.approuver ? 'Valider' : 'Rejeter',
            variant: widget.approuver
                ? AppButtonVariant.primary
                : AppButtonVariant.danger,
            onPressed: _confirmer,
          ),
        ],
      ),
    );
  }
}
