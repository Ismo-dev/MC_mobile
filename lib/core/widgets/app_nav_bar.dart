import 'package:flutter/material.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';

class AppNavItem {
  const AppNavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    this.badgeCount = 0,
  });
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final int badgeCount;
}

/// Barre de navigation flottante : capsule blanche détachée du bas de l'écran par une ombre.
/// Onglet actif = icône pleine sur pastille verte. Libellés toujours visibles (lisibilité avant tout).
/// Le Scaffold parent doit avoir `extendBody: true` pour que le contenu défile dessous.
class AppNavBar extends StatelessWidget {
  const AppNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });
  final List<AppNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 10),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Container(
            height: 68,
            margin: const EdgeInsets.symmetric(horizontal: 14),
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.border),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x141A1F21),
                  blurRadius: 20,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(
                    child: _Item(
                      item: items[i],
                      selected: i == currentIndex,
                      onTap: () => onTap(i),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.item,
    required this.selected,
    required this.onTap,
  });
  final AppNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.green : AppColors.muted;
    final badge = item.badgeCount > 0
        ? ', ${item.badgeCount} non lue${item.badgeCount > 1 ? 's' : ''}'
        : '';
    return Semantics(
      button: true,
      selected: selected,
      label: '${item.label}$badge',
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 36,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                width: 44,
                height: 30,
                decoration: BoxDecoration(
                  color: selected ? AppColors.green : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Badge(
                  isLabelVisible: item.badgeCount > 0,
                  offset: const Offset(8, -6),
                  backgroundColor: AppColors.gold,
                  textColor: AppColors.anthracite,
                  label: Text(
                    item.badgeCount > 99 ? '99+' : '${item.badgeCount}',
                  ),
                  child: Icon(
                    selected ? item.activeIcon : item.icon,
                    color: selected ? Colors.white : AppColors.muted,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  color: color,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
