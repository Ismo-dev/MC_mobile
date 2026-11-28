import 'package:flutter/material.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_theme.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';

/// primary = action principale (une par écran) · secondary = contour · tonal = fond vert pâle ·
/// ghost = texte seul · danger = action destructrice.
enum AppButtonVariant { primary, secondary, tonal, ghost, danger }

/// États : normal, désactivé (onPressed == null), chargement ([isLoading]).
/// [expand] = toute la largeur (par défaut) ; sinon largeur du contenu.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.expand = true,
    this.dense = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool expand;
  final bool dense;

  /// Une flèche « suivant » se lit après le libellé ; les autres icônes le précèdent.
  bool get _iconeApres => icon == AppIcons.arrowRight;

  @override
  Widget build(BuildContext context) {
    final action = isLoading ? null : onPressed;
    final (bg, fg, side) = switch (variant) {
      AppButtonVariant.primary => (
        AppColors.green,
        Colors.white,
        BorderSide.none,
      ),
      AppButtonVariant.secondary => (
        AppColors.card,
        AppColors.anthracite,
        const BorderSide(color: AppColors.border, width: 1.2),
      ),
      AppButtonVariant.tonal => (
        AppColors.greenSoft,
        AppColors.green,
        BorderSide.none,
      ),
      AppButtonVariant.ghost => (
        Colors.transparent,
        AppColors.green,
        BorderSide.none,
      ),
      AppButtonVariant.danger => (
        AppColors.errorSoft,
        AppColors.error,
        BorderSide.none,
      ),
    };
    final height = dense ? 44.0 : 54.0;
    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(
        Size(expand ? double.infinity : 0, height),
      ),
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: dense ? AppSpace.sm : AppSpace.md),
      ),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(dense ? 12 : AppRadius.button),
        ),
      ),
      elevation: const WidgetStatePropertyAll(0),
      side: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.disabled) && side != BorderSide.none
            ? const BorderSide(color: AppColors.border, width: 1.2)
            : side,
      ),
      backgroundColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.disabled) && !isLoading) {
          return bg == Colors.transparent ? Colors.transparent : AppColors.mist;
        }
        return bg;
      }),
      foregroundColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.disabled) && !isLoading
            ? AppColors.muted
            : fg,
      ),
      overlayColor: WidgetStatePropertyAll(fg.withValues(alpha: .10)),
      textStyle: WidgetStatePropertyAll(Theme.of(context).textTheme.labelLarge),
    );
    final child = AnimatedSwitcher(
      duration: AppMotion.fast,
      child: isLoading
          ? SizedBox(
              key: const ValueKey('l'),
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.4, color: fg),
            )
          : Row(
              key: const ValueKey('c'),
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null && !_iconeApres) ...[
                  Icon(icon, size: AppIconSize.sm + 2),
                  const SizedBox(width: AppSpace.xs),
                ],
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
                if (icon != null && _iconeApres) ...[
                  const SizedBox(width: AppSpace.xs),
                  Icon(icon, size: AppIconSize.sm + 2),
                ],
              ],
            ),
    );
    return Semantics(
      button: true,
      enabled: action != null,
      label: isLoading ? '$label, en cours' : null,
      child: TextButton(onPressed: action, style: style, child: child),
    );
  }
}
