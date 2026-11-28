import 'package:flutter/material.dart';
import 'package:mlc_mobile/core/widgets/app_button.dart';
import 'package:mlc_mobile/core/widgets/app_text_field.dart';
import 'package:mlc_mobile/core/widgets/choice_sheet_field.dart';
import 'package:mlc_mobile/core/widgets/date_field.dart';
import 'package:mlc_mobile/core/widgets/field_label.dart';
import 'package:mlc_mobile/core/widgets/form_scaffold.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';
import 'package:mlc_mobile/core/widgets/reveal.dart';
import 'package:mlc_mobile/core/widgets/status_badge.dart';
import 'package:mlc_mobile/features/opportunites/presentation/opportunite_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/core/errors/app_failure.dart';
import 'package:mlc_mobile/core/utils/snackbars.dart';
import 'package:mlc_mobile/core/widgets/app_card.dart';
import 'package:mlc_mobile/core/widgets/state_views.dart';
import 'package:mlc_mobile/features/admin/domain/admin_models.dart';
import 'package:mlc_mobile/features/admin/presentation/admin_providers.dart';
import 'package:mlc_mobile/features/opportunites/domain/opportunite_models.dart';

class AdminOpportunitiesScreen extends ConsumerWidget {
  const AdminOpportunitiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(adminOpportunitiesProvider);
    final text = Theme.of(context).textTheme;
    return AppPage(
      eyebrow: 'Administration',
      title: 'Offres',
      subtitle: 'Formations, bourses et programmes publiés',
      onRefresh: () => ref.refresh(adminOpportunitiesProvider.future),
      slivers: [
        ...items.when(
          loading: () => [const SliverToBoxAdapter(child: SkeletonCard())],
          error: (error, _) => [
            SliverToBoxAdapter(
              child: ErrorView(
                error: error,
                onRetry: () => ref.invalidate(adminOpportunitiesProvider),
              ),
            ),
          ],
          data: (list) => list.isEmpty
              ? [
                  const SliverToBoxAdapter(
                    child: EmptyView(
                      message: 'Aucune opportunité enregistrée.',
                    ),
                  ),
                ]
              : [
                  SliverList.separated(
                    itemCount: list.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpace.sm),
                    itemBuilder: (context, index) {
                      final opportunity = list[index];
                      return Reveal(
                        index: index,
                        child: AppCard(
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
                                child: Icon(
                                  opportuniteIcon(opportunity.type),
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
                                      opportunity.title,
                                      style: text.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      opportunity.type.label,
                                      style: text.bodySmall?.copyWith(
                                        color: AppColors.muted,
                                      ),
                                    ),
                                    if (opportunity.description.isNotEmpty) ...[
                                      const SizedBox(height: AppSpace.xxs),
                                      Text(
                                        opportunity.description,
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                        style: text.bodyMedium,
                                      ),
                                    ],
                                    const SizedBox(height: AppSpace.xs),
                                    StatusBadge(
                                      label: _statusLabel(opportunity.status),
                                      tone:
                                          opportunity.status ==
                                              OpportuniteStatus.publiee
                                          ? BadgeTone.success
                                          : BadgeTone.neutral,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
        ),
      ],
    );
  }

  static String _statusLabel(OpportuniteStatus status) => switch (status) {
    OpportuniteStatus.brouillon => 'Brouillon',
    OpportuniteStatus.publiee => 'Publiée',
    OpportuniteStatus.expiree => 'Expirée',
    OpportuniteStatus.archivee => 'Archivée',
    OpportuniteStatus.annulee => 'Archivée',
  };
}

class AdminOpportunityEditorScreen extends ConsumerStatefulWidget {
  const AdminOpportunityEditorScreen({super.key, this.opportunity});

  final AdminOpportunityDraft? opportunity;

  @override
  ConsumerState<AdminOpportunityEditorScreen> createState() =>
      _AdminOpportunityEditorScreenState();
}

class _AdminOpportunityEditorScreenState
    extends ConsumerState<AdminOpportunityEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(
    text: widget.opportunity?.title ?? '',
  );
  late final _description = TextEditingController(
    text: widget.opportunity?.description ?? '',
  );
  String? _categoryId;
  OpportuniteType _type = OpportuniteType.formationGratuite;
  OpportuniteStatus _status = OpportuniteStatus.brouillon;
  DateTime? _expirationDate;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _categoryId = widget.opportunity?.categoryId;
    _type = widget.opportunity?.type ?? OpportuniteType.formationGratuite;
    _status = widget.opportunity?.status ?? OpportuniteStatus.brouillon;
    _expirationDate = widget.opportunity?.expirationDate;
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_categoryId == null || _categoryId!.isEmpty) {
      showError(context, 'Choisissez une catégorie.');
      return;
    }
    setState(() => _saving = true);
    try {
      await ref
          .read(apiAdminRepositoryProvider)
          .saveOpportunity(
            AdminOpportunityDraft(
              id: widget.opportunity?.id,
              categoryId: _categoryId!,
              title: _title.text,
              description: _description.text,
              type: _type,
              status: _status,
              expirationDate: _expirationDate,
            ),
          );
      ref.invalidate(adminOpportunitiesProvider);
      ref.invalidate(adminDashboardProvider);
      if (mounted) {
        showSuccess(context, 'Opportunité enregistrée');
        context.pop();
      }
    } catch (error) {
      if (mounted) showError(context, failureMessage(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(adminOpportunityCategoriesProvider);
    final options = categories.value ?? const <AdminOpportunityCategory>[];
    final choisie = options.where((c) => c.id == _categoryId).firstOrNull;
    return FormScaffold(
      title: widget.opportunity == null
          ? 'Nouvelle opportunité'
          : 'Modifier l’opportunité',
      subtitle: 'Formation, bourse ou programme proposé aux citoyens',
      formKey: _formKey,
      submitLabel: 'Enregistrer',
      isLoading: _saving,
      onSubmit: _save,
      children: [
        ChoiceSheetField<AdminOpportunityCategory>(
          label: 'Catégorie',
          options: options,
          labelOf: (c) => c.name,
          selected: choisie,
          isLoading: categories.isLoading,
          enabled: !_saving,
          errorText: categories.hasError
              ? 'Liste indisponible. Réessayez plus tard.'
              : null,
          onChanged: (c) => setState(() => _categoryId = c.id),
        ),
        AppTextField(
          label: 'Titre',
          controller: _title,
          enabled: !_saving,
          textCapitalization: TextCapitalization.sentences,
          validator: (value) => value == null || value.trim().isEmpty
              ? 'Le titre est obligatoire.'
              : null,
        ),
        AppTextField(
          label: 'Description',
          controller: _description,
          enabled: !_saving,
          maxLines: 6,
          textCapitalization: TextCapitalization.sentences,
          validator: (value) => value == null || value.trim().isEmpty
              ? 'La description est obligatoire.'
              : null,
        ),
        ChoiceSheetField<OpportuniteType>(
          label: 'Type',
          options: OpportuniteType.values,
          labelOf: (t) => t.label,
          selected: _type,
          enabled: !_saving,
          onChanged: (t) => setState(() => _type = t),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const FieldLabel('Statut'),
            Wrap(
              spacing: AppSpace.xs,
              runSpacing: AppSpace.xs,
              children: [
                for (final statut in const [
                  OpportuniteStatus.brouillon,
                  OpportuniteStatus.publiee,
                  OpportuniteStatus.expiree,
                  OpportuniteStatus.archivee,
                ])
                  ChoiceChip(
                    label: Text(AdminOpportunitiesScreen._statusLabel(statut)),
                    selected: _status == statut,
                    onSelected: _saving
                        ? null
                        : (_) => setState(() => _status = statut),
                  ),
              ],
            ),
          ],
        ),
        DateField(
          label: 'Date d’expiration (facultatif)',
          value: _expirationDate,
          enabled: !_saving,
          firstDate: DateTime(DateTime.now().year - 1),
          lastDate: DateTime(DateTime.now().year + 10),
          placeholder: 'Aucune date',
          onChanged: (d) => setState(() => _expirationDate = d),
        ),
        if (_expirationDate != null)
          Align(
            alignment: Alignment.centerLeft,
            child: AppButton(
              label: 'Retirer la date',
              icon: Icons.close_rounded,
              variant: AppButtonVariant.ghost,
              dense: true,
              expand: false,
              onPressed: _saving
                  ? null
                  : () => setState(() => _expirationDate = null),
            ),
          ),
      ],
    );
  }
}
