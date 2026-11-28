import 'package:flutter/material.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';
import 'package:mlc_mobile/core/widgets/reveal.dart';
import 'package:mlc_mobile/core/widgets/state_views.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/features/competences/domain/citoyen_competence.dart';
import 'package:mlc_mobile/features/competences/presentation/competences_providers.dart';
import 'package:mlc_mobile/shared/widgets/competence_card.dart';

class CompetencesListScreen extends ConsumerStatefulWidget {
  const CompetencesListScreen({super.key});

  @override
  ConsumerState<CompetencesListScreen> createState() =>
      _CompetencesListScreenState();
}

class _CompetencesListScreenState extends ConsumerState<CompetencesListScreen> {
  final _recherche = TextEditingController();
  String _filtre = '';

  @override
  void dispose() {
    _recherche.dispose();
    super.dispose();
  }

  /// Compare sans tenir compte des majuscules ni des accents (« electricite » trouve « Électricité »).
  static String _simple(String s) {
    const de = 'àâäáãçéèêëíìîïñóòôöõúùûüýÿœ';
    const vers = 'aaaaaceeeeiiiinooooouuuuyyo';
    final b = StringBuffer();
    for (final c in s.toLowerCase().split('')) {
      final i = de.indexOf(c);
      b.write(i >= 0 ? vers[i] : c);
    }
    return b.toString().trim();
  }

  List<CitoyenCompetence> _filtrer(List<CitoyenCompetence> items) {
    final q = _simple(_filtre);
    if (q.isEmpty) return items;
    return items
        .where(
          (c) =>
              _simple('${c.competenceNom} ${c.secteurNom ?? ''}').contains(q),
        )
        .toList();
  }

  _Filtre _etat = _Filtre.toutes;

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(competencesProvider);
    final text = Theme.of(context).textTheme;
    return AppPage(
      title: 'Mes compétences',
      onRefresh: () async => ref.refresh(competencesProvider.future),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/competences/ajouter'),
        icon: const Icon(AppIcons.add),
        label: const Text('Déclarer'),
      ),
      slivers: [
        ...value.when(
          loading: () => [const SliverToBoxAdapter(child: SkeletonCard())],
          error: (e, _) => [
            SliverFillRemaining(
              hasScrollBody: false,
              child: ErrorView(
                error: e,
                onRetry: () => ref.invalidate(competencesProvider),
              ),
            ),
          ],
          data: (items) {
            if (items.isEmpty) {
              return [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyView(
                    icon: AppIcons.competences,
                    title: 'Votre passeport est vide',
                    message: 'Déclarez ce que vous savez faire : appris à l’école, en formation ou sur le terrain.',
                    actionLabel: 'Déclarer une compétence',
                    onAction: () => context.push('/competences/ajouter'),
                  ),
                ),
              ];
            }
            final visibles = _filtrer(items).where(_etat.garde).toList();
            return [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _recherche,
                      textInputAction: TextInputAction.search,
                      onChanged: (v) => setState(() => _filtre = v),
                      decoration: InputDecoration(
                        hintText: 'Rechercher une compétence',
                        prefixIcon: const Icon(AppIcons.search),
                        suffixIcon: _filtre.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Effacer la recherche',
                                icon: const Icon(AppIcons.close),
                                onPressed: () {
                                  _recherche.clear();
                                  setState(() => _filtre = '');
                                },
                              ),
                      ),
                    ),
                    const SizedBox(height: AppSpace.sm),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final f in _Filtre.values) ...[
                            ChoiceChip(
                              label: Text(
                                '${f.label} (${items.where(f.garde).length})',
                              ),
                              selected: _etat == f,
                              onSelected: (_) => setState(() => _etat = f),
                            ),
                            const SizedBox(width: AppSpace.xs),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpace.md),
                  ],
                ),
              ),
              if (visibles.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(top: AppSpace.xl),
                    child: Text(
                      _filtre.trim().isEmpty
                          ? 'Aucune compétence dans cette catégorie.'
                          : 'Aucune compétence ne correspond à « ${_filtre.trim()} ».',
                      textAlign: TextAlign.center,
                      style: text.bodyMedium?.copyWith(color: AppColors.muted),
                    ),
                  ),
                )
              else
                SliverList.separated(
                  itemCount: visibles.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpace.sm),
                  itemBuilder: (_, i) => Reveal(
                    index: i,
                    child: CompetenceCard(
                      item: visibles[i],
                      onTap: () =>
                          context.push('/competences/${visibles[i].id}'),
                    ),
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 72)),
            ];
          },
        ),
      ],
    );
  }
}

/// Filtres de la liste, par avancement de la vérification.
enum _Filtre {
  toutes('Toutes'),
  verifiees('Vérifiées'),
  enCours('En cours'),
  aFaire('À vérifier'),
  aRevoir('À revoir');

  const _Filtre(this.label);
  final String label;

  bool garde(CitoyenCompetence c) => switch (this) {
    toutes => true,
    verifiees => c.etat.estVerifiee,
    enCours => c.etat == EtatCompetence.enCours,
    aFaire => c.etat == EtatCompetence.nonVerifiee,
    aRevoir =>
      c.etat == EtatCompetence.rejetee || c.etat == EtatCompetence.aRevalider,
  };
}
