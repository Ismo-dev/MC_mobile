import 'package:flutter/material.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_theme.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/widgets/bogolan_pattern.dart';

/// Couverture vert profond avec motif bogolan en filigrane et filet or : la « couverture du passeport ».
/// À réserver aux écrans d'entrée (accueil, passeport, connexion).
class HeroHeader extends StatelessWidget {
  const HeroHeader({
    super.key,
    required this.child,
    this.padding,
    this.rounded = true,
    this.minHeight = 0,
  });
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final bool rounded;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final radius = rounded
        ? const BorderRadius.vertical(
            bottom: Radius.circular(AppRadius.sheet + 4),
          )
        : BorderRadius.zero;
    return ClipRRect(
      borderRadius: radius,
      child: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppGradients.cover),
        child: Stack(
          children: [
            Positioned.fill(
              child: BogolanPattern(color: Colors.white.withValues(alpha: .06)),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(height: 3, color: AppColors.gold),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: minHeight),
              child: Padding(
                padding:
                    padding ??
                    EdgeInsets.fromLTRB(
                      AppSpace.gutter,
                      MediaQuery.paddingOf(context).top + AppSpace.md,
                      AppSpace.gutter,
                      AppSpace.lg + 3,
                    ),
                child: DefaultTextStyle.merge(
                  style: const TextStyle(color: Colors.white),
                  child: child,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
