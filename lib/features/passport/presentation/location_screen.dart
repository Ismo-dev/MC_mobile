import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/errors/app_failure.dart';
import 'package:mlc_mobile/core/utils/snackbars.dart';
import 'package:mlc_mobile/core/widgets/app_banner.dart';
import 'package:mlc_mobile/core/widgets/app_button.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/app_text_field.dart';
import 'package:mlc_mobile/core/widgets/choice_sheet_field.dart';
import 'package:mlc_mobile/core/widgets/form_scaffold.dart';
import 'package:mlc_mobile/core/widgets/state_views.dart';
import 'package:mlc_mobile/features/passport/domain/passport_models.dart';
import 'package:mlc_mobile/features/passport/presentation/passport_providers.dart';

/// Lieu de vie : au Mali (région, commune, quartier ou village) ou à l'étranger (diaspora :
/// pays de résidence et région du Mali où intervenir).
class LocationScreen extends ConsumerWidget {
  const LocationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(passportProvider)
      .when(
        skipLoadingOnReload: true,
        loading: () =>
            Scaffold(appBar: AppBar(), body: const LoadingView(lines: 3)),
        error: (e, _) => Scaffold(
          appBar: AppBar(),
          body: ErrorView(
            error: e,
            onRetry: () => ref.invalidate(passportProvider),
          ),
        ),
        data: (c) => _LieuForm(initial: c),
      );
}

/// Pays de la diaspora les plus fréquents ; « Autre » permet de saisir le code ISO.
const _paysDiaspora = <(String, String)>[
  ('FR', 'France'),
  ('CI', 'Côte d’Ivoire'),
  ('SN', 'Sénégal'),
  ('ES', 'Espagne'),
  ('US', 'États-Unis'),
  ('GA', 'Gabon'),
  ('CG', 'Congo'),
  ('CN', 'Chine'),
];

class _LieuForm extends ConsumerStatefulWidget {
  const _LieuForm({required this.initial});
  final Citoyen initial;
  @override
  ConsumerState<_LieuForm> createState() => _LieuFormState();
}

class _LieuFormState extends ConsumerState<_LieuForm> {
  final _formKey = GlobalKey<FormState>();
  late bool _aLetranger = widget.initial.diaspora;
  late String? _regionId = widget.initial.commune?.regionId;
  late String? _communeId = widget.initial.commune?.id;
  late String? _quartierId = widget.initial.quartierId;
  late String? _pays = widget.initial.diaspora
      ? widget.initial.paysResidence
      : null;
  late String? _interventionId = widget.initial.territoireInterventionId;
  final _autrePays = TextEditingController();
  String? _erreur;

  @override
  void dispose() {
    _autrePays.dispose();
    super.dispose();
  }

  String? get _codePays =>
      _pays == 'AUTRE' ? _autrePays.text.trim().toUpperCase() : _pays;

  Future<void> _enregistrer() async {
    final actions = ref.read(passportActionsProvider.notifier);
    bool ok;
    if (_aLetranger) {
      final code = _codePays;
      if (code == null || !RegExp(r'^[A-Z]{2}$').hasMatch(code)) {
        setState(() => _erreur = 'Choisissez votre pays de résidence.');
        return;
      }
      setState(() => _erreur = null);
      ok = await actions.updateDiaspora(
        paysResidence: code,
        territoireInterventionId: _interventionId,
      );
    } else {
      if (_communeId == null) {
        setState(() => _erreur = 'Choisissez votre commune.');
        return;
      }
      setState(() => _erreur = null);
      // Revenu au Mali : la résidence redevient « ML ».
      if (widget.initial.diaspora) {
        await actions.updateDiaspora(paysResidence: 'ML');
      }
      ok = await actions.updateLieu(
        communeId: _communeId!,
        quartierId: _quartierId,
      );
    }
    if (!ok || !mounted) return;
    showSuccess(context, 'Lieu de vie enregistré.');
    Navigator.of(context).maybePop();
  }

