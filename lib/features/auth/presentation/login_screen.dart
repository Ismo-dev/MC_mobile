import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/app/router/routes.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_theme.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/utils/validators.dart';
import 'package:mlc_mobile/core/widgets/app_banner.dart';
import 'package:mlc_mobile/core/widgets/app_button.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/app_text_field.dart';
import 'package:mlc_mobile/features/auth/presentation/auth_providers.dart';
import 'package:mlc_mobile/features/auth/presentation/widgets/auth_layout.dart';
import 'package:mlc_mobile/l10n/strings.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _id = TextEditingController();
  final _pwd = TextEditingController();

  @override
  void dispose() {
    _id.dispose();
    _pwd.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    // La navigation est faite par le routeur dès que la session passe à "authenticated".
    final ok = await ref
        .read(authControllerProvider.notifier)
        .login(_id.text.trim(), _pwd.text);
    // Compte pas encore vérifié : on ouvre l'écran du code au lieu d'afficher une erreur.
    if (!ok && mounted && ref.read(verificationProvider) != null) {
      context.go(AppRoutes.verify);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final busy = auth.isLoading;
    final text = Theme.of(context).textTheme;
    return AuthLayout(
      title: 'Bon retour',
      subtitle: 'Connectez-vous pour retrouver votre passeport de compétences.',
      footer: _CarteActivation(
        onTap: busy ? null : () => context.push(AppRoutes.activation),
      ),
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: 'Téléphone ou e-mail',
                hint: 'Ex. 70 00 00 00',
                controller: _id,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [
                  AutofillHints.username,
                  AutofillHints.telephoneNumber,
                ],
                enabled: !busy,
                validator: (v) =>
                    Validators.required(v, field: "L'identifiant"),
              ),
              const SizedBox(height: AppSpace.md),
              AppTextField(
                label: 'Mot de passe',
                hint: 'Votre mot de passe',
                controller: _pwd,
                obscure: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                enabled: !busy,
                onSubmitted: (_) => _submit(),
                validator: (v) =>
                    Validators.required(v, field: 'Le mot de passe'),
              ),
              const SizedBox(height: AppSpace.xxs),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: busy
                      ? null
                      : () => context.push(AppRoutes.forgotPassword),
                  child: const Text('Mot de passe oublié ?'),
                ),
              ),
              if (auth.hasError) ...[
                FormErrorBanner(error: auth.error!),
                const SizedBox(height: AppSpace.md),
              ],
              const SizedBox(height: AppSpace.xs),
              AppButton(label: S.login, onPressed: _submit, isLoading: busy),
              const SizedBox(height: AppSpace.md),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Pas encore de passeport ?',
                    style: text.bodyMedium?.copyWith(color: AppColors.muted),
                  ),
                  TextButton(
                    onPressed: busy
                        ? null
                        : () => context.push(AppRoutes.register),
                    child: const Text('Créer mon compte'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Encart pour les comptes créés par un agent ou une organisation : à activer avec le code reçu.
class _CarteActivation extends StatelessWidget {
  const _CarteActivation({required this.onTap});
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Material(
      color: AppColors.mist,
      borderRadius: BorderRadius.circular(AppRadius.card - 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.card - 4),
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.md),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: AppColors.goldSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  AppIcons.key,
                  color: AppColors.goldDeep,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Un compte a été créé pour vous ?',
                      style: text.titleSmall,
                    ),
                    Text(
                      'Activez-le avec le code reçu par SMS.',
                      style: text.bodySmall?.copyWith(color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              const Icon(AppIcons.chevron, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}
