import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/widgets/app_logo.dart';
import 'package:mlc_mobile/l10n/strings.dart';

/// Affiché pendant la lecture du jeton. Le routeur redirige dès que la session est connue.
/// Fond blanc, logo et nom au centre, fine barre de progression or en bas.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final still = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: AppColors.surface,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: still ? 1 : 0, end: 1),
                    duration: AppMotion.slow * 2,
                    curve: Curves.easeOutCubic,
                    builder: (_, t, c) => Opacity(
                      opacity: t,
                      child: Transform.translate(
                        offset: Offset(0, 12 * (1 - t)),
                        child: c,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const AppLogo(size: 84),
                        const SizedBox(height: AppSpace.lg),
                        Text(
                          S.appName,
                          style: text.headlineMedium?.copyWith(
                            color: AppColors.green,
                          ),
                        ),
                        const SizedBox(height: AppSpace.xxs),
                        Text(
                          'Le passeport de vos compétences',
                          style: text.bodyMedium?.copyWith(
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpace.xxl),
                child: SizedBox(
                  width: 96,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: const LinearProgressIndicator(
                      minHeight: 4,
                      color: AppColors.gold,
                      backgroundColor: AppColors.mist,
                    ),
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
