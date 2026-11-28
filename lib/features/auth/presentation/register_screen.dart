import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/app/router/routes.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_theme.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/errors/app_failure.dart';
import 'package:mlc_mobile/core/location/position_ponctuelle.dart';
import 'package:mlc_mobile/core/utils/validators.dart';
import 'package:mlc_mobile/core/widgets/app_banner.dart';
import 'package:mlc_mobile/core/widgets/app_button.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/app_text_field.dart';
import 'package:mlc_mobile/core/widgets/choice_sheet_field.dart';
import 'package:mlc_mobile/core/widgets/step_indicator.dart';
import 'package:mlc_mobile/features/auth/domain/auth_repository.dart';
import 'package:mlc_mobile/features/auth/presentation/auth_providers.dart';
import 'package:mlc_mobile/features/auth/presentation/widgets/auth_layout.dart';
import 'package:mlc_mobile/features/passport/domain/passport_models.dart';
import 'package:mlc_mobile/features/passport/presentation/passport_providers.dart';

/// Création du passeport en trois étapes courtes : qui vous êtes, où vous vivez, vos accès.
/// Chaque étape se valide avant de passer à la suivante ; rien n'est envoyé avant la dernière.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});
  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

const _etapes = ['Vous', 'Votre lieu', 'Vos accès'];
const _titres = ['Qui êtes-vous ?', 'Où vivez-vous ?', 'Vos accès'];
const _accroches = [
  'Votre nom tel qu’il apparaîtra sur votre passeport de compétences.',
  'Pour vous proposer des opportunités près de chez vous.',
  'Votre numéro sert à vous connecter et à recevoir vos codes.',
];

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _forms = [
    GlobalKey<FormState>(),
    GlobalKey<FormState>(),
    GlobalKey<FormState>(),
  ];
  int _etape = 0;

  final _nom = TextEditingController();
  final _prenom = TextEditingController();
  final _tel = TextEditingController();
  final _email = TextEditingController();
  final _pwd = TextEditingController();
  final _pwd2 = TextEditingController();
  Sexe? _sexe;
  String? _regionId;
  String? _communeId;
  bool _conditions = false;
  String? _erreurSexe;
  String? _erreurTerritoire;
  String? _erreurConditions;

  // Détection de la position : proposée, jamais imposée ; la position n'est pas conservée.
  _Detection _detection = _Detection.aProposer;
  String? _detectionMessage;
  Commune? _detectee;
  bool _reglagesProposes = false;

  @override
  void dispose() {
    for (final c in [_nom, _prenom, _tel, _email, _pwd, _pwd2]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _detecter() async {
    setState(() {
      _detection = _Detection.enCours;
      _detectionMessage = null;
    });
    try {
      final pos = await lirePositionUneFois();
      final commune = await ref
          .read(passportRepositoryProvider)
          .detecterCommune(pos.latitude, pos.longitude);
      if (!mounted) return;
      if (commune == null) {
        setState(() {
          _detection = _Detection.manuelle;
          _detectionMessage = 'Nous n’avons pas reconnu votre commune. Choisissez-la dans la liste.';
        });
        return;
      }
      setState(() {
        _regionId = commune.regionId;
        _communeId = commune.id;
        _erreurTerritoire = null;
        _detection = _Detection.trouvee;
        _detectee = commune;
        _detectionMessage = '${commune.nom}, ${commune.regionNom}';
      });
    } on PositionIndisponible catch (e) {
      if (!mounted) return;
      setState(() {
        _detection = _Detection.manuelle;
        _detectionMessage =
            '${e.message} Choisissez votre commune dans la liste.';
        _reglagesProposes = e.ouvrirReglages;
      });
    } on AppFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _detection = _Detection.manuelle;
        _detectionMessage =
            '${failureMessage(e)} Choisissez votre commune dans la liste.';
      });
    }
  }

  bool _etapeValide() {
    final formOk = _forms[_etape].currentState!.validate();
    switch (_etape) {
      case 0:
        setState(
          () => _erreurSexe = _sexe == null ? 'Indiquez votre sexe.' : null,
        );
        return formOk && _sexe != null;
      case 1:
        setState(
          () => _erreurTerritoire = _communeId == null
              ? (_regionId == null
                    ? 'Choisissez votre région.'
                    : 'Choisissez votre commune.')
              : null,
        );
        return _communeId != null;
      default:
        setState(
          () => _erreurConditions = _conditions
              ? null
              : 'Acceptez les conditions pour créer votre compte.',
        );
        return formOk && _conditions;
    }
  }

  Future<void> _suivant() async {
    FocusScope.of(context).unfocus();
    if (!_etapeValide()) return;
    if (_etape < _etapes.length - 1) {
      setState(() => _etape++);
      return;
    }
    final ok = await ref
        .read(authControllerProvider.notifier)
        .register(
          RegisterData(
            nom: _nom.text.trim(),
            prenom: _prenom.text.trim(),
            telephone: _tel.text.replaceAll(RegExp(r'[\s\-.]'), ''),
            email: _email.text.trim().isEmpty ? null : _email.text.trim(),
            password: _pwd.text,
            communeId: _communeId,
            sexe: _sexe!.apiCode,
            conditionsAcceptees: _conditions,
          ),
        );
    if (!ok || !mounted) return;
    // Compte créé mais bloqué : la session s'ouvre à la saisie du code reçu.
    // Numéro déjà enrôlé par un agent ou une organisation : le code sert à activer ce compte.
    final activation = ref.read(verificationProvider)?.activation ?? false;
    context.go(activation ? AppRoutes.activation : AppRoutes.verify);
  }

  void _precedent() {
    if (_etape == 0) {
      context.canPop() ? context.pop() : context.go(AppRoutes.login);
    } else {
      setState(() => _etape--);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final busy = auth.isLoading;
    final derniere = _etape == _etapes.length - 1;
    return PopScope(
      canPop: _etape == 0 && !busy,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !busy) _precedent();
      },
      child: AuthLayout(
        compact: true,
        eyebrow: 'Étape ${_etape + 1} sur ${_etapes.length}',
        title: _titres[_etape],
        subtitle: _accroches[_etape],
        onBack: busy ? null : _precedent,
        header: StepIndicator(
          current: _etape,
          total: _etapes.length,
          label: _etapes[_etape],
          showText: false,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AnimatedSwitcher(
              duration: AppMotion.base,
              switchInCurve: AppMotion.enter,
              switchOutCurve: AppMotion.exit,
              transitionBuilder: (child, a) => FadeTransition(
                opacity: a,
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(.04, 0),
                    end: Offset.zero,
                  ).animate(a),
                  child: child,
                ),
              ),
              child: KeyedSubtree(
                key: ValueKey(_etape),
                child: switch (_etape) {
                  0 => _etapeIdentite(busy),
                  1 => _etapeLieu(busy),
                  _ => _etapeAcces(busy),
                },
              ),
            ),
            if (auth.hasError) ...[
              const SizedBox(height: AppSpace.md),
              FormErrorBanner(error: auth.error!),
            ],
            const SizedBox(height: AppSpace.lg),
            AppButton(
              label: derniere ? 'Créer mon passeport' : 'Continuer',
              icon: derniere ? AppIcons.check : AppIcons.arrowRight,
              onPressed: _suivant,
              isLoading: busy,
            ),
            if (_etape == 0) ...[
              const SizedBox(height: AppSpace.xs),
              AppButton(
                label: 'J’ai déjà un compte',
                variant: AppButtonVariant.ghost,
                onPressed: busy ? null : () => context.go(AppRoutes.login),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _etapeIdentite(bool busy) => Form(
    key: _forms[0],
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          label: 'Prénom',
          controller: _prenom,
          enabled: !busy,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.givenName],
          validator: (v) => Validators.required(v, field: 'Le prénom'),
        ),
        const SizedBox(height: AppSpace.md),
        AppTextField(
          label: 'Nom',
          controller: _nom,
          enabled: !busy,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.familyName],
          validator: (v) => Validators.required(v, field: 'Le nom'),
        ),
        const SizedBox(height: AppSpace.lg),
        _Libelle('Sexe', erreur: _erreurSexe),
        const SizedBox(height: AppSpace.xs),
        Row(
          children: [
            for (final s in Sexe.values) ...[
              if (s != Sexe.values.first) const SizedBox(width: AppSpace.sm),
              Expanded(
                child: _ChoixCarte(
                  label: s.label,
                  icon: s == Sexe.femme
                      ? Icons.face_3_outlined
                      : Icons.face_outlined,
                  selected: _sexe == s,
                  error: _erreurSexe != null,
                  onTap: busy
                      ? null
                      : () => setState(() {
                          _sexe = s;
                          _erreurSexe = null;
                        }),
                ),
              ),
            ],
          ],
        ),
      ],
    ),
  );

  Widget _etapeLieu(bool busy) {
    final regions = ref.watch(regionsProvider);
    final communes = _regionId == null
        ? null
        : ref.watch(communesProvider(_regionId!));
    final region = regions.asData?.value
        .where((r) => r.id == _regionId)
        .firstOrNull;
    final commune =
        communes?.asData?.value.where((c) => c.id == _communeId).firstOrNull ??
        (_detectee != null && _detectee!.id == _communeId ? _detectee : null);
    final enCours = _detection == _Detection.enCours;
    return Form(
      key: _forms[1],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CartePosition(
            etat: _detection,
            message: _detectionMessage,
            onDetecter: busy || enCours ? null : _detecter,
            onReglages: _reglagesProposes ? Geolocator.openAppSettings : null,
          ),
          const SizedBox(height: AppSpace.lg),
          ChoiceSheetField<Region>(
            label: 'Région',
            options: regions.asData?.value ?? const [],
            labelOf: (r) => r.nom,
            selected: region,
            enabled: !busy && !enCours,
            isLoading: regions.isLoading,
            errorText: regions.hasError
                ? failureMessage(regions.error!)
                : (_erreurTerritoire != null && _regionId == null
                      ? _erreurTerritoire
                      : null),
            onChanged: (r) => setState(() {
              _regionId = r.id;
              _communeId = null;
              _erreurTerritoire = null;
            }),
          ),
          const SizedBox(height: AppSpace.md),
          ChoiceSheetField<Commune>(
            label: 'Commune',
            placeholder: _regionId == null
                ? "Choisissez d'abord une région"
                : 'Choisir',
            enabled: !busy && _regionId != null && !enCours,
            options: communes?.asData?.value ?? const [],
            labelOf: (c) => c.nom,
            selected: commune,
            isLoading: communes?.isLoading ?? false,
            errorText: communes != null && communes.hasError
                ? failureMessage(communes.error!)
                : (_erreurTerritoire != null && _regionId != null
                      ? _erreurTerritoire
                      : null),
            onChanged: (c) => setState(() {
              _communeId = c.id;
              _erreurTerritoire = null;
            }),
          ),
        ],
      ),
    );
  }

  Widget _etapeAcces(bool busy) => Form(
    key: _forms[2],
    child: AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: 'Téléphone',
            controller: _tel,
            enabled: !busy,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.telephoneNumber],
            helper:
                'Votre code de vérification arrive sur WhatsApp (ou par SMS).',
            validator: Validators.phone,
          ),
          const SizedBox(height: AppSpace.md),
          AppTextField(
            label: 'E-mail (facultatif)',
            controller: _email,
            enabled: !busy,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            validator: Validators.emailOptional,
          ),
          const SizedBox(height: AppSpace.md),
          AppTextField(
            label: 'Mot de passe',
            controller: _pwd,
            obscure: true,
            enabled: !busy,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.newPassword],
            helper: '8 caractères au moins.',
            validator: Validators.password,
          ),
          const SizedBox(height: AppSpace.md),
          AppTextField(
            label: 'Confirmer le mot de passe',
            controller: _pwd2,
            obscure: true,
            enabled: !busy,
            textInputAction: TextInputAction.done,
            validator: (v) => Validators.confirmPassword(v, _pwd.text),
          ),
          const SizedBox(height: AppSpace.md),
          _Conditions(
            value: _conditions,
            erreur: _erreurConditions,
            onChanged: busy
                ? null
                : (v) => setState(() {
                    _conditions = v;
                    if (v) _erreurConditions = null;
                  }),
          ),
        ],
      ),
    ),
  );
}

