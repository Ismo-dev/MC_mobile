import 'package:flutter/material.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';

/// Un fait d'une fiche : libellé gris au-dessus, valeur en gras.
class Fact {
  const Fact(this.label, this.value, {this.icon});
  final String label;
  final String value;
  final IconData? icon;
}

/// Fiche de faits sur fond gris clair, en deux colonnes (dates, lieu, type...).
class FactsCard extends StatelessWidget {
  const FactsCard({super.key, required this.facts});
  final List<Fact> facts;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    Widget cell(Fact f) => Semantics(
      label: '${f.label} : ${f.value}',
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (f.icon != null) ...[
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(f.icon, size: 18, color: AppColors.muted),
            ),
            const SizedBox(width: AppSpace.xs),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  f.label,
                  style: text.labelSmall?.copyWith(color: AppColors.muted),
                ),
                const SizedBox(height: 2),
                Text(
                  f.value,
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    final rows = <Widget>[];
    for (var i = 0; i < facts.length; i += 2) {
      if (i > 0) rows.add(const SizedBox(height: AppSpace.md));
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: cell(facts[i])),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: i + 1 < facts.length
                  ? cell(facts[i + 1])
                  : const SizedBox(),
            ),
          ],
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.all(AppSpace.md),
      decoration: BoxDecoration(
        color: AppColors.mist,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(children: rows),
    );
  }
}

/// Menu « ⋯ » d'en-tête avec une seule action destructrice (supprimer...).
class MenuSuppression extends StatelessWidget {
  const MenuSuppression({
    super.key,
    required this.label,
    required this.onSelected,
    this.enabled = true,
  });
  final String label;
  final VoidCallback onSelected;
  final bool enabled;
  @override
  Widget build(BuildContext context) => PopupMenuButton<int>(
    tooltip: 'Plus d’actions',
    enabled: enabled,
    style: IconButton.styleFrom(
      backgroundColor: AppColors.mist,
      fixedSize: const Size(44, 44),
    ),
    icon: const Icon(Icons.more_horiz_rounded, size: 20),
    onSelected: (_) => onSelected(),
    itemBuilder: (_) => [
      PopupMenuItem(
        value: 0,
        child: Row(
          children: [
            const Icon(
              Icons.delete_outline_rounded,
              color: AppColors.error,
              size: 20,
            ),
            const SizedBox(width: AppSpace.sm),
            Text(label, style: const TextStyle(color: AppColors.error)),
          ],
        ),
      ),
    ],
  );
}
