import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/errors/app_failure.dart';
import 'package:mlc_mobile/core/utils/date_format.dart';
import 'package:mlc_mobile/core/utils/snackbars.dart';
import 'package:mlc_mobile/core/utils/validators.dart';
import 'package:mlc_mobile/core/widgets/app_banner.dart';
import 'package:mlc_mobile/core/widgets/app_button.dart';
import 'package:mlc_mobile/core/widgets/app_card.dart';
import 'package:mlc_mobile/core/widgets/app_dialogs.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';
import 'package:mlc_mobile/core/widgets/app_text_field.dart';
import 'package:mlc_mobile/core/widgets/state_views.dart';
import 'package:mlc_mobile/features/competences/domain/citoyen_competence.dart';
import 'package:mlc_mobile/features/competences/domain/competence_ref.dart';
import 'package:mlc_mobile/features/competences/presentation/competences_providers.dart';
import 'package:mlc_mobile/features/organisation/domain/organisation_models.dart';
import 'package:mlc_mobile/features/organisation/presentation/organisation_providers.dart';
import 'package:mlc_mobile/shared/widgets/region_commune_fields.dart';

/// Création ou modification d'un besoin. On l'enregistre en brouillon ou on le publie
/// (la publication exige une organisation approuvée : le serveur le vérifie aussi).
class BesoinFormScreen extends ConsumerStatefulWidget {
  const BesoinFormScreen({super.key, this.besoinId});
  final String? besoinId;

  @override
  ConsumerState<BesoinFormScreen> createState() => _BesoinFormScreenState();
}

