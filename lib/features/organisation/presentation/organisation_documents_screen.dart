import 'package:flutter/material.dart';
import 'package:mlc_mobile/core/widgets/choice_sheet_field.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/errors/app_failure.dart';
import 'package:mlc_mobile/core/media/picked_media.dart';
import 'package:mlc_mobile/core/utils/date_format.dart';
import 'package:mlc_mobile/core/utils/snackbars.dart';
import 'package:mlc_mobile/core/widgets/app_banner.dart';
import 'package:mlc_mobile/core/widgets/app_button.dart';
import 'package:mlc_mobile/core/widgets/app_card.dart';
import 'package:mlc_mobile/core/widgets/app_dialogs.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';
import 'package:mlc_mobile/core/widgets/file_picker_field.dart';
import 'package:mlc_mobile/core/widgets/section_header.dart';
import 'package:mlc_mobile/core/widgets/stamp_badge.dart';
import 'package:mlc_mobile/core/widgets/state_views.dart';
import 'package:mlc_mobile/core/widgets/status_badge.dart';
import 'package:mlc_mobile/features/organisation/domain/organisation_models.dart';
import 'package:mlc_mobile/features/organisation/presentation/organisation_providers.dart';

/// Pièces justificatives : celles qu'exige le type d'organisation, celles conseillées, puis les autres.
class OrganisationDocumentsScreen extends ConsumerWidget {
  const OrganisationDocumentsScreen({super.key});

  Future<void> _rafraichir(WidgetRef ref) async {
    ref
      ..invalidate(mesDocumentsProvider)
      ..invalidate(organisationProfilProvider);
    await ref.read(mesDocumentsProvider.future);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profil = ref.watch(organisationProfilProvider);
    final documents = ref.watch(mesDocumentsProvider);
    final libelles = ref.watch(exigencesDocumentsProvider).asData?.value;
    String libelle(String code) => libelles?.libelle(code) ?? code;

    return AppPage(
      title: 'Pièces justificatives',
      subtitle: 'Elles prouvent l’existence légale de votre organisation',
      onRefresh: () => _rafraichir(ref),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _deposer(context, ref, null, libelle),
        icon: const Icon(AppIcons.upload),
        label: const Text('Déposer'),
      ),
      slivers: [
        ...switch ((profil, documents)) {
          (AsyncValue(:final error?), _) || (_, AsyncValue(:final error?)) => [
            SliverFillRemaining(
              hasScrollBody: false,
              child: ErrorView(error: error, onRetry: () => _rafraichir(ref)),
            ),
          ],
          (AsyncData(value: final p), AsyncData(value: final docs)) => _contenu(
            context,
            ref,
            p,
            docs,
            libelle,
          ),
          _ => [
            SliverList.list(
              children: const [
                SkeletonCard(),
                SizedBox(height: AppSpace.sm),
                SkeletonCard(),
                SizedBox(height: AppSpace.sm),
                SkeletonCard(),
              ],
            ),
          ],
        },
      ],
    );
  }

  List<Widget> _contenu(
    BuildContext context,
    WidgetRef ref,
    OrganisationProfil p,
    List<DocumentOrganisation> docs,
    String Function(String) libelle,
  ) {
    final parType = <String, List<DocumentOrganisation>>{};
    for (final d in docs) {
      parType.putIfAbsent(d.type, () => []).add(d);
    }
    final attendus = {...p.documentsObligatoires, ...p.documentsConseilles};
    final autres = docs.where((d) => !attendus.contains(d.type)).toList();

    Widget ligne(String code, {required bool obligatoire}) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.sm),
      child: _Piece(
        libelle: libelle(code),
        obligatoire: obligatoire,
        documents: parType[code] ?? const [],
        onDeposer: () => _deposer(context, ref, code, libelle),
        onSupprimer: (d) => _supprimer(context, ref, d),
      ),
    );

    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(bottom: AppSpace.lg),
          child: p.type == null
              ? const InfoBanner(
                  tone: InfoTone.accent,
                  icon: Icons.info_outline_rounded,
                  message: 'Indiquez le type de votre organisation dans votre profil pour connaître les pièces exigées.',
                )
              : p.dossierComplet
              ? const InfoBanner(
                  tone: InfoTone.success,
                  icon: Icons.task_alt_rounded,
                  message: 'Votre dossier est complet. L’administration vérifie chaque pièce.',
                )
              : InfoBanner(
                  tone: InfoTone.accent,
                  icon: AppIcons.document,
                  message:
                      'Il manque ${p.documentsManquants.length} pièce${p.documentsManquants.length > 1 ? 's' : ''} '
                      'obligatoire${p.documentsManquants.length > 1 ? 's' : ''} à votre dossier.',
                ),
        ),
      ),
      if (p.documentsObligatoires.isNotEmpty) ...[
        const SliverToBoxAdapter(child: SectionHeader(title: 'Obligatoires')),
        SliverList.list(
          children: [
            for (final c in p.documentsObligatoires)
              ligne(c, obligatoire: true),
          ],
        ),
      ],
      if (p.documentsConseilles.isNotEmpty) ...[
        const SliverToBoxAdapter(child: SizedBox(height: AppSpace.md)),
        const SliverToBoxAdapter(child: SectionHeader(title: 'Conseillées')),
        SliverList.list(
          children: [
            for (final c in p.documentsConseilles) ligne(c, obligatoire: false),
          ],
        ),
      ],
      if (autres.isNotEmpty) ...[
        const SliverToBoxAdapter(child: SizedBox(height: AppSpace.md)),
        const SliverToBoxAdapter(child: SectionHeader(title: 'Autres pièces')),
        SliverList.list(
          children: [
            for (final d in autres)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpace.sm),
                child: _Fichier(
                  document: d,
                  onSupprimer: () => _supprimer(context, ref, d),
                ),
              ),
          ],
        ),
      ],
      const SliverToBoxAdapter(child: SizedBox(height: 72)),
    ];
  }

  Future<void> _deposer(
    BuildContext context,
    WidgetRef ref,
    String? type,
    String Function(String) libelle,
  ) async {
    final ok = await showAppBottomSheet<bool>(
      context,
      builder: (_) => _FeuilleDepot(typeInitial: type, libelle: libelle),
    );
    if (ok == true && context.mounted) {
      ref
        ..invalidate(mesDocumentsProvider)
        ..invalidate(organisationProfilProvider);
      showSuccess(
        context,
        'Pièce déposée : elle sera vérifiée par l’administration.',
      );
    }
  }

  Future<void> _supprimer(
    BuildContext context,
    WidgetRef ref,
    DocumentOrganisation d,
  ) async {
    final ok = await confirmDialog(
      context,
      title: 'Retirer cette pièce ?',
      message: d.nomFichier,
      confirmLabel: 'Retirer',
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    try {
      await ref.read(organisationRepositoryProvider).supprimerDocument(d.id);
      ref
        ..invalidate(mesDocumentsProvider)
        ..invalidate(organisationProfilProvider);
      if (context.mounted) showSuccess(context, 'Pièce retirée.');
    } on AppFailure catch (e) {
      if (context.mounted) showError(context, e.message);
    }
  }
}

