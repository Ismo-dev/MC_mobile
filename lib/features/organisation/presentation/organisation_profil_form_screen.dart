import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/errors/app_failure.dart';
import 'package:mlc_mobile/core/utils/snackbars.dart';
import 'package:mlc_mobile/core/utils/validators.dart';
import 'package:mlc_mobile/core/widgets/app_text_field.dart';
import 'package:mlc_mobile/core/widgets/choice_sheet_field.dart';
import 'package:mlc_mobile/core/widgets/form_scaffold.dart';
import 'package:mlc_mobile/core/widgets/state_views.dart';
import 'package:mlc_mobile/features/organisation/domain/organisation_models.dart';
import 'package:mlc_mobile/features/organisation/presentation/organisation_providers.dart';
import 'package:mlc_mobile/shared/widgets/region_commune_fields.dart';

/// Modification du profil : seuls les numéros exigés par le type d'organisation sont demandés.
class OrganisationProfilFormScreen extends ConsumerWidget {
  const OrganisationProfilFormScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(organisationProfilProvider);
    return value.when(
      loading: () =>
          Scaffold(appBar: AppBar(), body: const LoadingView(lines: 4)),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorView(
          error: e,
          onRetry: () => ref.invalidate(organisationProfilProvider),
        ),
      ),
      data: (p) => _Formulaire(profil: p),
    );
  }
}

class _Formulaire extends ConsumerStatefulWidget {
  const _Formulaire({required this.profil});
  final OrganisationProfil profil;
  @override
  ConsumerState<_Formulaire> createState() => _FormulaireState();
}

class _FormulaireState extends ConsumerState<_Formulaire> {
  final _formKey = GlobalKey<FormState>();
  late final OrganisationProfil p = widget.profil;
  late final _nom = TextEditingController(text: p.nom);
  late final _sigle = TextEditingController(text: p.sigle);
  late final _description = TextEditingController(text: p.description);
  late final _secteur = TextEditingController(text: p.secteurActivite);
  late final _effectif = TextEditingController(text: p.effectif?.toString());
  late final _rccm = TextEditingController(text: p.numeroRccm);
  late final _nif = TextEditingController(text: p.nif);
  late final _recepisse = TextEditingController(text: p.numeroRecepisse);
  late final _accord = TextEditingController(text: p.numeroAccordCadre);
  late final _acte = TextEditingController(text: p.referenceActe);
  late final _adresse = TextEditingController(text: p.adresse);
  late final _site = TextEditingController(text: p.siteWeb);
  late final _respNom = TextEditingController(text: p.responsableNom);
  late final _respFonction = TextEditingController(text: p.responsableFonction);
  late final _respTel = TextEditingController(text: p.responsableTelephone);
  late TypeOrganisation? _type = p.type;
  late String? _regionId = p.regionId;
  late String? _communeId = p.communeId;
  bool _envoi = false;
  Object? _erreur;
  String? _erreurType;
  String? _erreurCommune;

  List<TextEditingController> get _champs => [
    _nom,
    _sigle,
    _description,
    _secteur,
    _effectif,
    _rccm,
    _nif,
    _recepisse,
    _accord,
    _acte,
    _adresse,
    _site,
    _respNom,
    _respFonction,
    _respTel,
  ];

  @override
  void dispose() {
    for (final c in _champs) {
      c.dispose();
    }
    super.dispose();
  }

  String? Function(String?) _exige(bool requis, String champ) =>
      (v) => requis ? Validators.required(v, field: champ) : null;

