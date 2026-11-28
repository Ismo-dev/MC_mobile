import 'package:flutter/material.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';
import 'package:mlc_mobile/core/widgets/status_badge.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/core/widgets/app_card.dart';
import 'package:mlc_mobile/core/widgets/state_views.dart';
import 'package:mlc_mobile/features/admin/domain/admin_models.dart';
import 'package:mlc_mobile/features/admin/presentation/admin_providers.dart';
import 'package:mlc_mobile/features/validations/domain/validation_models.dart';

class AdminValidationsScreen extends ConsumerStatefulWidget {
  const AdminValidationsScreen({super.key});

  @override
  ConsumerState<AdminValidationsScreen> createState() =>
      _AdminValidationsScreenState();
}

class _AdminValidationsScreenState
    extends ConsumerState<AdminValidationsScreen> {
  String? _status;
  ValidationType? _type;

  static const _statuses = <String, String>{
    'EN_ATTENTE': 'En attente',
    'APPROUVEE': 'Approuvées',
    'REJETEE': 'Rejetées',
  };
  static const _types = <ValidationType>[
    ValidationType.diplomeVerifie,
    ValidationType.partenaireAtteste,
    ValidationType.validationPratique,
    ValidationType.testNumerique,
    ValidationType.vae,
  ];

  @override
  Widget build(BuildContext context) {
    final validations = ref.watch(adminValidationsProvider);
    return AppPage(
      eyebrow: 'Administration',
      title: 'Validations',
      subtitle: 'Demandes de validation des compétences',
      onRefresh: () => ref.refresh(adminValidationsProvider.future),
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _filterRow(
                chips: [
                  _statusChip(null, 'Tous les statuts'),
                  for (final entry in _statuses.entries)
                    _statusChip(entry.key, entry.value),
                ],
              ),
              const SizedBox(height: AppSpace.xs),
              _filterRow(
                chips: [
                  _typeChip(null, 'Tous les types'),
                  for (final type in _types) _typeChip(type, type.label),
                ],
              ),
              const SizedBox(height: AppSpace.md),
            ],
          ),
        ),
        ...validations.when(
          loading: () => [const SliverToBoxAdapter(child: SkeletonCard())],
          error: (error, _) => [
            SliverToBoxAdapter(
              child: ErrorView(
                error: error,
                onRetry: () => ref.invalidate(adminValidationsProvider),
              ),
            ),
          ],
          data: (items) {
            final filtered = items
                .where(
                  (item) =>
                      (_status == null || item.status == _status) &&
                      (_type == null || item.type == _type!.apiCode),
                )
                .toList();
            if (filtered.isEmpty) {
              return [
                const SliverToBoxAdapter(
                  child: EmptyView(
                    icon: AppIcons.validations,
                    message: 'Aucune demande pour ces filtres.',
                  ),
                ),
              ];
            }
            return [
              SliverList.separated(
                itemCount: filtered.length,
                separatorBuilder: (_, _) => const SizedBox(height: AppSpace.sm),
                itemBuilder: (context, index) =>
                    _validationCard(context, filtered[index]),
              ),
            ];
          },
        ),
      ],
    );
  }

  // Les puces débordent volontairement dans la marge : on voit qu'on peut faire défiler.
  Widget _filterRow({required List<Widget> chips}) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    clipBehavior: Clip.none,
    child: Row(children: chips),
  );

  Widget _statusChip(String? value, String label) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: ChoiceChip(
      label: Text(label),
      selected: _status == value,
      onSelected: (_) => setState(() => _status = value),
    ),
  );

  Widget _typeChip(ValidationType? value, String label) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: ChoiceChip(
      label: Text(label),
      selected: _type == value,
      onSelected: (_) => setState(() => _type = value),
    ),
  );

  Widget _validationCard(BuildContext context, AdminValidation item) {
    final text = Theme.of(context).textTheme;
    final (label, tone) = switch (item.status) {
      'APPROUVEE' => ('Approuvée', BadgeTone.success),
      'REJETEE' => ('Rejetée', BadgeTone.error),
      'EN_ATTENTE' => ('En attente', BadgeTone.accent),
      _ => (item.status, BadgeTone.neutral),
    };
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.mist,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              AppIcons.validations,
              color: AppColors.green,
              size: 22,
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.label.isEmpty ? 'Validation ${item.id}' : item.label,
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  _typeLabel(item.type),
                  style: text.bodySmall?.copyWith(color: AppColors.muted),
                ),
                const SizedBox(height: AppSpace.xs),
                StatusBadge(label: label, tone: tone),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _typeLabel(String type) => switch (type) {
    'DIPLOME_VERIFIE' => 'Diplôme vérifié',
    'PARTENAIRE_ATTESTE' => 'Attestation de partenaire',
    'VALIDATION_PRATIQUE' => 'Évaluation pratique',
    'PORTFOLIO_MEDIA' => 'Évaluation sur portfolio',
    'MAITRE_ARTISAN' => 'Évaluation par un maître artisan',
    'TEST_NUMERIQUE' => 'Test numérique',
    'VAE' => 'Validation des acquis',
    _ => type,
  };
}
