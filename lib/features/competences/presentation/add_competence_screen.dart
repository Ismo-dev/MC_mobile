import 'package:flutter/material.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/widgets/reveal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/core/errors/app_failure.dart';
import 'package:mlc_mobile/core/utils/snackbars.dart';
import 'package:mlc_mobile/core/widgets/app_button.dart';
import 'package:mlc_mobile/core/widgets/app_card.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/section_header.dart';
import 'package:mlc_mobile/core/widgets/state_views.dart';
import 'package:mlc_mobile/features/competences/domain/citoyen_competence.dart';
import 'package:mlc_mobile/features/competences/domain/competence_ref.dart';
import 'package:mlc_mobile/features/competences/presentation/competences_providers.dart';
import 'package:mlc_mobile/core/widgets/progressive_choice.dart';

/// Route : /competences/ajouter
/// Étape 1 : chercher dans le référentiel.
/// Étape 2 : choisir son niveau, puis son secteur parmi ceux que permet la compétence ;
/// chaque choix fait disparaître les autres options et révèle l'étape suivante.
/// Étape 3 : ouverture de la compétence pour y joindre directement ses preuves.
class AddCompetenceScreen extends ConsumerStatefulWidget {
  const AddCompetenceScreen({super.key});

  @override
  ConsumerState<AddCompetenceScreen> createState() =>
      _AddCompetenceScreenState();
}

class _AddCompetenceScreenState extends ConsumerState<AddCompetenceScreen> {
  final _search = TextEditingController();
  String _query = '';
  CompetenceRef? _selected;
  Niveau? _niveau;
  Parcours? _parcours;

  @override
  void initState() {
    super.initState();
    _search.addListener(() {
      final q = _search.text.trim();
      if (q != _query) setState(() => _query = q);
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final created = await ref
        .read(addCompetenceControllerProvider.notifier)
        .submit(competence: _selected!, niveau: _niveau!, parcours: _parcours!);
    if (created == null || !mounted) return;
    showSuccess(context, 'Compétence ajoutée. Joignez maintenant vos preuves.');
    // Les preuves font partie de la compétence : on ouvre directement sa fiche.
    context.pushReplacement('/competences/${created.id}');
  }

  @override
  Widget build(BuildContext context) {
    final add = ref.watch(addCompetenceControllerProvider);
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (w, a) => FadeTransition(
            opacity: a,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(.04, 0),
                end: Offset.zero,
              ).animate(a),
              child: w,
            ),
          ),
          child: _selected == null
              ? KeyedSubtree(
                  key: const ValueKey('recherche'),
                  child: _searchStep(),
                )
              : KeyedSubtree(
                  key: ValueKey(_selected!.id),
                  child: _levelStep(add),
                ),
        ),
      ),
    );
  }

  Widget _searchStep() => Padding(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeading(
          eyebrow: 'Nouvelle compétence',
          title: 'Que savez-vous faire ?',
          subtitle: 'Cherchez votre métier ou savoir-faire dans le répertoire des métiers (DOME) de l’ANPE.',
        ),
        const SizedBox(height: AppSpace.lg),
        TextField(
          controller: _search,
          textInputAction: TextInputAction.search,
          style: Theme.of(context).textTheme.bodyLarge,
          decoration: const InputDecoration(
            hintText: 'Ex. soudure, couture, logisticien',
            prefixIcon: Icon(AppIcons.search, size: 22),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: _query.length < 2
              ? const EmptyView(
                  message:
                      'Tapez au moins 2 lettres pour chercher une compétence.',
                  icon: AppIcons.competences,
                )
              : _Results(query: _query, onSelect: _choisirCompetence),
        ),
      ],
    ),
  );

  void _choisirCompetence(CompetenceRef c) => setState(() {
    _selected = c;
    _niveau = null;
    // Un seul secteur possible : il est choisi d'office, sans question inutile.
    _parcours = c.parcoursPossibles.length == 1
        ? c.parcoursPossibles.first
        : null;
  });

  Widget _levelStep(AsyncValue<void> add) {
    final busy = add.isLoading;
    final c = _selected!;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const PageHeading(
          eyebrow: 'Nouvelle compétence',
          title: 'Précisez votre niveau',
        ),
        const SizedBox(height: AppSpace.lg),
        AppCard(
          tone: AppCardTone.soft,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.nom, style: Theme.of(context).textTheme.titleMedium),
                    if (c.secteurNom != null || c.metierNom != null)
                      Text(
                        [
                          c.metierNom,
                          c.secteurNom,
                        ].whereType<String>().join(' · '),
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: AppColors.muted),
                      ),
                  ],
                ),
              ),
              TextButton(
                onPressed: busy
                    ? null
                    : () => setState(() {
                        _selected = null;
                        _niveau = null;
                        _parcours = null;
                      }),
                child: const Text('Changer'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const SectionHeader(title: 'Votre niveau'),
        ProgressiveChoice<Niveau>(
          options: Niveau.values,
          selected: _niveau,
          enabled: !busy,
          titleOf: (n) => n.label,
          descriptionOf: _levelDescription,
          onChanged: (n) => setState(() => _niveau = n),
        ),
        // Étape suivante : n'apparaît qu'une fois le niveau choisi.
        _Revelation(
          visible: _niveau != null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),
              const SectionHeader(title: 'Comment avez-vous appris ?'),
              ProgressiveChoice<Parcours>(
                options: c.parcoursPossibles,
                selected: _parcours,
                enabled: !busy,
                singleNote: Parcours.noteUnique(c.parcoursPossibles),
                titleOf: (p) => p.label,
                descriptionOf: (p) => p.description,
                detailsOf: (p) => _PreuvesAttendues(parcours: p),
                onChanged: (p) => setState(() => _parcours = p),
              ),
            ],
          ),
        ),
        _Revelation(
          visible: _niveau != null && _parcours != null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (add.hasError) ...[
                const SizedBox(height: 4),
                Text(
                  failureMessage(add.error!),
                  style: const TextStyle(color: AppColors.error),
                ),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 8),
              AppButton(
                label: 'Ajouter cette compétence',
                onPressed: _niveau == null || _parcours == null
                    ? null
                    : _submit,
                isLoading: busy,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Fait apparaître (ou disparaître) une étape en douceur.
class _Revelation extends StatelessWidget {
  const _Revelation({required this.visible, required this.child});
  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduit = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final duree = reduit ? Duration.zero : const Duration(milliseconds: 320);
    return AnimatedSize(
      duration: duree,
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: duree,
        transitionBuilder: (w, a) => FadeTransition(
          opacity: a,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, .06),
              end: Offset.zero,
            ).animate(a),
            child: w,
          ),
        ),
        child: visible
            ? KeyedSubtree(key: const ValueKey(true), child: child)
            : const SizedBox(key: ValueKey(false), width: double.infinity),
      ),
    );
  }
}

