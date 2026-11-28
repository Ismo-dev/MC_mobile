import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/app/theme/app_typography.dart';

/// Anneau de progression (ex. complétude du profil) avec le pourcentage au centre.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    this.size = 64,
    this.onDark = false,
    this.label,
  });
  final double value; // 0..1
  final double size;
  final bool onDark;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final v = value.clamp(0.0, 1.0);
    final pct = '${(v * 100).round()} %';
    return Semantics(
      label: '${label ?? 'Progression'} : $pct',
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: v),
        duration: (MediaQuery.maybeOf(context)?.disableAnimations ?? false)
            ? Duration.zero
            : AppMotion.slow * 2,
        curve: AppMotion.enter,
        builder: (context, t, _) => SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _Ring(
              t,
              onDark ? Colors.white.withValues(alpha: .18) : AppColors.border,
              AppColors.gold,
            ),
            child: Center(
              child: Text(
                pct,
                style: TextStyle(
                  fontFamily: AppFonts.display,
                  fontWeight: FontWeight.w600,
                  fontSize: size * .24,
                  color: onDark ? Colors.white : AppColors.anthracite,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Ring extends CustomPainter {
  _Ring(this.value, this.track, this.color);
  final double value;
  final Color track;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * .09;
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      rect.deflate(stroke / 2),
      0,
      math.pi * 2,
      false,
      paint..color = track,
    );
    canvas.drawArc(
      rect.deflate(stroke / 2),
      -math.pi / 2,
      math.pi * 2 * value,
      false,
      paint..color = color,
    );
  }

  @override
  bool shouldRepaint(_Ring old) =>
      old.value != value || old.color != color || old.track != track;
}