/// Une pièce attendue : ses fichiers déposés, ou un bouton pour la déposer.
class _Piece extends StatelessWidget {
  const _Piece({
    required this.libelle,
    required this.obligatoire,
    required this.documents,
    required this.onDeposer,
    required this.onSupprimer,
  });
  final String libelle;
  final bool obligatoire;
  final List<DocumentOrganisation> documents;
  final VoidCallback onDeposer;
  final ValueChanged<DocumentOrganisation> onSupprimer;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final depose = documents.isNotEmpty;
    return AppCard(
      accentColor: depose
          ? AppColors.green
          : (obligatoire ? AppColors.gold : null),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(libelle, style: text.titleSmall)),
              const SizedBox(width: AppSpace.xs),
              if (!depose)
                StampBadge(
                  label: obligatoire ? 'À déposer' : 'Facultative',
                  icon: obligatoire
                      ? Icons.priority_high_rounded
                      : AppIcons.document,
                  tone: obligatoire ? BadgeTone.accent : BadgeTone.neutral,
                ),
            ],
          ),
          for (final d in documents) ...[
            const SizedBox(height: AppSpace.xs),
            _Fichier(
              document: d,
              onSupprimer: () => onSupprimer(d),
              compact: true,
            ),
          ],
          if (!depose) ...[
            const SizedBox(height: AppSpace.xs),
            Align(
              alignment: Alignment.centerLeft,
              child: AppButton(
                label: 'Déposer',
                dense: true,
                icon: AppIcons.upload,
                variant: AppButtonVariant.tonal,
                onPressed: onDeposer,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Fichier extends StatelessWidget {
  const _Fichier({
    required this.document,
    required this.onSupprimer,
    this.compact = false,
  });
  final DocumentOrganisation document;
  final VoidCallback onSupprimer;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final d = document;
    final badge = switch (d.statut) {
      StatutDocument.valide => StampBadge(
        label: d.statut.label,
        icon: Icons.verified_rounded,
        tone: BadgeTone.success,
      ),
      StatutDocument.rejete => StampBadge(
        label: d.statut.label,
        icon: AppIcons.error,
        tone: BadgeTone.error,
      ),
      StatutDocument.enAttente => StampBadge(
        label: d.statut.label,
        icon: Icons.hourglass_top_rounded,
        tone: BadgeTone.accent,
      ),
    };
    final contenu = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!compact) Text(d.typeLibelle, style: text.titleSmall),
        Row(
          children: [
            const Icon(AppIcons.document, size: 18, color: AppColors.muted),
            const SizedBox(width: AppSpace.xxs),
            Expanded(
              child: Text(
                d.nomFichier,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodyMedium,
              ),
            ),
            if (d.statut != StatutDocument.valide)
              IconButton(
                tooltip: 'Retirer ${d.nomFichier}',
                icon: const Icon(AppIcons.delete, color: AppColors.muted),
                onPressed: onSupprimer,
              ),
          ],
        ),
        Wrap(
          spacing: AppSpace.xs,
          runSpacing: AppSpace.xxs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            badge,
            if (d.dateDepot != null)
              Text(
                'Déposé le ${formatDateFr(d.dateDepot!)}',
                style: text.labelSmall?.copyWith(color: AppColors.muted),
              ),
          ],
        ),
        if (d.statut == StatutDocument.rejete && d.commentaire != null) ...[
          const SizedBox(height: AppSpace.xxs),
          Text(
            'Motif : ${d.commentaire}',
            style: text.bodySmall?.copyWith(color: AppColors.error),
          ),
        ],
      ],
    );
    return compact ? contenu : AppCard(child: contenu);
  }
}

