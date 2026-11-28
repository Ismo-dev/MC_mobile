import 'package:flutter/material.dart';
import 'package:mlc_mobile/core/widgets/status_badge.dart';

/// Tampon de statut (comme sur un passeport) : icône + libellé, couleur de la tonalité.
/// La couleur n'est jamais seule : le libellé dit toujours l'état.
class StampBadge extends StatelessWidget {
  const StampBadge({
    super.key,
    required this.label,
    required this.icon,
    this.tone = BadgeTone.neutral,
    this.large = false,
  });
  final String label;
  final IconData icon;
  final BadgeTone tone;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = badgeColors(tone);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: large ? 12 : 8,
          vertical: large ? 6 : 3,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: large ? 16 : 14, color: fg),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    (large
                            ? Theme.of(context).textTheme.labelMedium
                            : Theme.of(context).textTheme.labelSmall)
                        ?.copyWith(
                          color: fg,
                          fontWeight: FontWeight.w700,
                          letterSpacing: .2,
                        ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
