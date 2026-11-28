import 'package:flutter/material.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';

/// Apparition douce (fondu + léger glissement vers le haut), décalée selon [index] dans une liste.
/// Désactivée quand le téléphone demande de réduire les animations.
class Reveal extends StatelessWidget {
  const Reveal({
    super.key,
    required this.child,
    this.index = 0,
    this.offset = 12,
  });
  final Widget child;
  final int index;
  final double offset;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) return child;
    final delay = AppMotion.stagger(index);
    final total = AppMotion.slow + delay;
    final start = delay.inMilliseconds / total.inMilliseconds;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      curve: Interval(start, 1, curve: AppMotion.enter),
      builder: (context, t, c) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, offset * (1 - t)),
          child: c,
        ),
      ),
      child: child,
    );
  }
}
