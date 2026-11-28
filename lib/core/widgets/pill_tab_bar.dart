import 'package:flutter/material.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';

/// Onglets en pilule : fond gris clair, onglet actif sur pastille blanche ombrée.
/// À placer en `bottom` d'une AppBar (hauteur 60).
class PillTabBar extends StatelessWidget implements PreferredSizeWidget {
  const PillTabBar({super.key, required this.tabs});
  final List<String> tabs;

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.gutter,
        4,
        AppSpace.gutter,
        12,
      ),
      child: Container(
        height: 44,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.mist,
          borderRadius: BorderRadius.circular(14),
        ),
        child: TabBar(
          dividerColor: Colors.transparent,
          indicatorSize: TabBarIndicatorSize.tab,
          indicator: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(11),
            boxShadow: const [
              BoxShadow(
                color: Color(0x141A1F21),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          labelColor: AppColors.anthracite,
          unselectedLabelColor: AppColors.muted,
          labelStyle: text.labelLarge,
          unselectedLabelStyle: text.labelLarge?.copyWith(
            fontWeight: FontWeight.w500,
          ),
          splashBorderRadius: BorderRadius.circular(11),
          tabs: [for (final t in tabs) Tab(text: t, height: 36)],
        ),
      ),
    );
  }
}

/// Barre d'écran à grand titre serif (écrans à onglets) : le titre reste dans la barre.
class TitreBarre extends StatelessWidget implements PreferredSizeWidget {
  const TitreBarre({super.key, required this.title, this.actions, this.bottom});
  final String title;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;

  @override
  Size get preferredSize =>
      Size.fromHeight(64 + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) => AppBar(
    toolbarHeight: 64,
    titleSpacing: ModalRoute.of(context)?.canPop ?? false ? 4 : AppSpace.gutter,
    title: Text(title, style: Theme.of(context).textTheme.headlineSmall),
    actions: [
      ...?actions,
      const SizedBox(width: AppSpace.sm),
    ],
    bottom: bottom,
  );
}
