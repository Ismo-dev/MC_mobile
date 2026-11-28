import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/app/router/routes.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/utils/snackbars.dart';
import 'package:mlc_mobile/core/utils/validators.dart';
import 'package:mlc_mobile/core/widgets/app_banner.dart';
import 'package:mlc_mobile/core/widgets/app_button.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/app_text_field.dart';
import 'package:mlc_mobile/features/auth/presentation/password_reset_providers.dart';
import 'package:mlc_mobile/features/auth/presentation/widgets/auth_layout.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _id = TextEditingController();

  @override
  void dispose() {
    _id.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref
        .read(passwordResetControllerProvider.notifier)
        .requestCode(_id.text.trim());
    if (!ok || !mounted) return;
    showSuccess(context, "Si ce compte existe, un code vient d'être envoyé.");
    context.push(AppRoutes.resetPassword, extra: _id.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(passwordResetControllerProvider);
    final busy = state.isLoading;
    return AuthLayout(
      compact: true,
      title: 'Mot de passe oublié',
      subtitle: 'Indiquez votre téléphone ou votre e-mail : nous vous envoyons un code pour en choisir un nouveau.',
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
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.username],
              onSubmitted: (_) => _submit(),
              validator: (v) => Validators.required(v, field: "L'identifiant"),
            ),
            if (state.hasError) ...[
              const SizedBox(height: AppSpace.md),
              FormErrorBanner(error: state.error!),
            ],
            const SizedBox(height: AppSpace.lg),
            AppButton(
              label: 'Recevoir le code',
              onPressed: _submit,
              isLoading: busy,
              icon: AppIcons.arrowRight,
            ),
            const SizedBox(height: AppSpace.xs),
            AppButton(
              label: "J'ai déjà un code",
              variant: AppButtonVariant.ghost,
              onPressed: busy
                  ? null
                  : () => context.push(
                      AppRoutes.resetPassword,
                      extra: _id.text.trim(),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
