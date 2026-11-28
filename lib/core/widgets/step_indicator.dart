import 'package:flutter/material.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';

/// Progression d'un formulaire en étapes : segments (faits et en cours = vert) + « Étape 2 sur 3 ».
/// [showText] = false quand l'étape est déjà écrite ailleurs (sur-titre de l'écran).
class StepIndicator extends StatelessWidget {
  const StepIndicator({
    super.key,
    required this.current,
    required this.total,
    this.label,
    this.showText = true,
  });
  final bool showText;
  final int current; // 0-based
  final int total;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      label:
          'Étape ${current + 1} sur $total${label == null ? '' : ' : $label'}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (var i = 0; i < total; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: AnimatedContainer(
                    duration: AppMotion.base,
                    curve: AppMotion.enter,
                    height: 4,
                    decoration: BoxDecoration(
                      color: i <= current ? AppColors.green : AppColors.mist,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (showText) ...[
            const SizedBox(height: AppSpace.xs),
            Text(
              'Étape ${current + 1} sur $total${label == null ? '' : ' · $label'}',
              style: text.labelMedium?.copyWith(color: AppColors.muted),
            ),
          ],
        ],
      ),
    );
  }
}