/// Ce que le secteur choisi implique : les preuves à joindre ensuite.
class _PreuvesAttendues extends StatelessWidget {
  const _PreuvesAttendues({required this.parcours});
  final Parcours parcours;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Preuves que vous pourrez joindre', style: text.titleSmall),
          const SizedBox(height: 8),
          for (final t in parcours.preuves)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  const Icon(Icons.task_alt, size: 18, color: AppColors.green),
                  const SizedBox(width: 8),
                  Expanded(child: Text(t.label, style: text.bodyMedium)),
                ],
              ),
            ),
          if (parcours == Parcours.informel)
            Text(
              "Pas de certificat ? Vous pourrez passer un test de validation dans un centre professionnel.",
              style: text.bodySmall?.copyWith(color: AppColors.muted),
            ),
        ],
      ),
    );
  }
}

class _Results extends ConsumerWidget {
  const _Results({required this.query, required this.onSelect});
  final String query;
  final ValueChanged<CompetenceRef> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(referentielSearchProvider(query));
    return AsyncValueView<List<CompetenceRef>>(
      value: value,
      onRetry: () => ref.invalidate(referentielSearchProvider(query)),
      isEmpty: (d) => d.isEmpty,
      emptyMessage: 'Aucune compétence trouvée. Essayez un autre mot.',
      data: (items) => ListView.separated(
        padding: const EdgeInsets.only(top: 4, bottom: 16),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, i) => Reveal(
          index: i,
          child: _Resultat(item: items[i], onTap: () => onSelect(items[i])),
        ),
      ),
    );
  }
}

/// Résultat de recherche DOME : nom, métier et secteur, type (métier ou compétence), code officiel.
class _Resultat extends StatelessWidget {
  const _Resultat({required this.item, required this.onTap});
  final CompetenceRef item;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final chemin = [
      item.metierNom,
      item.secteurNom,
    ].whereType<String>().join(' · ');
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: item.estMetier ? AppColors.goldSoft : AppColors.greenSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              item.estMetier ? AppIcons.experiences : AppIcons.competences,
              size: 20,
              color: item.estMetier ? AppColors.goldDeep : AppColors.green,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.nom, style: text.titleSmall),
                if (chemin.isNotEmpty)
                  Text(
                    chemin,
                    style: text.bodySmall?.copyWith(color: AppColors.muted),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    Text(
                      item.estMetier ? 'Métier' : 'Compétence',
                      style: text.labelSmall?.copyWith(
                        color: item.estMetier
                            ? AppColors.goldDeep
                            : AppColors.green,
                      ),
                    ),
                    if (item.code != null)
                      Text(
                        '· ${item.code}',
                        style: text.labelSmall?.copyWith(
                          color: AppColors.muted,
                        ),
                      ),
                    if (item.parcoursPossibles.length == 1)
                      Text(
                        '· ${item.parcoursPossibles.first.label} uniquement',
                        style: text.labelSmall?.copyWith(
                          color: AppColors.muted,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(AppIcons.chevron, color: AppColors.muted),
        ],
      ),
    );
  }
}

String _levelDescription(Niveau n) => switch (n) {
  Niveau.debutant => "Je découvre ou j'apprends encore.",
  Niveau.intermediaire => 'Je réalise seul les tâches courantes.',
  Niveau.expert => 'Je maîtrise et je peux former les autres.',
};
