import 'package:flutter/material.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';

/// Gabarit d'écran : barre fine (retour rond, actions), puis grand titre serif dans la page.
/// Le titre réapparaît dans la barre quand on fait défiler. Contenu centré sur tablette,
/// tirer pour actualiser, barre d'action fixe en bas.
class AppPage extends StatefulWidget {
  const AppPage({
    super.key,
    required this.title,
    required this.slivers,
    this.subtitle,
    this.actions,
    this.onRefresh,
    this.bottomBar,
    this.floatingActionButton,
    this.leading,
    this.showBack,
    this.eyebrow,
  });

  final String title;
  final String? subtitle;

  /// Petit texte au-dessus du titre (catégorie, étape...).
  final String? eyebrow;
  final List<Widget> slivers;
  final List<Widget>? actions;
  final Future<void> Function()? onRefresh;
  final Widget? bottomBar;
  final Widget? floatingActionButton;
  final Widget? leading;

  /// null = automatique (bouton retour si l'écran peut revenir en arrière).
  final bool? showBack;

  @override
  State<AppPage> createState() => _AppPageState();
}

class _AppPageState extends State<AppPage> {
  bool _titreDansBarre = false;

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0) return false;
    final v = n.metrics.pixels > 56;
    if (v != _titreDansBarre) setState(() => _titreDansBarre = v);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final canPop = widget.showBack ?? ModalRoute.of(context)?.canPop ?? false;
    final leading = widget.leading ?? (canPop ? const RoundBackButton() : null);
    Widget scroll = CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      slivers: [
        SliverAppBar(
          pinned: true,
          // Écran d'onglet sans action : barre réduite, le grand titre remonte.
          toolbarHeight: leading == null && (widget.actions?.isEmpty ?? true)
              ? 44
              : 60,
          backgroundColor: AppColors.surface,
          surfaceTintColor: Colors.transparent,
          automaticallyImplyLeading: false,
          leadingWidth: leading == null ? 0 : 64,
          leading: leading == null
              ? null
              : Padding(
                  padding: const EdgeInsets.only(left: AppSpace.gutter - 4),
                  child: Center(child: leading),
                ),
          titleSpacing: leading == null ? AppSpace.gutter : AppSpace.xs,
          shape: _titreDansBarre
              ? const Border(bottom: BorderSide(color: AppColors.border))
              : null,
          title: AnimatedOpacity(
            opacity: _titreDansBarre ? 1 : 0,
            duration: AppMotion.fast,
            child: Text(
              widget.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.titleMedium,
            ),
          ),
          actions: [
            ...?widget.actions,
            const SizedBox(width: AppSpace.sm),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.gutter,
            AppSpace.xxs,
            AppSpace.gutter,
            AppSpace.lg,
          ),
          sliver: SliverConstrainedCrossAxis(
            maxExtent: AppSpace.contentMaxWidth,
            sliver: SliverToBoxAdapter(
              child: PageHeading(
                title: widget.title,
                subtitle: widget.subtitle,
                eyebrow: widget.eyebrow,
              ),
            ),
          ),
        ),
        ...widget.slivers.map(
          (s) => SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.gutter),
            sliver: SliverConstrainedCrossAxis(
              maxExtent: AppSpace.contentMaxWidth,
              sliver: s,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: widget.bottomBar == null ? AppSpace.xxl + 72 : AppSpace.lg,
          ),
        ),
      ],
    );
    scroll = NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: scroll,
    );
    if (widget.onRefresh != null) {
      scroll = RefreshIndicator(
        color: AppColors.green,
        onRefresh: widget.onRefresh!,
        child: scroll,
      );
    }
    return Scaffold(
      body: scroll,
      bottomNavigationBar: widget.bottomBar,
      floatingActionButton: widget.floatingActionButton,
    );
  }
}

/// Grand titre de page (serif), sur-titre doré facultatif et sous-titre gris.
/// Utilisé par [AppPage] et en tête des listes paginées.
class PageHeading extends StatelessWidget {
  const PageHeading({
    super.key,
    required this.title,
    this.subtitle,
    this.eyebrow,
  });
  final String title;
  final String? subtitle;
  final String? eyebrow;
  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (eyebrow != null) ...[
          Text(
            eyebrow!.toUpperCase(),
            style: text.labelSmall?.copyWith(
              color: AppColors.goldDeep,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpace.xs),
        ],
        Semantics(header: true, child: Text(title, style: text.headlineMedium)),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(
            subtitle!,
            style: text.bodyMedium?.copyWith(color: AppColors.muted),
          ),
        ],
      ],
    );
  }
}

/// Bouton retour rond sur fond gris clair (en-têtes de page et d'accès).
class RoundBackButton extends StatelessWidget {
  const RoundBackButton({super.key, this.onPressed, this.icon = AppIcons.back});
  final VoidCallback? onPressed;
  final IconData icon;
  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Retour',
    onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
    style: IconButton.styleFrom(
      backgroundColor: AppColors.mist,
      foregroundColor: AppColors.anthracite,
      fixedSize: const Size(44, 44),
    ),
    icon: Icon(icon, size: 20),
  );
}

/// Bouton rond d'action d'en-tête (même aspect que [RoundBackButton]).
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.badge = 0,
  });
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final int badge;
  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    style: IconButton.styleFrom(
      backgroundColor: AppColors.mist,
      foregroundColor: AppColors.anthracite,
      fixedSize: const Size(44, 44),
    ),
    icon: Badge(
      isLabelVisible: badge > 0,
      label: Text(badge > 99 ? '99+' : '$badge'),
      child: Icon(icon, size: 21),
    ),
  );
}

/// Contenu d'un écran simple (une seule colonne) à placer dans [AppPage.slivers].
class SliverBody extends StatelessWidget {
  const SliverBody({
    super.key,
    required this.children,
    this.spacing = AppSpace.md,
  });
  final List<Widget> children;
  final double spacing;
  @override
  Widget build(BuildContext context) => SliverList.separated(
    itemCount: children.length,
    separatorBuilder: (_, _) => SizedBox(height: spacing),
    itemBuilder: (_, i) => children[i],
  );
}

/// Barre fixe en bas d'écran pour l'action principale (respecte la zone de geste du téléphone).
class BottomActionBar extends StatelessWidget {
  const BottomActionBar({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: AppColors.card,
      boxShadow: [
        BoxShadow(
          color: Color(0x0F1A1F21),
          blurRadius: 16,
          offset: Offset(0, -4),
        ),
      ],
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.gutter,
          AppSpace.sm,
          AppSpace.gutter,
          AppSpace.sm,
        ),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpace.contentMaxWidth,
            ),
            child: child,
          ),
        ),
      ),
    ),
  );
}
