import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/app/router/routes.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/utils/snackbars.dart';
import 'package:mlc_mobile/core/utils/validators.dart';
import 'package:mlc_mobile/core/widgets/app_banner.dart';
import 'package:mlc_mobile/core/widgets/app_button.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/app_text_field.dart';
import 'package:mlc_mobile/core/widgets/otp_field.dart';
import 'package:mlc_mobile/features/auth/presentation/auth_providers.dart';
import 'package:mlc_mobile/features/auth/presentation/widgets/auth_layout.dart';

/// « Activer mon compte » : compte créé pour la personne par un agent, une organisation ou un import.
/// Le code reçu vaut consentement ; la personne choisit son mot de passe et sa session s'ouvre.
class ActivationScreen extends ConsumerStatefulWidget {
  const ActivationScreen({super.key});
  @override
  ConsumerState<ActivationScreen> createState() => _ActivationScreenState();
}

class _ActivationScreenState extends ConsumerState<ActivationScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _tel = TextEditingController(
    text: ref.read(verificationProvider)?.identifiant ?? '',
  );
  final _code = TextEditingController();
  final _pwd = TextEditingController();
  final _pwd2 = TextEditingController();
  String? _erreurCode;

  @override
  void dispose() {
    for (final c in [_tel, _code, _pwd, _pwd2]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _activer() async {
    FocusScope.of(context).unfocus();
    final codeOk = _code.text.trim().length == 6;
    setState(
      () => _erreurCode = codeOk ? null : 'Saisissez les 6 chiffres reçus.',
    );
    if (!_formKey.currentState!.validate() || !codeOk) return;
    final ok = await ref
        .read(authControllerProvider.notifier)
        .activer(
          identifiant: _tel.text.replaceAll(RegExp(r'[\s\-.]'), ''),
          code: _code.text.trim(),
          motDePasse: _pwd.text,
        );
    if (ok && mounted) {
      showSuccess(context, 'Compte activé. Bienvenue sur MaliCompétences !');
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final busy = auth.isLoading;
    final depuisInscription =
        ref.watch(verificationProvider)?.activation ?? false;
    final text = Theme.of(context).textTheme;
    return AuthLayout(
      compact: true,
      title: 'Activer mon compte',
      subtitle: 'Un compte a été créé pour vous. Confirmez avec le code reçu, puis choisissez votre mot de passe.',
      onBack: busy
          ? null
          : () =>
                context.canPop() ? context.pop() : context.go(AppRoutes.login),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (depuisInscription) ...[
              const InfoBanner(
                tone: InfoTone.accent,
                icon: AppIcons.validations,
                message:
                    'Ce numéro avait déjà un compte, créé par un agent ou une organisation. '
                    'Vos compétences certifiées sont conservées.',
              ),
              const SizedBox(height: AppSpace.lg),
            ],
            AppTextField(
              label: 'Numéro de téléphone',
              controller: _tel,
              enabled: !busy && !depuisInscription,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.telephoneNumber],
              validator: Validators.phone,
            ),
            const SizedBox(height: AppSpace.lg),
            Text('Code reçu (WhatsApp ou SMS)', style: text.labelLarge),
            const SizedBox(height: AppSpace.xs),
            OtpField(
              controller: _code,
              errorText: _erreurCode,
              autofocus: depuisInscription,
            ),
            const SizedBox(height: AppSpace.xs),
            Text(
              'Pas reçu ? Demandez à l’agent ou à l’organisation qui vous a inscrit de renvoyer le code.',
              style: text.bodySmall?.copyWith(color: AppColors.muted),
            ),
            const SizedBox(height: AppSpace.lg),
            AppTextField(
              label: 'Nouveau mot de passe',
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
              onSubmitted: (_) => _activer(),
              validator: (v) => Validators.confirmPassword(v, _pwd.text),
            ),
            if (auth.hasError) ...[
              const SizedBox(height: AppSpace.md),
              FormErrorBanner(error: auth.error!),
            ],
            const SizedBox(height: AppSpace.lg),
            AppButton(
              label: 'Activer mon compte',
              onPressed: _activer,
              isLoading: busy,
              icon: AppIcons.check,
            ),
          ],
        ),
      ),
    );
  }
}