  Future<void> _proposerQuartier() async {
    final communeId = _communeId;
    if (communeId == null) return;
    final cree = await showModalBottomSheet<QuartierVillage>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ProposerQuartier(communeId: communeId),
    );
    if (cree != null && mounted) {
      ref.invalidate(quartiersProvider(communeId));
      setState(() => _quartierId = cree.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final actions = ref.watch(passportActionsProvider);
    final regions = ref.watch(regionsProvider);
    return FormScaffold(
      title: 'Lieu de vie',
      subtitle: 'Il aide les organisations proches de vous à vous trouver.',
      formKey: _formKey,
      submitLabel: 'Enregistrer',
      onSubmit: _enregistrer,
      isLoading: actions.isLoading,
      error: actions.hasError ? actions.error : null,
      children: [
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(
              value: false,
              icon: Icon(Icons.home_outlined),
              label: Text('Au Mali'),
            ),
            ButtonSegment(
              value: true,
              icon: Icon(Icons.flight_takeoff_rounded),
              label: Text('À l’étranger'),
            ),
          ],
          selected: {_aLetranger},
          onSelectionChanged: (s) => setState(() {
            _aLetranger = s.first;
            _erreur = null;
          }),
        ),
        if (_aLetranger) ..._diaspora(regions) else ..._mali(regions),
        if (_erreur != null)
          FormErrorBanner(error: ValidationFailure(_erreur!)),
      ],
    );
  }

  List<Widget> _mali(AsyncValue<List<Region>> regions) {
    final communes = _regionId == null
        ? null
        : ref.watch(communesProvider(_regionId!));
    final quartiers = _communeId == null
        ? null
        : ref.watch(quartiersProvider(_communeId!));
    final region = regions.asData?.value
        .where((r) => r.id == _regionId)
        .firstOrNull;
    final commune =
        communes?.asData?.value.where((c) => c.id == _communeId).firstOrNull ??
        (widget.initial.commune?.id == _communeId
            ? widget.initial.commune
            : null);
    final quartier = quartiers?.asData?.value
        .where((q) => q.id == _quartierId)
        .firstOrNull;
    return [
      ChoiceSheetField<Region>(
        label: 'Région',
        options: regions.asData?.value ?? const [],
        labelOf: (r) => r.nom,
        selected: region,
        isLoading: regions.isLoading,
        errorText: regions.hasError ? failureMessage(regions.error!) : null,
        onChanged: (r) => setState(() {
          _regionId = r.id;
          _communeId = null;
          _quartierId = null;
        }),
      ),
      ChoiceSheetField<Commune>(
        label: 'Commune',
        placeholder: _regionId == null
            ? 'Choisissez d’abord une région'
            : 'Choisir',
        enabled: _regionId != null,
        options: communes?.asData?.value ?? const [],
        labelOf: (c) => c.nom,
        selected: commune,
        isLoading: communes?.isLoading ?? false,
        errorText: communes != null && communes.hasError
            ? failureMessage(communes.error!)
            : null,
        onChanged: (c) => setState(() {
          _communeId = c.id;
          _quartierId = null;
        }),
      ),
      if (_communeId != null) ...[
        ChoiceSheetField<QuartierVillage>(
          label: 'Quartier ou village (facultatif)',
          placeholder: 'Choisir',
          options: quartiers?.asData?.value ?? const [],
          labelOf: (q) => q.enAttente ? '${q.nom} (en vérification)' : q.nom,
          selected: quartier,
          isLoading: quartiers?.isLoading ?? false,
          errorText: quartiers != null && quartiers.hasError
              ? failureMessage(quartiers.error!)
              : null,
          onChanged: (q) => setState(() => _quartierId = q.id),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _proposerQuartier,
            icon: const Icon(AppIcons.add, size: 18),
            label: const Text(
              'Mon quartier ou village n’est pas dans la liste',
            ),
          ),
        ),
      ],
    ];
  }

  List<Widget> _diaspora(AsyncValue<List<Region>> regions) {
    final text = Theme.of(context).textTheme;
    final intervention = regions.asData?.value
        .where((r) => r.id == _interventionId)
        .firstOrNull;
    return [
      const InfoBanner(
        tone: InfoTone.accent,
        icon: Icons.public_rounded,
        message:
            'Membre de la diaspora : indiquez où vous vivez et la région du Mali où vous pouvez intervenir '
            '(missions, investissements, transmission de savoir-faire).',
      ),
      Text('Pays de résidence', style: text.labelLarge),
      Wrap(
        spacing: AppSpace.xs,
        runSpacing: AppSpace.xs,
        children: [
          for (final p in [..._paysDiaspora, ('AUTRE', 'Autre')])
            ChoiceChip(
              label: Text(p.$2),
              selected: _pays == p.$1,
              onSelected: (_) => setState(() => _pays = p.$1),
            ),
        ],
      ),
      if (_pays == 'AUTRE')
        AppTextField(
          label: 'Code du pays (2 lettres)',
          hint: 'ex. DE, MA, CA',
          controller: _autrePays,
          maxLength: 2,
          textCapitalization: TextCapitalization.characters,
        ),
      ChoiceSheetField<Region>(
        label: 'Région du Mali où intervenir (facultatif)',
        options: regions.asData?.value ?? const [],
        labelOf: (r) => r.nom,
        selected: intervention,
        isLoading: regions.isLoading,
        onChanged: (r) => setState(() => _interventionId = r.id),
      ),
    ];
  }
}