enum _Detection { aProposer, enCours, trouvee, manuelle }

class _Libelle extends StatelessWidget {
  const _Libelle(this.texte, {this.erreur});
  final String texte;
  final String? erreur;
  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        Text(
          texte,
          style: text.labelMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        if (erreur != null) ...[
          const SizedBox(width: AppSpace.xs),
          Flexible(
            child: Text(
              erreur!,
              style: text.bodySmall?.copyWith(color: AppColors.error),
            ),
          ),
        ],
      ],
    );
  }
}

/// Grande carte de choix (48 dp et plus), état sélectionné annoncé aux lecteurs d'écran.
class _ChoixCarte extends StatelessWidget {
  const _ChoixCarte({
    required this.label,
    required this.icon,
    required this.selected,
    this.onTap,
    this.error = false,
  });
  final String label;
  final IconData icon;
  final bool selected;
  final bool error;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    excludeSemantics: true,
    child: Material(
      color: selected ? AppColors.greenSoft : AppColors.mist,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.field),
        side: selected || error
            ? BorderSide(
                color: selected ? AppColors.green : AppColors.error,
                width: 1.6,
              )
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.field),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
          child: Column(
            children: [
              Icon(
                icon,
                color: selected ? AppColors.green : AppColors.muted,
                size: AppIconSize.lg,
              ),
              const SizedBox(height: AppSpace.xs),
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: selected ? AppColors.green : AppColors.anthracite,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Proposition de détection de la commune : explique avant que le téléphone demande la permission.
class _CartePosition extends StatelessWidget {
  const _CartePosition({
    required this.etat,
    this.message,
    this.onDetecter,
    this.onReglages,
  });
  final _Detection etat;
  final String? message;
  final VoidCallback? onDetecter;
  final VoidCallback? onReglages;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    if (etat == _Detection.trouvee) {
      return InfoBanner(
        message:
            'Commune détectée : $message. Vous pouvez la modifier ci-dessous.',
        icon: AppIcons.location,
      );
    }
    return Container(
      padding: const EdgeInsets.all(AppSpace.md),
      decoration: BoxDecoration(
        color: AppColors.goldSoft,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(AppIcons.location, color: AppColors.goldDeep),
              const SizedBox(width: AppSpace.xs),
              Expanded(
                child: Text(
                  'Trouver ma commune',
                  style: text.titleSmall?.copyWith(color: AppColors.goldDeep),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.xs),
          Text(
            message ??
                'Votre position peut être utilisée une seule fois pour remplir votre région et votre commune. '
                    'Elle n’est pas conservée.',
            style: text.bodySmall?.copyWith(color: AppColors.anthracite),
          ),
          const SizedBox(height: AppSpace.sm),
          Wrap(
            spacing: AppSpace.xs,
            runSpacing: AppSpace.xs,
            children: [
              AppButton(
                label: etat == _Detection.manuelle
                    ? 'Réessayer'
                    : 'Utiliser ma position',
                icon: AppIcons.location,
                variant: AppButtonVariant.tonal,
                dense: true,
                expand: false,
                isLoading: etat == _Detection.enCours,
                onPressed: onDetecter,
              ),
              if (onReglages != null)
                AppButton(
                  label: 'Ouvrir les réglages',
                  variant: AppButtonVariant.ghost,
                  dense: true,
                  expand: false,
                  onPressed: onReglages,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Conditions extends StatelessWidget {
  const _Conditions({
    required this.value,
    required this.onChanged,
    this.erreur,
  });
  final bool value;
  final String? erreur;
  final ValueChanged<bool>? onChanged;
  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      checked: value,
      child: InkWell(
        onTap: onChanged == null ? null : () => onChanged!(!value),
        borderRadius: BorderRadius.circular(AppRadius.field),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: value,
                onChanged: onChanged == null
                    ? null
                    : (v) => onChanged!(v ?? false),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'J’accepte les conditions d’utilisation de MaliCompétences',
                        style: text.bodyMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        erreur ?? 'Vos données servent à faire connaître vos compétences ; vous gardez la main sur votre profil.',
                        style: text.bodySmall?.copyWith(
                          color: erreur != null
                              ? AppColors.error
                              : AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