class _BesoinFormScreenState extends ConsumerState<BesoinFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titre = TextEditingController();
  final _description = TextEditingController();
  List<BesoinCompetence> _competences = [];
  String? _regionId;
  String? _communeId;
  DateTime? _debut;
  DateTime? _fin;
  StatutBesoin _statutInitial = StatutBesoin.brouillon;
  bool _charge = false;
  StatutBesoin? _envoi;
  Object? _erreur;
  String? _erreurCompetences;

  bool get _edition => widget.besoinId != null;

  @override
  void dispose() {
    _titre.dispose();
    _description.dispose();
    super.dispose();
  }

  void _remplir(Besoin b) {
    if (_charge) return;
    _charge = true;
    _titre.text = b.titre;
    _description.text = b.description ?? '';
    _competences = [...b.competences];
    _regionId = b.regionId;
    _communeId = b.communeId;
    _debut = b.dateDebut;
    _fin = b.dateFin;
    _statutInitial = b.statut;
  }

  Future<void> _enregistrer(StatutBesoin statut) async {
    FocusScope.of(context).unfocus();
    final formOk = _formKey.currentState!.validate();
    setState(
      () => _erreurCompetences = _competences.isEmpty
          ? 'Ajoutez au moins une compétence recherchée.'
          : null,
    );
    if (!formOk || _competences.isEmpty) return;
    if (_debut != null && _fin != null && _fin!.isBefore(_debut!)) {
      setState(
        () => _erreur = ValidationFailure(
          'La date de fin doit suivre la date de début.',
        ),
      );
      return;
    }
    setState(() {
      _envoi = statut;
      _erreur = null;
    });
    try {
      final profil = await ref.read(organisationProfilProvider.future);
      final saisie = BesoinSaisie(
        titre: _titre.text,
        description: _description.text,
        statut: statut,
        dateDebut: _debut,
        dateFin: _fin,
        competences: _competences,
        regionId: _regionId,
        communeId: _communeId,
      );
      final repo = ref.read(organisationRepositoryProvider);
      final besoin = _edition
          ? await repo.modifierBesoin(widget.besoinId!, profil.id, saisie)
          : await repo.creerBesoin(profil.id, saisie);
      if (!mounted) return;
      rafraichirBesoins(ref, id: besoin.id);
      showSuccess(
        context,
        statut == StatutBesoin.ouvert
            ? 'Besoin publié.'
            : 'Brouillon enregistré.',
      );
      if (_edition) {
        context.pop();
      } else {
        context.pushReplacement('/organisation/besoins/${besoin.id}');
      }
    } on AppFailure catch (e) {
      if (mounted) setState(() => _erreur = e);
    } finally {
      if (mounted) setState(() => _envoi = null);
    }
  }

  Future<void> _ajouterCompetence() async {
    final ref0 = await showAppBottomSheet<CompetenceRef>(
      context,
      builder: (_) => const _ChoixCompetence(),
    );
    if (ref0 == null || !mounted) return;
    if (_competences.any((c) => c.competenceId == ref0.id)) {
      showError(context, 'Cette compétence est déjà dans la liste.');
      return;
    }
    setState(() {
      _competences = [
        ..._competences,
        BesoinCompetence(
          competenceId: ref0.id,
          competenceNom: ref0.nom,
          niveauMinimum: Niveau.intermediaire,
          quantite: 1,
        ),
      ];
      _erreurCompetences = null;
    });
  }

  Future<void> _choisirDate({required bool debut}) async {
    final now = DateTime.now();
    final initial =
        (debut ? _debut : _fin) ??
        (debut ? now : (_debut ?? now).add(const Duration(days: 30)));
    final d = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
      helpText: debut ? 'Date de début' : 'Date de fin',
    );
    if (d != null) setState(() => debut ? _debut = d : _fin = d);
  }

  @override
  Widget build(BuildContext context) {
    if (_edition && !_charge) {
      final value = ref.watch(besoinProvider(widget.besoinId!));
      if (value.hasValue) {
        _remplir(value.value!);
      } else {
        return Scaffold(
          appBar: AppBar(),
          body: value.hasError
              ? ErrorView(
                  error: value.error!,
                  onRetry: () =>
                      ref.invalidate(besoinProvider(widget.besoinId!)),
                )
              : const LoadingView(lines: 4),
        );
      }
    }
    final profil = ref.watch(organisationProfilProvider).asData?.value;
    final peutPublier = profil?.peutPublier ?? false;
    final text = Theme.of(context).textTheme;
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: AppPage(
        title: _edition ? 'Modifier le besoin' : 'Nouveau besoin',
        subtitle: 'Les compétences, le niveau et le lieu',
        bottomBar: BottomActionBar(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_erreur != null) ...[
                FormErrorBanner(error: _erreur!),
                const SizedBox(height: AppSpace.sm),
              ],
              Row(
                children: [
                  if (_statutInitial == StatutBesoin.brouillon) ...[
                    Expanded(
                      child: AppButton(
                        label: 'Brouillon',
                        variant: AppButtonVariant.secondary,
                        isLoading: _envoi == StatutBesoin.brouillon,
                        onPressed: _envoi == null
                            ? () => _enregistrer(StatutBesoin.brouillon)
                            : null,
                      ),
                    ),
                    const SizedBox(width: AppSpace.sm),
                  ],
                  Expanded(
                    child: AppButton(
                      label: _statutInitial == StatutBesoin.brouillon
                          ? 'Publier'
                          : 'Enregistrer',
                      icon: _statutInitial == StatutBesoin.brouillon
                          ? Icons.campaign_rounded
                          : AppIcons.check,
                      isLoading:
                          _envoi != null && _envoi != StatutBesoin.brouillon,
                      onPressed:
                          _envoi == null &&
                              (peutPublier ||
                                  _statutInitial != StatutBesoin.brouillon)
                          ? () => _enregistrer(
                              _statutInitial == StatutBesoin.brouillon
                                  ? StatutBesoin.ouvert
                                  : _statutInitial,
                            )
                          : null,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        slivers: [
          SliverBody(
            spacing: AppSpace.lg,
            children: [
              if (profil != null &&
                  !peutPublier &&
                  _statutInitial == StatutBesoin.brouillon)
                const InfoBanner(
                  tone: InfoTone.accent,
                  icon: Icons.hourglass_top_rounded,
                  message:
                      'Votre organisation est en cours de vérification : enregistrez ce besoin en brouillon, '
                      'vous le publierez après l’approbation.',
                ),
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppTextField(
                      label: 'Intitulé',
                      hint: 'Ex. 3 électriciens pour un chantier à Kati',
                      controller: _titre,
                      maxLength: 200,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      validator: (v) =>
                          Validators.required(v, field: 'L’intitulé'),
                    ),
                    const SizedBox(height: AppSpace.md),
                    AppTextField(
                      label: 'Description (facultatif)',
                      hint: 'Missions, conditions, durée…',
                      controller: _description,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                    ),
                  ],
                ),
              ),
              _Competences(
                items: _competences,
                erreur: _erreurCompetences,
                onAjouter: _ajouterCompetence,
                onChanger: (i, c) =>
                    setState(() => _competences = [..._competences]..[i] = c),
                onRetirer: (i) => setState(
                  () => _competences = [..._competences]..removeAt(i),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Lieu', style: text.titleMedium),
                  const SizedBox(height: AppSpace.xxs),
                  Text(
                    'Sans lieu, le besoin vaut pour tout le Mali.',
                    style: text.bodySmall?.copyWith(color: AppColors.muted),
                  ),
                  const SizedBox(height: AppSpace.sm),
                  RegionCommuneFields(
                    regionId: _regionId,
                    communeId: _communeId,
                    regionLabel: 'Région (facultatif)',
                    communeLabel: 'Commune (facultatif)',
                    onRegion: (r) => setState(() {
                      _regionId = r.id;
                      _communeId = null;
                    }),
                    onCommune: (c) => setState(() => _communeId = c.id),
                  ),
                  if (_regionId != null)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: () => setState(() {
                          _regionId = null;
                          _communeId = null;
                        }),
                        child: const Text('Tout le Mali'),
                      ),
                    ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Période (facultatif)', style: text.titleMedium),
                  const SizedBox(height: AppSpace.sm),
                  Row(
                    children: [
                      Expanded(
                        child: _ChampDate(
                          label: 'Début',
                          date: _debut,
                          onTap: () => _choisirDate(debut: true),
                        ),
                      ),
                      const SizedBox(width: AppSpace.sm),
                      Expanded(
                        child: _ChampDate(
                          label: 'Fin',
                          date: _fin,
                          onTap: () => _choisirDate(debut: false),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChampDate extends StatelessWidget {
  const _ChampDate({
    required this.label,
    required this.date,
    required this.onTap,
  });
  final String label;
  final DateTime? date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    semanticLabel:
        '$label : ${date == null ? 'non renseignée' : formatDateFr(date!)}',
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpace.md,
      vertical: AppSpace.sm,
    ),
    child: Row(
      children: [
        const Icon(AppIcons.calendar, size: 18, color: AppColors.green),
        const SizedBox(width: AppSpace.xs),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: AppColors.muted),
              ),
              Text(
                date == null ? 'Choisir' : formatDateFr(date!),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Compétences recherchées : niveau minimum et nombre de personnes pour chacune.
class _Competences extends StatelessWidget {
  const _Competences({
    required this.items,
    required this.erreur,
    required this.onAjouter,
    required this.onChanger,
    required this.onRetirer,
  });
  final List<BesoinCompetence> items;
  final String? erreur;
  final VoidCallback onAjouter;
  final void Function(int, BesoinCompetence) onChanger;
  final ValueChanged<int> onRetirer;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Compétences recherchées', style: text.titleMedium),
        const SizedBox(height: AppSpace.sm),
        for (var i = 0; i < items.length; i++) ...[
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        items[i].competenceNom,
                        style: text.titleSmall,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Retirer ${items[i].competenceNom}',
                      icon: const Icon(AppIcons.delete, color: AppColors.muted),
                      onPressed: () => onRetirer(i),
                    ),
                  ],
                ),
                Text(
                  'Niveau minimum',
                  style: text.labelMedium?.copyWith(color: AppColors.muted),
                ),
                const SizedBox(height: AppSpace.xxs),
                Wrap(
                  spacing: AppSpace.xs,
                  runSpacing: AppSpace.xs,
                  children: [
                    for (final n in Niveau.values)
                      ChoiceChip(
                        label: Text(n.label),
                        selected: items[i].niveauMinimum == n,
                        onSelected: (_) =>
                            onChanger(i, items[i].copyWith(niveauMinimum: n)),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpace.sm),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Nombre de personnes',
                        style: text.labelMedium?.copyWith(
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                    IconButton.outlined(
                      tooltip: 'Une personne de moins',
                      icon: const Icon(Icons.remove_rounded),
                      onPressed: items[i].quantite > 1
                          ? () => onChanger(
                              i,
                              items[i].copyWith(
                                quantite: items[i].quantite - 1,
                              ),
                            )
                          : null,
                    ),
                    SizedBox(
                      width: 40,
                      child: Text(
                        '${items[i].quantite}',
                        textAlign: TextAlign.center,
                        style: text.titleMedium,
                      ),
                    ),
                    IconButton.outlined(
                      tooltip: 'Une personne de plus',
                      icon: const Icon(AppIcons.add),
                      onPressed: () => onChanger(
                        i,
                        items[i].copyWith(quantite: items[i].quantite + 1),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.sm),
        ],
        AppButton(
          label: items.isEmpty
              ? 'Ajouter une compétence'
              : 'Ajouter une autre compétence',
          icon: AppIcons.add,
          variant: AppButtonVariant.tonal,
          onPressed: onAjouter,
        ),
        if (erreur != null) ...[
          const SizedBox(height: AppSpace.xs),
          Text(
            erreur!,
            style: text.bodySmall?.copyWith(color: AppColors.error),
          ),
        ],
      ],
    );
  }
}

/// Recherche d'une compétence ou d'un métier dans le référentiel DOME.
class _ChoixCompetence extends ConsumerStatefulWidget {
  const _ChoixCompetence();
  @override
  ConsumerState<_ChoixCompetence> createState() => _ChoixCompetenceState();
}

class _ChoixCompetenceState extends ConsumerState<_ChoixCompetence> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final pret = _q.trim().length >= 2;
    final resultats = pret
        ? ref.watch(referentielSearchProvider(_q.trim()))
        : null;
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * .75,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpace.gutter,
          0,
          AppSpace.gutter,
          MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Compétence recherchée', style: text.titleLarge),
            const SizedBox(height: AppSpace.sm),
            AppTextField(
              label: 'Métier ou compétence',
              hint: 'Ex. maçonnerie, couture, soudure',
              onChanged: (v) => setState(() => _q = v),
              textInputAction: TextInputAction.search,
            ),
            const SizedBox(height: AppSpace.sm),
            Expanded(
              child: resultats == null
                  ? Text(
                      'Saisissez au moins 2 lettres.',
                      style: text.bodySmall?.copyWith(color: AppColors.muted),
                    )
                  : resultats.when(
                      loading: () => const LoadingView(lines: 3, compact: true),
                      error: (e, _) => ErrorView(
                        error: e,
                        onRetry: () => ref.invalidate(
                          referentielSearchProvider(_q.trim()),
                        ),
                      ),
                      data: (items) => items.isEmpty
                          ? const EmptyView(
                              icon: AppIcons.notFound,
                              message: 'Aucun résultat. Essayez un autre mot.',
                            )
                          : ListView.separated(
                              itemCount: items.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: AppSpace.xs),
                              itemBuilder: (_, i) {
                                final c = items[i];
                                final chemin = [
                                  c.metierNom,
                                  c.secteurNom,
                                ].whereType<String>().join(' · ');
                                return AppCard(
                                  onTap: () => Navigator.pop(context, c),
                                  child: Row(
                                    children: [
                                      Icon(
                                        c.estMetier
                                            ? AppIcons.experiences
                                            : AppIcons.competences,
                                        color: c.estMetier
                                            ? AppColors.goldDeep
                                            : AppColors.green,
                                      ),
                                      const SizedBox(width: AppSpace.sm),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(c.nom, style: text.titleSmall),
                                            if (chemin.isNotEmpty)
                                              Text(
                                                chemin,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: text.bodySmall?.copyWith(
                                                  color: AppColors.muted,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      const Icon(
                                        AppIcons.add,
                                        color: AppColors.green,
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