/// Proposition d'un quartier ou village absent de la liste (vérifié ensuite par l'administration).
class _ProposerQuartier extends ConsumerStatefulWidget {
  const _ProposerQuartier({required this.communeId});
  final String communeId;
  @override
  ConsumerState<_ProposerQuartier> createState() => _ProposerQuartierState();
}

class _ProposerQuartierState extends ConsumerState<_ProposerQuartier> {
  final _nom = TextEditingController();
  bool _village = false;
  bool _envoi = false;
  Object? _erreur;

  @override
  void dispose() {
    _nom.dispose();
    super.dispose();
  }

  Future<void> _envoyer() async {
    if (_nom.text.trim().length < 2) {
      setState(() => _erreur = ValidationFailure('Indiquez le nom.'));
      return;
    }
    setState(() {
      _envoi = true;
      _erreur = null;
    });
    try {
      final q = await ref
          .read(passportRepositoryProvider)
          .proposerQuartier(
            widget.communeId,
            nom: _nom.text,
            village: _village,
          );
      if (mounted) Navigator.pop(context, q);
    } on AppFailure catch (e) {
      if (mounted) setState(() => _erreur = e);
    } finally {
      if (mounted) setState(() => _envoi = false);
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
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
          'Ajouter mon quartier ou village',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: AppSpace.xs),
        Text(
          'Il sera vérifié par l’administration ; vous pouvez déjà le choisir.',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: AppSpace.md),
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('Quartier')),
            ButtonSegment(value: true, label: Text('Village')),
          ],
          selected: {_village},
          onSelectionChanged: (s) => setState(() => _village = s.first),
        ),
        const SizedBox(height: AppSpace.md),
        AppTextField(
          label: _village ? 'Nom du village' : 'Nom du quartier',
          controller: _nom,
          textCapitalization: TextCapitalization.words,
        ),
        if (_erreur != null) ...[
          const SizedBox(height: AppSpace.sm),
          FormErrorBanner(error: _erreur!),
        ],
        const SizedBox(height: AppSpace.lg),
        AppButton(label: 'Ajouter', isLoading: _envoi, onPressed: _envoyer),
      ],
    ),
  );
}
