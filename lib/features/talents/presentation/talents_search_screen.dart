import 'package:flutter/material.dart';
import 'package:mlc_mobile/core/widgets/app_button.dart';
import 'package:mlc_mobile/core/widgets/field_label.dart';
import 'package:mlc_mobile/core/widgets/choice_sheet_field.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';
import 'package:mlc_mobile/core/widgets/pill_tab_bar.dart';
import 'package:mlc_mobile/core/widgets/state_views.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/core/errors/app_failure.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/core/widgets/app_card.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/filter_chips.dart';
import 'package:mlc_mobile/core/widgets/paginated_list_view.dart';
import 'package:mlc_mobile/core/widgets/status_badge.dart';
import 'package:mlc_mobile/features/competences/domain/citoyen_competence.dart';
import 'package:mlc_mobile/features/talents/domain/talent_models.dart';
import 'package:mlc_mobile/features/talents/presentation/talent_providers.dart';

class TalentsSearchScreen extends ConsumerStatefulWidget {
  const TalentsSearchScreen({super.key});
  @override
  ConsumerState<TalentsSearchScreen> createState() =>
      _TalentsSearchScreenState();
}

class _TalentsSearchScreenState extends ConsumerState<TalentsSearchScreen> {
  late final TextEditingController _query;
  @override
  void initState() {
    super.initState();
    _query = TextEditingController();
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _filters() async {
    final current = ref.read(talentFiltersProvider);
    final result = await showModalBottomSheet<TalentFilters>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => _TalentFilterSheet(initial: current),
    );
    if (result == null || !mounted) return;
    ref.read(talentFiltersProvider.notifier).state = result;
    ref.read(talentSearchRequestedProvider.notifier).state = true;
  }

  @override
  Widget build(BuildContext context) {
    final filters = ref.watch(talentFiltersProvider);
    final requested = ref.watch(talentSearchRequestedProvider);
    return Scaffold(
      appBar: TitreBarre(
        title: 'Talents',
        actions: [
          RoundIconButton(
            tooltip: 'Filtres',
            icon: AppIcons.filter,
            onPressed: _filters,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.gutter,
              4,
              AppSpace.gutter,
              8,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _query,
                    textInputAction: TextInputAction.search,
                    onSubmitted: _runSearch,
                    decoration: const InputDecoration(
                      hintText: 'Compétence ou métier : soudure, couture…',
                      prefixIcon: Icon(AppIcons.search),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  tooltip: 'Rechercher',
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.green,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(56, 56),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () => _runSearch(_query.text),
                  icon: const Icon(AppIcons.search),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.gutter,
              vertical: 4,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    filters.regionId == null
                        ? 'Résultats anonymisés'
                        : 'Région : ${filters.regionId!}',
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                    ),
                  ),
                ),
                if (filters.availability != null)
                  StatusBadge(
                    label: filters.availability!.label,
                    tone: BadgeTone.success,
                  ),
              ],
            ),
          ),
          Expanded(
            child: !requested
                ? const EmptyView(
                    icon: AppIcons.talents,
                    title: 'Trouvez vos talents',
                    message:
                        'Cherchez un métier ou une compétence. Les profils restent anonymes '
                        'jusqu’à ce que la personne accepte votre demande de mise en relation.',
                  )
                : PaginatedListView<TalentSummary>(
                    key: ValueKey(filters),
                    pageSize: 20,
                    emptyTitle: 'Aucun profil trouvé',
                    emptyMessage:
                        'Élargissez la région ou essayez un métier voisin.',
                    emptyIcon: AppIcons.notFound,
                    fetchPage: (page, size) async {
                      await Future<void>.delayed(
                        const Duration(milliseconds: 400),
                      );
                      return ref
                          .read(talentRepositoryProvider)
                          .search(filters, page: page, size: size);
                    },
                    itemBuilder: (context, talent) => AppCard(
                      onTap: () => context.push('/talents/${talent.id}'),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const CircleAvatar(
                                radius: 21,
                                backgroundColor: AppColors.greenSoft,
                                child: Icon(
                                  AppIcons.person,
                                  color: AppColors.green,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Profil anonymisé',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      '${talent.communeName}, ${talent.regionName}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                AppIcons.chevron,
                                color: AppColors.muted,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final skill in talent.skills.take(3))
                                Chip(
                                  label: Text(
                                    '${skill.name} · ${skill.level.label}',
                                  ),
                                  visualDensity: VisualDensity.compact,
                                ),
                            ],
                          ),
                          Text(
                            talent.availability.label,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.green,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  void _runSearch(String value) {
    final filters = ref.read(talentFiltersProvider);
    ref.read(talentFiltersProvider.notifier).state = filters.copyWith(
      query: value.trim(),
    );
    ref.read(talentSearchRequestedProvider.notifier).state = true;
  }
}

class _TalentFilterSheet extends ConsumerStatefulWidget {
  const _TalentFilterSheet({required this.initial});
  final TalentFilters initial;
  @override
  ConsumerState<_TalentFilterSheet> createState() => _TalentFilterSheetState();
}

class _TalentFilterSheetState extends ConsumerState<_TalentFilterSheet> {
  String? _regionId;
  TalentAvailability? _availability;
  Niveau? _level;
  @override
  void initState() {
    super.initState();
    _regionId = widget.initial.regionId;
    _availability = widget.initial.availability;
    _level = widget.initial.minimumLevel;
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
    child: ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Filtres de recherche',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        ref
            .watch(talentRegionsProvider)
            .when(
              loading: () => const LinearProgressIndicator(),
              error: (e, _) => Row(
                children: [
                  Expanded(child: Text(failureMessage(e))),
                  TextButton(
                    onPressed: () => ref.invalidate(talentRegionsProvider),
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
              data: (regions) => ChoiceSheetField<String>(
                label: 'Région',
                options: ['', for (final r in regions) r.id],
                labelOf: (id) => id.isEmpty
                    ? 'Toutes les régions'
                    : regions.firstWhere((r) => r.id == id).label,
                selected: _regionId ?? '',
                onChanged: (id) =>
                    setState(() => _regionId = id.isEmpty ? null : id),
              ),
            ),
        const SizedBox(height: 16),
        const FieldLabel('Disponibilité'),
        FilterChips<TalentAvailability>(
          options: TalentAvailability.values,
          labelOf: (v) => v.label,
          selected: _availability,
          allLabel: 'Toutes',
          onChanged: (v) => setState(() => _availability = v),
        ),
        const SizedBox(height: 16),
        const FieldLabel('Niveau minimum'),
        FilterChips<Niveau>(
          options: Niveau.values,
          labelOf: (v) => v.label,
          selected: _level,
          allLabel: 'Tous',
          onChanged: (v) => setState(() => _level = v),
        ),
        const SizedBox(height: 20),
        AppButton(
          label: 'Appliquer',
          onPressed: () {
            final old = widget.initial;
            Navigator.pop(
              context,
              old.copyWith(
                regionId: _regionId,
                clearRegion: _regionId == null,
                availability: _availability,
                clearAvailability: _availability == null,
                minimumLevel: _level,
                clearMinimumLevel: _level == null,
              ),
            );
          },
        ),
      ],
    ),
  );
}
