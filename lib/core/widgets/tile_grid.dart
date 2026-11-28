import 'package:flutter/material.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';

/// Grille de tuiles : le nombre de colonnes suit la largeur disponible ([minTileWidth]) et
/// toutes les tuiles d'une même rangée ont la même hauteur.
class TileGrid extends StatelessWidget {
  const TileGrid({
    super.key,
    required this.children,
    this.minTileWidth = 150,
    this.maxColumns = 4,
    this.spacing = AppSpace.sm,
  });
  final List<Widget> children;
  final double minTileWidth;
  final int maxColumns;
  final double spacing;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final colonnes = ((c.maxWidth + spacing) ~/ (minTileWidth + spacing))
          .clamp(1, maxColumns);
      final rangees = <Widget>[];
      for (var i = 0; i < children.length; i += colonnes) {
        final ligne = <Widget>[];
        for (var j = 0; j < colonnes; j++) {
          if (j > 0) ligne.add(SizedBox(width: spacing));
          ligne.add(
            Expanded(
              child: i + j < children.length
                  ? children[i + j]
                  : const SizedBox.shrink(),
            ),
          );
        }
        if (rangees.isNotEmpty) rangees.add(SizedBox(height: spacing));
        rangees.add(
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: ligne,
            ),
          ),
        );
      }
      return Column(children: rangees);
    },
  );
}
