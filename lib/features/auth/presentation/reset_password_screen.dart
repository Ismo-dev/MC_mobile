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
import 'package:mlc_mobile/core/widgets/app_text_field.dart';
import 'package:mlc_mobile/core/widgets/otp_field.dart';
import 'package:mlc_mobile/features/auth/presentation/password_reset_providers.dart';
import 'package:mlc_mobile/features/auth/presentation/widgets/auth_layout.dart';

class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key, this.identifiant});

  /// Identifiant saisi à l'écran précédent (peut être vide si l'utilisateur a déjà un code).
  final String? identifiant;

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _id = TextEditingController(text: widget.identifiant ?? '');
  final _code = TextEditingController();
  final _pwd = TextEditingController();
  final _pwd2 = TextEditingController();
  String? _erreurCode;

  @override
  void dispose() {
    for (final c in [_id, _code, _pwd, _pwd2]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final codeOk = _code.text.trim().length == 6;
    setState(
      () => _erreurCode = codeOk ? null : 'Saisissez les 6 chiffres reçus.',
    );
    if (!_formKey.currentState!.validate() || !codeOk) return;
    final ok = await ref
        .read(passwordResetControllerProvider.notifier)
        .reset(
          identifiant: _id.text.trim(),
          code: _code.text.trim(),
          newPassword: _pwd.text,
        );
    if (!ok || !mounted) return;
    showSuccess(context, 'Mot de passe modifié. Connectez-vous.');
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(passwordResetControllerProvider);
    final busy = state.isLoading;
    final text = Theme.of(context).textTheme;
    return AuthLayout(
      compact: true,
      title: 'Nouveau mot de passe',
      subtitle:
          'Saisissez le code reçu, puis choisissez votre nouveau mot de passe.',
      onBack: busy
          ? null
          : () =>
                context.canPop() ? context.pop() : context.go(AppRoutes.login),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              label: 'Téléphone ou e-mail',
              controller: _id,
              enabled: !busy,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: (v) => Validators.required(v, field: "L'identifiant"),
            ),
            const SizedBox(height: AppSpace.lg),
            Text('Code reçu', style: text.labelLarge),
            const SizedBox(height: AppSpace.xs),
            OtpField(
              controller: _code,
              errorText: _erreurCode,
              autofocus: false,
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
              onSubmitted: (_) => _submit(),
              validator: (v) => Validators.confirmPassword(v, _pwd.text),
            ),
            if (state.hasError) ...[
              const SizedBox(height: AppSpace.md),
              FormErrorBanner(error: state.error!),
            ],
            const SizedBox(height: AppSpace.lg),
            AppButton(
              label: 'Changer le mot de passe',
              onPressed: _submit,
              isLoading: busy,
            ),
            const SizedBox(height: AppSpace.xs),
            Text(
              "Pas reçu de code ? Revenez en arrière pour en demander un nouveau.",
              textAlign: TextAlign.center,
              style: text.bodySmall?.copyWith(color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
