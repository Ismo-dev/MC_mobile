import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/errors/app_failure.dart';
import 'package:mlc_mobile/core/utils/snackbars.dart';
import 'package:mlc_mobile/core/utils/validators.dart';
import 'package:mlc_mobile/core/widgets/app_banner.dart';
import 'package:mlc_mobile/core/widgets/app_button.dart';
import 'package:mlc_mobile/core/widgets/app_card.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';
import 'package:mlc_mobile/core/widgets/app_text_field.dart';
import 'package:mlc_mobile/core/widgets/otp_field.dart';
import 'package:mlc_mobile/core/widgets/step_indicator.dart';
import 'package:mlc_mobile/features/agent/data/agent_repository.dart';
import 'package:mlc_mobile/features/agent/presentation/agent_providers.dart';
import 'package:mlc_mobile/features/auth/presentation/widgets/resend_code_button.dart';
import 'package:mlc_mobile/shared/widgets/region_commune_fields.dart';

/// Inscription assistée en trois temps : identité du citoyen, code de consentement qu'il dicte, confirmation.
/// [reprise] : inscription de la session dont le code n'a pas encore été saisi.
class InscriptionAssisteeScreen extends ConsumerStatefulWidget {
  const InscriptionAssisteeScreen({super.key, this.reprise});
  final InscriptionDuJour? reprise;

  @override
  ConsumerState<InscriptionAssisteeScreen> createState() =>
      _InscriptionAssisteeScreenState();
}

