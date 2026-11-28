import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/widgets/app_logo.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';
import 'package:mlc_mobile/core/widgets/reveal.dart';

/// Gabarit des écrans d'accès, sur fond blanc : marque (ou bouton retour), grand titre,
/// phrase d'accroche, puis le formulaire. [footer] reste collé en bas de l'écran.
/// [compact] = titre plus petit pour les étapes secondaires (code, mot de passe).
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.compact = false,
    this.onBack,
    this.footer,
    this.eyebrow,
    this.header,
  });

  /// Élément placé sous la barre du haut (ex. progression des étapes).
  final Widget? header;

  final String title;
  final String subtitle;
  final Widget child;
  final bool compact;
  final VoidCallback? onBack;
  final Widget? footer;

  /// Petit texte doré au-dessus du titre (ex. « Étape 2 sur 3 »).
  final String? eyebrow;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: AppColors.surface,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, c) => SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: c.maxHeight),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpace.gutter + 4,
                        AppSpace.sm,
                        AppSpace.gutter + 4,
                        AppSpace.md,
                      ),
                      child: IntrinsicHeight(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SizedBox(
                              height: 48,
                              child: Row(
                                children: [
                                  if (onBack != null)
                                    RoundBackButton(onPressed: onBack)
                                  else
                                    const _Marque(),
                                ],
                              ),
                            ),
                            if (header != null) ...[
                              const SizedBox(height: AppSpace.md),
                              header!,
                            ],
                            SizedBox(
                              height: compact ? AppSpace.xl : AppSpace.xxl,
                            ),
                            if (eyebrow != null) ...[
                              Text(
                                eyebrow!.toUpperCase(),
                                style: text.labelSmall?.copyWith(
                                  color: AppColors.goldDeep,
                                  letterSpacing: 1.2,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: AppSpace.xs),
                            ],
                            Reveal(
                              child: Semantics(
                                header: true,
                                child: Text(
                                  title,
                                  style: compact
                                      ? text.headlineMedium
                                      : text.displaySmall,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpace.xs),
                            Reveal(
                              index: 1,
                              child: Text(
                                subtitle,
                                style: text.bodyLarge?.copyWith(
                                  color: AppColors.muted,
                                ),
                              ),
                            ),
                            SizedBox(
                              height: compact ? AppSpace.lg : AppSpace.xl,
                            ),
                            Reveal(index: 2, child: child),
                            if (footer != null) ...[
                              const Spacer(),
                              const SizedBox(height: AppSpace.lg),
                              footer!,
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Logo et nom de l'application, en haut des écrans d'accès.
class _Marque extends StatelessWidget {
  const _Marque();
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const AppLogo(size: 34),
      const SizedBox(width: AppSpace.xs),
      Text.rich(
        TextSpan(
          children: const [
            TextSpan(text: 'Mali'),
            TextSpan(
              text: 'Compétences',
              style: TextStyle(color: AppColors.goldDeep),
            ),
          ],
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(color: AppColors.green, fontWeight: FontWeight.w700),
        ),
      ),
    ],
  );
}