/// Dépôt d'une pièce : type (prérempli depuis la ligne choisie) et fichier.
class _FeuilleDepot extends ConsumerStatefulWidget {
  const _FeuilleDepot({required this.typeInitial, required this.libelle});
  final String? typeInitial;
  final String Function(String) libelle;
  @override
  ConsumerState<_FeuilleDepot> createState() => _FeuilleDepotState();
}

class _FeuilleDepotState extends ConsumerState<_FeuilleDepot> {
  late String? _type = widget.typeInitial;
  PickedMedia? _fichier;
  double? _progression;
  Object? _erreur;
  bool _essai = false;

  Future<void> _envoyer() async {
    setState(() => _essai = true);
    if (_type == null || _fichier == null) return;
    setState(() {
      _progression = 0;
      _erreur = null;
    });
    try {
      await ref
          .read(organisationRepositoryProvider)
          .deposerDocument(
            _type!,
            _fichier!,
            onProgress: (p) {
              if (mounted) setState(() => _progression = p);
            },
          );
      if (mounted) Navigator.pop(context, true);
    } on AppFailure catch (e) {
      if (mounted) {
        setState(() {
          _erreur = e;
          _progression = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final libelles =
        ref.watch(exigencesDocumentsProvider).asData?.value.libelles ??
        const {};
    final codes = {...libelles.keys, 'AUTRE', ?_type}.toList();
    final envoi = _progression != null;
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
          Text('Déposer une pièce', style: text.titleLarge),
          const SizedBox(height: AppSpace.md),
          ChoiceSheetField<String>(
            label: 'Type de pièce',
            options: codes,
            labelOf: (c) => c == 'AUTRE' ? 'Autre document' : widget.libelle(c),
            selected: _type,
            enabled: !envoi,
            errorText: _essai && _type == null
                ? 'Choisissez le type de pièce.'
                : null,
            onChanged: (v) => setState(() => _type = v),
          ),
          const SizedBox(height: AppSpace.md),
          FilePickerField(
            label: 'Choisir le fichier (PDF ou photo)',
            allowed: const {MediaKind.image, MediaKind.document},
            value: _fichier,
            enabled: !envoi,
            uploadProgress: _progression,
            errorText: _essai && _fichier == null
                ? 'Ajoutez le fichier de la pièce.'
                : null,
            onChanged: (m) => setState(() => _fichier = m),
          ),
          if (_erreur != null) ...[
            const SizedBox(height: AppSpace.sm),
            FormErrorBanner(error: _erreur!),
          ],
          const SizedBox(height: AppSpace.lg),
          AppButton(
            label: 'Déposer la pièce',
            icon: AppIcons.upload,
            isLoading: envoi,
            onPressed: _envoyer,
          ),
        ],
      ),
    );
  }
}