  Future<void> _enregistrer() async {
    FocusScope.of(context).unfocus();
    final ok = _formKey.currentState!.validate();
    setState(() {
      _erreurType = _type == null ? 'Choisissez le type d’organisation.' : null;
      _erreurCommune = _communeId == null
          ? 'La commune du siège est obligatoire.'
          : null;
    });
    if (!ok || _type == null || _communeId == null) return;
    setState(() {
      _envoi = true;
      _erreur = null;
    });
    try {
      final t = _type!;
      await ref
          .read(organisationRepositoryProvider)
          .modifierProfil(
            OrganisationProfilSaisie(
              base: p,
              nom: _nom.text,
              description: _description.text,
              type: t,
              communeId: _communeId!,
              responsableNom: _respNom.text,
              sigle: _sigle.text,
              secteurActivite: _secteur.text,
              effectif: int.tryParse(_effectif.text.trim()),
              // Un numéro qui n'est plus demandé pour le nouveau type est conservé tel quel.
              numeroRccm: _rccm.text,
              nif: _nif.text,
              numeroRecepisse: _recepisse.text,
              numeroAccordCadre: _accord.text,
              referenceActe: _acte.text,
              adresse: _adresse.text,
              siteWeb: _site.text,
              responsableFonction: _respFonction.text,
              responsableTelephone: _respTel.text,
            ),
          );
      ref
        ..invalidate(organisationProfilProvider)
        ..invalidate(organisationTableauProvider);
      if (!mounted) return;
      showSuccess(context, 'Profil enregistré.');
      context.pop();
    } on AppFailure catch (e) {
      if (mounted) setState(() => _erreur = e);
    } finally {
      if (mounted) setState(() => _envoi = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final t = _type;
    Widget titre(String s) => Padding(
      padding: const EdgeInsets.only(top: AppSpace.lg, bottom: AppSpace.sm),
      child: Text(s, style: text.titleMedium),
    );
    const gap = SizedBox(height: AppSpace.md);
    return FormScaffold(
      title: 'Modifier le profil',
      subtitle: 'Ces informations sont vérifiées par l’administration',
      formKey: _formKey,
      submitLabel: 'Enregistrer',
      onSubmit: _enregistrer,
      isLoading: _envoi,
      error: _erreur,
      children: [
        AppTextField(
          label: 'Nom de l’organisation',
          controller: _nom,
          maxLength: 150,
          textCapitalization: TextCapitalization.words,
          validator: (v) => Validators.required(v, field: 'Le nom'),
        ),
        gap,
        AppTextField(
          label: 'Sigle (facultatif)',
          controller: _sigle,
          maxLength: 30,
        ),
        gap,
        AppTextField(
          label: 'Présentation (facultatif)',
          hint: 'Activité, valeurs, ce que vous proposez aux talents',
          controller: _description,
          maxLines: 4,
          textCapitalization: TextCapitalization.sentences,
        ),
        titre('Identité juridique'),
        ChoiceSheetField<TypeOrganisation>(
          label: 'Type d’organisation',
          options: TypeOrganisation.values,
          labelOf: (t) => t.label,
          selected: t,
          errorText: _erreurType,
          onChanged: (v) => setState(() {
            _type = v;
            _erreurType = null;
          }),
        ),
        if (t != null && t != p.type) ...[
          const SizedBox(height: AppSpace.xs),
          Text(
            'Changer de type peut changer les pièces à fournir.',
            style: text.bodySmall?.copyWith(color: AppColors.goldDeep),
          ),
        ],
        gap,
        AppTextField(
          label: 'Secteur d’activité (facultatif)',
          controller: _secteur,
          maxLength: 150,
        ),
        gap,
        AppTextField(
          label: 'Effectif (facultatif)',
          controller: _effectif,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        if (t != null && (t.exigeRccm || p.numeroRccm != null)) ...[
          gap,
          AppTextField(
            label: t.exigeRccm ? 'Numéro RCCM' : 'Numéro RCCM (facultatif)',
            controller: _rccm,
            textCapitalization: TextCapitalization.characters,
            validator: _exige(t.exigeRccm, 'Le numéro RCCM'),
          ),
        ],
        if (t != null && (t.exigeNif || p.nif != null)) ...[
          gap,
          AppTextField(
            label: t.exigeNif ? 'NIF' : 'NIF (facultatif)',
            controller: _nif,
            textCapitalization: TextCapitalization.characters,
            validator: _exige(t.exigeNif, 'Le NIF'),
          ),
        ],
        if (t != null && (t.exigeRecepisse || p.numeroRecepisse != null)) ...[
          gap,
          AppTextField(
            label: 'Numéro du récépissé de déclaration',
            controller: _recepisse,
            validator: _exige(t.exigeRecepisse, 'Le numéro du récépissé'),
          ),
        ],
        if (t != null &&
            (t.exigeAccordCadre || p.numeroAccordCadre != null)) ...[
          gap,
          AppTextField(
            label: 'Numéro de l’accord-cadre',
            controller: _accord,
            validator: _exige(
              t.exigeAccordCadre,
              'Le numéro de l’accord-cadre',
            ),
          ),
        ],
        if (t != null && (t.exigeActe || p.referenceActe != null)) ...[
          gap,
          AppTextField(
            label: t == TypeOrganisation.internationale
                ? 'Référence de l’accord de siège ou de l’agrément'
                : 'Référence de l’acte de création',
            controller: _acte,
            validator: _exige(t.exigeActe, 'La référence'),
          ),
        ],
        titre('Siège'),
        RegionCommuneFields(
          regionId: _regionId,
          communeId: _communeId,
          communeError: _erreurCommune,
          onRegion: (r) => setState(() {
            _regionId = r.id;
            _communeId = null;
          }),
          onCommune: (c) => setState(() {
            _communeId = c.id;
            _erreurCommune = null;
          }),
        ),
        gap,
        AppTextField(
          label: 'Adresse (facultatif)',
          controller: _adresse,
          maxLength: 255,
        ),
        gap,
        AppTextField(
          label: 'Site web (facultatif)',
          controller: _site,
          keyboardType: TextInputType.url,
          hint: 'exemple.ml',
        ),
        titre('Responsable légal'),
        AppTextField(
          label: 'Nom du responsable',
          controller: _respNom,
          textCapitalization: TextCapitalization.words,
          validator: (v) =>
              Validators.required(v, field: 'Le nom du responsable'),
        ),
        gap,
        AppTextField(label: 'Fonction (facultatif)', controller: _respFonction),
        gap,
        AppTextField(
          label: 'Téléphone du responsable (facultatif)',
          controller: _respTel,
          keyboardType: TextInputType.phone,
        ),
      ],
    );
  }
}
