import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/errors/app_failure.dart';
import 'package:mlc_mobile/features/centre_admin/presentation/centre_admin_providers.dart';
import 'package:mlc_mobile/core/utils/snackbars.dart';
import 'package:mlc_mobile/core/widgets/app_avatar.dart';
import 'package:mlc_mobile/core/widgets/app_button.dart';
import 'package:mlc_mobile/core/widgets/app_card.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';
import 'package:mlc_mobile/core/widgets/app_text_field.dart';
import 'package:mlc_mobile/core/widgets/choice_sheet_field.dart';
import 'package:mlc_mobile/core/widgets/section_header.dart';
import 'package:mlc_mobile/core/widgets/state_views.dart';
import 'package:mlc_mobile/features/centre_admin/data/centre_admin_repository.dart';

/// Administration du centre : désigner des évaluateurs et suspendre ou rétablir leur agrément.
class CentreAdminEvaluateursScreen extends ConsumerStatefulWidget {
  const CentreAdminEvaluateursScreen({super.key});
  @override
  ConsumerState<CentreAdminEvaluateursScreen> createState() => _State();
}

class _State extends ConsumerState<CentreAdminEvaluateursScreen> {
  CandidatEvaluateur? _choisi;
  final _specialite = TextEditingController();
  bool _envoi = false;

  @override
  void dispose() {
    _specialite.dispose();
    super.dispose();
  }

  Future<void> _designer() async {
    final c = _choisi;
    if (c == null) return;
    setState(() => _envoi = true);
    try {
      await ref
          .read(centreAdminRepositoryProvider)
          .designer(c.id, specialite: _specialite.text);
      _specialite.clear();
      setState(() => _choisi = null);
      ref.invalidate(espaceCentreProvider);
      if (mounted) {
        showSuccess(context, '${c.nomComplet} est désigné évaluateur.');
      }
    } on AppFailure catch (e) {
      if (mounted) showError(context, e.message);
    } finally {
      if (mounted) setState(() => _envoi = false);
    }
  }

  Future<void> _activer(EvaluateurDuCentre e, bool actif) async {
    try {
      await ref.read(centreAdminRepositoryProvider).activer(e.citoyenId, actif);
      ref.invalidate(espaceCentreProvider);
    } on AppFailure catch (err) {
      if (mounted) showError(context, err.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final espace = ref.watch(espaceCentreProvider);
    final text = Theme.of(context).textTheme;
    return espace.when(
      loading: () =>
          Scaffold(appBar: AppBar(), body: const LoadingView(lines: 3)),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorView(
          error: e,
          onRetry: () => ref.invalidate(espaceCentreProvider),
        ),
      ),
      data: (centre) => AppPage(
        title: centre.nom,
        subtitle: 'Évaluateurs du centre',
        onRefresh: () async => ref.refresh(espaceCentreProvider.future),
        slivers: [
          SliverBody(
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Désigner un évaluateur', style: text.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      'Il garde son compte citoyen et pourra évaluer les demandes adressées au centre.',
                      style: text.bodySmall?.copyWith(color: AppColors.muted),
                    ),
                    const SizedBox(height: AppSpace.md),
                    if (centre.candidats.isEmpty)
                      Text(
                        'Aucun autre citoyen disponible pour une désignation.',
                        style: text.bodyMedium,
                      )
                    else ...[
                      ChoiceSheetField<CandidatEvaluateur>(
                        label: 'Citoyen',
                        options: centre.candidats,
                        labelOf: (c) => c.nomComplet,
                        selected: _choisi,
                        onChanged: (c) => setState(() => _choisi = c),
                      ),
                      const SizedBox(height: AppSpace.sm),
                      AppTextField(
                        label: 'Spécialité (facultatif)',
                        hint: 'ex. mécanique, électricité',
                        controller: _specialite,
                        maxLength: 200,
                      ),
                      AppButton(
                        label: 'Désigner',
                        icon: Icons.person_add_alt_1_outlined,
                        isLoading: _envoi,
                        onPressed: _choisi == null ? null : _designer,
                      ),
                    ],
                  ],
                ),
              ),
              SectionHeader(
                title: 'Évaluateurs (${centre.evaluateurs.length})',
              ),
              if (centre.evaluateurs.isEmpty)
                const EmptyView(
                  icon: AppIcons.validations,
                  message: 'Aucun évaluateur n’a encore été désigné.',
                )
              else
                for (final e in centre.evaluateurs)
                  AppCard(
                    child: Row(
                      children: [
                        AppAvatar(name: e.nomComplet, size: 44),
                        const SizedBox(width: AppSpace.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(e.nomComplet, style: text.titleSmall),
                              Text(
                                '${e.specialite ?? 'Spécialité non précisée'} · ${e.actif ? 'Agrément actif' : 'Agrément suspendu'}',
                                style: text.bodySmall?.copyWith(
                                  color: e.actif
                                      ? AppColors.muted
                                      : AppColors.error,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: e.actif,
                          onChanged: (v) => _activer(e, v),
                        ),
                      ],
                    ),
                  ),
            ],
          ),
        ],
      ),
    );
  }
}
