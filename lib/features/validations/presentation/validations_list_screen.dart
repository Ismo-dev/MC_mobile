import 'package:flutter/material.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/paginated_list_view.dart';
import 'package:mlc_mobile/features/validations/domain/validation_models.dart';
import 'package:mlc_mobile/features/validations/domain/validation_statut.dart';
import 'package:mlc_mobile/features/validations/presentation/validation_labels.dart';
import 'package:mlc_mobile/features/validations/presentation/validation_providers.dart';
import 'package:mlc_mobile/shared/widgets/validation_status_badge.dart';
import 'package:mlc_mobile/shared/widgets/validation_tile.dart';

/// Demandes de validation du citoyen, filtrées par statut d'un seul geste.
class ValidationsListScreen extends ConsumerStatefulWidget {
  const ValidationsListScreen({super.key});

  @override
  ConsumerState<ValidationsListScreen> createState() =>
      _ValidationsListScreenState();
}

class _ValidationsListScreenState extends ConsumerState<ValidationsListScreen> {
  ValidationStatut? _statut;

  @override
  Widget build(BuildContext context) {
    final revision = ref.watch(validationsRevisionProvider);
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Historique',
            icon: const Icon(AppIcons.history),
            onPressed: () => context.push('/validations/historique'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/validations/demander'),
        icon: const Icon(AppIcons.add),
        label: const Text('Demander'),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(
                horizontal: AppSpace.inset(context),
                vertical: AppSpace.xs,
              ),
              children: [
                for (final s in <ValidationStatut?>[
                  null,
                  ...ValidationStatut.values,
                ]) ...[
                  ChoiceChip(
                    avatar: s == null
                        ? null
                        : Icon(
                            validationIcon(s),
                            size: 16,
                            color: _statut == s
                                ? AppColors.green
                                : AppColors.muted,
                          ),
                    label: Text(s == null ? 'Toutes' : s.label),
                    selected: _statut == s,
                    onSelected: (_) => setState(() => _statut = s),
                  ),
                  const SizedBox(width: AppSpace.xs),
                ],
              ],
            ),
          ),
          Expanded(
            child: PaginatedListView<Validation>(
              header: const PageHeading(title: 'Mes validations'),
              key: ValueKey('$revision-${_statut?.apiCode}'),
              emptyTitle: _statut == null
                  ? 'Aucune demande de validation'
                  : null,
              emptyMessage: _statut == null
                  ? 'Ajoutez une preuve à une compétence, puis demandez sa validation par un centre agréé.'
                  : 'Aucune validation « ${_statut!.label.toLowerCase()} ».',
              emptyIcon: AppIcons.validations,
              emptyActionLabel: _statut == null
                  ? 'Demander une validation'
                  : null,
              onEmptyAction: _statut == null
                  ? () => context.push('/validations/demander')
                  : null,
              fetchPage: (page, size) => ref
                  .read(validationRepositoryProvider)
                  .listMine(statut: _statut, page: page, size: size),
              itemBuilder: (_, v) => ValidationTile(
                competenceNom: v.competenceNom,
                typeLabel: v.type.label,
                statut: v.statut,
                dateLabel: validationDateLabel(v),
                validateurLabel: v.validateurLabel,
                onTap: () => context.push('/validations/${v.id}'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
