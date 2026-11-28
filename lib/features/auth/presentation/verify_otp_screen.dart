import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/app/router/routes.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/errors/app_failure.dart';
import 'package:mlc_mobile/core/utils/snackbars.dart';
import 'package:mlc_mobile/core/widgets/app_banner.dart';
import 'package:mlc_mobile/core/widgets/app_button.dart';
import 'package:mlc_mobile/core/widgets/otp_field.dart';
import 'package:mlc_mobile/features/auth/domain/auth_repository.dart';
import 'package:mlc_mobile/features/auth/presentation/auth_providers.dart';
import 'package:mlc_mobile/features/auth/presentation/widgets/auth_layout.dart';
import 'package:mlc_mobile/features/auth/presentation/widgets/resend_code_button.dart';

/// Saisie du code à 6 chiffres reçu par WhatsApp (ou SMS) ou par e-mail ; le bon code ouvre le compte.
class VerifyOtpScreen extends ConsumerStatefulWidget {
  const VerifyOtpScreen({super.key});
  @override
  ConsumerState<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends ConsumerState<VerifyOtpScreen> {
  final _code = TextEditingController();
  CanalVerification? _canal;
  String? _erreurCode;
  String? _info;

  @override
  void initState() {
    super.initState();
    final ctx = ref.read(verificationProvider);
    if (ctx == null) return;
    _canal = ctx.canaux.first;
    if (!ctx.codeDejaEnvoye) {
      // Arrivée depuis la connexion : les codes précédents ont pu expirer, on en demande un nouveau.
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _renvoyer(silencieux: true),
      );
    }
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<bool> _renvoyer({bool silencieux = false}) async {
    final ctx = ref.read(verificationProvider);
    final canal = _canal;
    if (ctx == null || canal == null) return false;
    try {
      await ref
          .read(authRepositoryProvider)
          .resendOtp(identifiant: ctx.identifiant, canal: canal);
      if (mounted && !silencieux) {
        setState(() => _info = 'Un nouveau code vient d’être envoyé.');
      }
      return true;
    } on AppFailure catch (e) {
      // Depuis la connexion, l'envoi automatique reste discret ; sur demande, l'erreur s'affiche.
      if (mounted && !silencieux) setState(() => _erreurCode = e.message);
      return false;
    }
  }

  Future<void> _valider() async {
    final ctx = ref.read(verificationProvider);
    final canal = _canal;
    final code = _code.text.trim();
    if (ctx == null || canal == null) return;
    if (code.length != 6) {
      setState(() => _erreurCode = 'Le code contient 6 chiffres.');
      return;
    }
    setState(() => _erreurCode = null);
    final ok = await ref
        .read(authControllerProvider.notifier)
        .verifyOtp(identifiant: ctx.identifiant, canal: canal, code: code);
    if (ok && mounted) showSuccess(context, 'Compte vérifié. Bienvenue !');
    // Succès : la session est ouverte, le routeur redirige vers l'accueil.
  }

  @override
  Widget build(BuildContext context) {
    final ctx = ref.watch(verificationProvider);
    if (ctx == null || _canal == null) {
      // Pas d'inscription ni de connexion en cours (lien direct, application relancée).
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go(AppRoutes.login);
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final auth = ref.watch(authControllerProvider);
    final busy = auth.isLoading;
    final canal = _canal!;
    final text = Theme.of(context).textTheme;
    final email = canal == CanalVerification.email;
    return AuthLayout(
      compact: true,
      title: 'Vérifiez votre compte',
      subtitle: email
          ? 'Nous avons envoyé un code à 6 chiffres à votre adresse e-mail.'
          : 'Nous avons envoyé un code à 6 chiffres sur WhatsApp au ${_masquer(ctx.identifiant)} (ou par SMS).',
      onBack: busy ? null : () => context.go(AppRoutes.login),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (ctx.canaux.length > 1) ...[
            SegmentedButton<CanalVerification>(
              segments: [
                for (final c in ctx.canaux)
                  ButtonSegment(value: c, label: Text(c.libelle)),
              ],
              selected: {canal},
              onSelectionChanged: busy
                  ? null
                  : (s) => setState(() {
                      _canal = s.first;
                      _code.clear();
                      _info = null;
                      _erreurCode = null;
                    }),
            ),
            const SizedBox(height: AppSpace.xs),
            Text(
              'Un seul des deux contacts suffit pour ouvrir votre compte.',
              style: text.bodySmall?.copyWith(color: AppColors.muted),
            ),
            const SizedBox(height: AppSpace.lg),
          ],
          Text('Code reçu', style: text.labelLarge),
          const SizedBox(height: AppSpace.xs),
          OtpField(
            controller: _code,
            errorText: _erreurCode,
            onCompleted: (_) => _valider(),
          ),
          const SizedBox(height: AppSpace.sm),
          Align(
            alignment: Alignment.centerLeft,
            child: ResendCodeButton(
              key: ValueKey(canal),
              onResend: _renvoyer,
              startCooldown: ctx.codeDejaEnvoye,
            ),
          ),
          if (_info != null) ...[
            const SizedBox(height: AppSpace.xs),
            InfoBanner(message: _info!),
          ],
          if (auth.hasError) ...[
            const SizedBox(height: AppSpace.sm),
            FormErrorBanner(error: auth.error!),
          ],
          const SizedBox(height: AppSpace.lg),
          AppButton(
            label: 'Valider le code',
            onPressed: _valider,
            isLoading: busy,
          ),
        ],
      ),
    );
  }
}

/// « 76 •• •• 12 » : le numéro n'est affiché qu'en partie.
String _masquer(String tel) {
  final d = tel.replaceAll(RegExp(r'\D'), '');
  if (d.length < 4) return tel;
  return '${d.substring(0, 2)} •• •• ${d.substring(d.length - 2)}';
}
