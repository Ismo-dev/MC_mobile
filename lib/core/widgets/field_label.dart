import 'package:flutter/material.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_theme.dart';

/// Libellé placé au-dessus d'un champ (même style pour tous les champs du formulaire).
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key, this.enabled = true});
  final String text;
  final bool enabled;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 2, bottom: 8),
    child: Text(
      text,
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
        fontWeight: FontWeight.w700,
        color: enabled ? AppColors.anthracite : AppColors.muted,
      ),
    ),
  );
}

/// Fond d'un champ « à choisir » (liste, date) : gris clair, sans contour, rouge en cas d'erreur.
BoxDecoration fieldBoxDecoration({bool error = false}) => BoxDecoration(
  color: AppColors.mist,
  borderRadius: BorderRadius.circular(AppRadius.field),
  border: error ? Border.all(color: AppColors.error, width: 1.4) : null,
);