class _InscriptionAssisteeScreenState
    extends ConsumerState<InscriptionAssisteeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _prenom = TextEditingController();
  final _nom = TextEditingController();
  final _tel = TextEditingController();
  final _email = TextEditingController();
  final _code = TextEditingController();
  Sexe? _sexe;
  String? _regionId;
  String? _communeId;

  late InscriptionDuJour? _inscription = widget.reprise;
  bool _envoi = false;
  Object? _erreur;
  String? _erreurCode;

  int get _etape =>
      _inscription == null ? 0 : (_inscription!.enrolement.actif ? 2 : 1);

  @override
  void dispose() {
    for (final c in [_prenom, _nom, _tel, _email, _code]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _inscrire() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _envoi = true;
      _erreur = null;
    });
    try {
      final e = await ref
          .read(agentRepositoryProvider)
          .inscrire(
            InscriptionAssistee(
              telephone: _tel.text.replaceAll(RegExp(r'[\s\-.]'), ''),
              nom: _nom.text,
              prenom: _prenom.text,
              email: _email.text,
              sexe: _sexe,
              communeId: _communeId,
            ),
          );
      final inscription = InscriptionDuJour(
        nomComplet: '${_prenom.text.trim()} ${_nom.text.trim()}',
        enrolement: e,
        date: DateTime.now(),
      );
      retenirInscription(ref, inscription);
      if (mounted) setState(() => _inscription = inscription);
    } on AppFailure catch (e) {
      if (mounted) setState(() => _erreur = e);
    } finally {
      if (mounted) setState(() => _envoi = false);
    }
  }

  Future<void> _confirmer() async {
    FocusScope.of(context).unfocus();
    final code = _code.text.trim();
    if (code.length != 6) {
      setState(
        () => _erreurCode = 'Saisissez les 6 chiffres reçus par le citoyen.',
      );
      return;
    }
    setState(() {
      _envoi = true;
      _erreur = null;
      _erreurCode = null;
    });
    try {
      final e = await ref
          .read(agentRepositoryProvider)
          .confirmer(_inscription!.enrolement.utilisateurId, code);
      final maj = _inscription!.avec(e);
      retenirInscription(ref, maj);
      if (mounted) setState(() => _inscription = maj);
    } on AppFailure catch (e) {
      if (mounted) setState(() => _erreur = e);
    } finally {
      if (mounted) setState(() => _envoi = false);
    }
  }

  Future<bool> _renvoyer() async {
    try {
      final e = await ref
          .read(agentRepositoryProvider)
          .renvoyer(_inscription!.enrolement.utilisateurId);
      final maj = _inscription!.avec(e);
      retenirInscription(ref, maj);
      if (!mounted) return true;
      setState(() => _inscription = maj);
      showSuccess(
        context,
        'Nouveau code envoyé${e.codeEnvoyeA == null ? '' : ' au ${e.codeEnvoyeA}'}.',
      );
      return true;
    } on AppFailure catch (e) {
      if (mounted) showError(context, e.message);
      return false;
    }
  }

  void _nouvelle() {
    for (final c in [_prenom, _nom, _tel, _email, _code]) {
      c.clear();
    }
    setState(() {
      _inscription = null;
      _sexe = null;
      _regionId = null;
      _communeId = null;
      _erreur = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final (libelle, action, onAction, icone) = switch (_etape) {
      0 => (
        'Identité du citoyen',
        'Envoyer le code au citoyen',
        _inscrire,
        AppIcons.arrowRight,
      ),
      1 => (
        'Code de consentement',
        'Confirmer l’inscription',
        _confirmer,
        AppIcons.check,
      ),
      _ => (
        'Inscription terminée',
        'Inscrire une autre personne',
        _nouvelle,
        AppIcons.add,
      ),
    };
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: AppPage(
        title: 'Inscription assistée',
        subtitle: 'Avec le citoyen, sur le terrain',
        bottomBar: BottomActionBar(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_erreur != null) ...[
                FormErrorBanner(error: _erreur!),
                const SizedBox(height: AppSpace.sm),
              ],
              AppButton(
                label: action,
                icon: icone,
                isLoading: _envoi,
                onPressed: onAction,
              ),
              if (_etape == 2) ...[
                const SizedBox(height: AppSpace.xs),
                AppButton(
                  label: 'Retour à l’accueil',
                  variant: AppButtonVariant.ghost,
                  onPressed: () => context.pop(),
                ),
              ],
            ],
          ),
        ),
        slivers: [
          SliverBody(
            spacing: AppSpace.lg,
            children: [
              StepIndicator(current: _etape, total: 3, label: libelle),
              switch (_etape) {
                0 => _formulaire(),
                1 => _saisieCode(),
                _ => _termine(),
              },
            ],
          ),
        ],
      ),
    );
  }

  Widget _formulaire() {
    final text = Theme.of(context).textTheme;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: 'Prénom',
            controller: _prenom,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            validator: (v) => Validators.required(v, field: 'Le prénom'),
          ),
          const SizedBox(height: AppSpace.md),
          AppTextField(
            label: 'Nom',
            controller: _nom,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            validator: (v) => Validators.required(v, field: 'Le nom'),
          ),
          const SizedBox(height: AppSpace.md),
          AppTextField(
            label: 'Téléphone du citoyen',
            controller: _tel,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            helper:
                'Le code de consentement part sur ce numéro (WhatsApp ou SMS).',
            validator: Validators.phone,
          ),
          const SizedBox(height: AppSpace.md),
          AppTextField(
            label: 'E-mail (facultatif)',
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            validator: Validators.emailOptional,
          ),
          const SizedBox(height: AppSpace.lg),
          Text('Sexe (facultatif)', style: text.labelLarge),
          const SizedBox(height: AppSpace.xs),
          Wrap(
            spacing: AppSpace.xs,
            children: [
              for (final s in Sexe.values)
                ChoiceChip(
                  label: Text(s.label),
                  selected: _sexe == s,
                  onSelected: (on) => setState(() => _sexe = on ? s : null),
                ),
            ],
          ),
          const SizedBox(height: AppSpace.lg),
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
          const SizedBox(height: AppSpace.lg),
          const InfoBanner(
            tone: InfoTone.accent,
            icon: Icons.privacy_tip_outlined,
            message:
                'Expliquez au citoyen ce que fait MaliCompétences. Son compte ne sera actif '
                'qu’avec le code qu’il recevra : c’est la preuve de son accord.',
          ),
        ],
      ),
    );
  }

  Widget _saisieCode() {
    final text = Theme.of(context).textTheme;
    final e = _inscription!.enrolement;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          tone: AppCardTone.soft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_inscription!.nomComplet, style: text.titleMedium),
              const SizedBox(height: AppSpace.xxs),
              Text(
                e.codeEnvoyeA == null
                    ? 'Un code a été envoyé au citoyen.'
                    : 'Code envoyé au ${e.codeEnvoyeA}.',
                style: text.bodyMedium,
              ),
              if (e.message != null) ...[
                const SizedBox(height: AppSpace.xxs),
                Text(
                  e.message!,
                  style: text.bodySmall?.copyWith(color: AppColors.muted),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpace.lg),
        Text('Code dicté par le citoyen', style: text.labelLarge),
        const SizedBox(height: AppSpace.xs),
        OtpField(
          controller: _code,
          errorText: _erreurCode,
          autofocus: true,
          onCompleted: (_) => _confirmer(),
        ),
        const SizedBox(height: AppSpace.sm),
        Text(
          'Vérifiez que le numéro masqué est bien celui du citoyen. Ne saisissez jamais un code à sa place.',
          style: text.bodySmall?.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: AppSpace.sm),
        Align(
          alignment: Alignment.centerLeft,
          child: ResendCodeButton(
            onResend: _renvoyer,
            startCooldown: widget.reprise == null,
          ),
        ),
      ],
    );
  }

  Widget _termine() {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(Icons.verified_rounded, color: AppColors.green, size: 64),
        const SizedBox(height: AppSpace.md),
        Text(
          '${_inscription!.nomComplet} est inscrit',
          textAlign: TextAlign.center,
          style: text.headlineSmall,
        ),
        const SizedBox(height: AppSpace.xs),
        Text(
          _inscription!.enrolement.message ??
              'Son consentement est enregistré et son compte est actif. Pour choisir son mot de passe, '
                  'il utilise « Mot de passe oublié » avec son numéro.',
          textAlign: TextAlign.center,
          style: text.bodyMedium?.copyWith(color: AppColors.muted),
        ),
      ],
    );
  }
}
