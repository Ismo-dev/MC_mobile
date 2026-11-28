import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'app_typography.dart';

/// Rayons par hiérarchie (pas un seul rayon partout) :
/// 14 = champs et boutons · 20 = cartes · 8 = badges · 28 = feuilles modales.
class AppRadius {
  const AppRadius._();
  static const double field = 14;
  static const double button = 14;
  static const double card = 20;
  static const double badge = 8;
  static const double sheet = 28;
}

class AppTheme {
  const AppTheme._();

  static ThemeData light() {
    const scheme = ColorScheme.light(
      primary: AppColors.green,
      onPrimary: Colors.white,
      secondary: AppColors.gold,
      onSecondary: AppColors.anthracite,
      surface: AppColors.surface,
      onSurface: AppColors.anthracite,
      error: AppColors.error,
      onError: Colors.white,
      outline: AppColors.border,
    );
    final text = AppTypography.textTheme().apply(
      bodyColor: AppColors.anthracite,
      displayColor: AppColors.anthracite,
    );
    final fieldRadius = BorderRadius.circular(AppRadius.field);
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: fieldRadius,
      borderSide: c == Colors.transparent
          ? BorderSide.none
          : BorderSide(color: c, width: w),
    );
    const buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(AppRadius.button)),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: AppFonts.body,
      textTheme: text,
      scaffoldBackgroundColor: AppColors.surface,
      splashFactory: InkRipple.splashFactory,
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.green,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.anthracite,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        toolbarHeight: 60,
        titleTextStyle: text.titleMedium?.copyWith(fontSize: 17),
        systemOverlayStyle: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.transparent,
        ),
      ),
      // Retour et fermeture : pastille ronde gris clair (même aspect que RoundBackButton).
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (_) =>
            const _PastilleIcone(Icons.arrow_back_rounded),
        closeButtonIconBuilder: (_) =>
            const _PastilleIcone(Icons.close_rounded),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.mist,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 17,
        ),
        labelStyle: text.bodyMedium?.copyWith(color: AppColors.muted),
        floatingLabelStyle: text.labelMedium?.copyWith(color: AppColors.green),
        hintStyle: text.bodyMedium?.copyWith(color: AppColors.muted),
        helperStyle: text.bodySmall?.copyWith(color: AppColors.muted),
        errorStyle: text.bodySmall?.copyWith(color: AppColors.error),
        prefixIconColor: AppColors.muted,
        suffixIconColor: AppColors.muted,
        border: border(Colors.transparent),
        enabledBorder: border(Colors.transparent),
        disabledBorder: border(Colors.transparent),
        focusedBorder: border(AppColors.green, 1.6),
        errorBorder: border(AppColors.error),
        focusedErrorBorder: border(AppColors.error, 1.6),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          backgroundColor: AppColors.green,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.mist,
          disabledForegroundColor: AppColors.muted,
          shape: buttonShape,
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          foregroundColor: AppColors.anthracite,
          side: const BorderSide(color: AppColors.border, width: 1.2),
          shape: buttonShape,
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.green,
          textStyle: text.labelLarge,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.green,
        foregroundColor: Colors.white,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(18)),
        ),
      ),
      // Puces : gris clair au repos, vert plein + texte blanc une fois choisies. Pas de contour.
      chipTheme: ChipThemeData(
        color: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled)
              ? AppColors.mist.withValues(alpha: .5)
              : s.contains(WidgetState.selected)
              ? AppColors.green
              : AppColors.mist,
        ),
        checkmarkColor: Colors.white,
        showCheckmark: false,
        side: BorderSide.none,
        shape: const StadiumBorder(),
        labelStyle: text.labelMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: WidgetStateColor.resolveWith(
            (s) => s.contains(WidgetState.selected)
                ? Colors.white
                : AppColors.anthracite,
          ),
        ),
        iconTheme: const IconThemeData(size: 16, color: AppColors.muted),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      ),
      // Transitions entre écrans : fondu + léger glissement (couleurs inchangées).
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: GlissementFonduTransitions(),
          TargetPlatform.iOS: GlissementFonduTransitions(),
          TargetPlatform.windows: GlissementFonduTransitions(),
          TargetPlatform.linux: GlissementFonduTransitions(),
          TargetPlatform.macOS: GlissementFonduTransitions(),
        },
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.anthracite,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.field),
        ),
        contentTextStyle: text.bodyMedium?.copyWith(color: Colors.white),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.card,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: AppColors.border,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.sheet),
          ),
        ),
      ),
      iconTheme: const IconThemeData(color: AppColors.anthracite, size: 22),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        minVerticalPadding: 12,
        iconColor: AppColors.green,
        titleTextStyle: text.titleSmall,
        subtitleTextStyle: text.bodySmall?.copyWith(color: AppColors.muted),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.field),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: AppColors.card,
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        shadowColor: const Color(0x331A1F21),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.field),
        ),
        textStyle: text.bodyMedium,
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: AppColors.anthracite),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sheet),
        ),
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: AppColors.anthracite,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) =>
              s.contains(WidgetState.selected) ? Colors.white : AppColors.muted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.green
              : AppColors.border,
        ),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.green
              : Colors.transparent,
        ),
        side: const BorderSide(color: AppColors.muted, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.green
              : AppColors.muted,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: AppColors.mist,
          selectedBackgroundColor: AppColors.green,
          selectedForegroundColor: Colors.white,
          foregroundColor: AppColors.anthracite,
          side: const BorderSide(color: AppColors.mist),
          textStyle: text.labelMedium,
          minimumSize: const Size(0, 44),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.green,
        unselectedLabelColor: AppColors.muted,
        labelStyle: text.labelLarge,
        unselectedLabelStyle: text.labelLarge?.copyWith(
          fontWeight: FontWeight.w500,
        ),
        indicatorColor: AppColors.green,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: AppColors.border,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: AppColors.anthracite,
          borderRadius: BorderRadius.circular(AppRadius.badge),
        ),
        textStyle: text.labelMedium?.copyWith(color: Colors.white),
      ),
      badgeTheme: const BadgeThemeData(
        backgroundColor: AppColors.goldDeep,
        textColor: Colors.white,
      ),
    );
  }
}

class _PastilleIcone extends StatelessWidget {
  const _PastilleIcone(this.icon);
  final IconData icon;
  @override
  Widget build(BuildContext context) => Container(
    width: 40,
    height: 40,
    decoration: const BoxDecoration(
      color: AppColors.mist,
      shape: BoxShape.circle,
    ),
    child: Icon(icon, size: 20, color: AppColors.anthracite),
  );
}

/// Nouvel écran : il glisse légèrement depuis la droite en apparaissant ;
/// l'écran précédent recule un peu. Respecte « réduire les animations ».
class GlissementFonduTransitions extends PageTransitionsBuilder {
  const GlissementFonduTransitions();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) return child;
    final entree = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    final sortie = CurvedAnimation(
      parent: secondaryAnimation,
      curve: Curves.easeOutCubic,
    );
    return SlideTransition(
      position: Tween(
        begin: Offset.zero,
        end: const Offset(-.06, 0),
      ).animate(sortie),
      child: FadeTransition(
        opacity: entree,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(.08, 0),
            end: Offset.zero,
          ).animate(entree),
          child: child,
        ),
      ),
    );
  }
}
