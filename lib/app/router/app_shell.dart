import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/app_nav_bar.dart';
import 'package:mlc_mobile/features/admin/presentation/admin_providers.dart';
import 'package:mlc_mobile/features/notifications/presentation/notification_providers.dart';

/// Onglets de la navigation principale selon le rôle du compte (5 au plus, libellés toujours visibles).
List<(AppNavItem, String)> ongletsPour(String? role, int nonLues) {
  const accueil = (
    AppNavItem(
      label: 'Accueil',
      icon: AppIcons.home,
      activeIcon: AppIcons.homeActive,
    ),
    '/home',
  );
  final alertes = (
    AppNavItem(
      label: 'Alertes',
      icon: AppIcons.notifications,
      activeIcon: AppIcons.notificationsActive,
      badgeCount: nonLues,
    ),
    '/notifications',
  );
  const plus = (
    AppNavItem(
      label: 'Plus',
      icon: AppIcons.more,
      activeIcon: AppIcons.moreActive,
    ),
    '/parametres',
  );
  return switch (role) {
    'ORGANISATION' => [
      accueil,
      (
        const AppNavItem(
          label: 'Besoins',
          icon: AppIcons.opportunites,
          activeIcon: Icons.campaign_rounded,
        ),
        '/organisation/besoins',
      ),
      (
        const AppNavItem(
          label: 'Talents',
          icon: AppIcons.talents,
          activeIcon: AppIcons.talentsActive,
        ),
        '/talents',
      ),
      alertes,
      plus,
    ],
    'ADMIN' ||
    'SUPER_ADMIN' ||
    'CENTRE_ADMIN' ||
    'AGENT_TERRAIN' => [accueil, alertes, plus],
    _ => [
      accueil,
      (
        const AppNavItem(
          label: 'Passeport',
          icon: AppIcons.passport,
          activeIcon: AppIcons.passportActive,
        ),
        '/passeport',
      ),
      (
        const AppNavItem(
          label: 'Offres',
          icon: AppIcons.opportunites,
          activeIcon: Icons.campaign_rounded,
        ),
        '/opportunites',
      ),
      alertes,
      plus,
    ],
  };
}

/// Navigation principale ; le contenu de l'onglet réapparaît en fondu à chaque changement.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nonLues = ref.watch(unreadNotificationCountProvider).value ?? 0;
    final role = ref.watch(currentRoleProvider).value;
    final tabs = ongletsPour(role, nonLues);
    final path = GoRouterState.of(context).uri.path;
    final index = tabs.indexWhere((t) => path.startsWith(t.$2));
    return Scaffold(
      extendBody: true,
      body: _FonduOnglet(index: index, child: child),
      bottomNavigationBar: AppNavBar(
        items: [for (final t in tabs) t.$1],
        currentIndex: index < 0 ? 0 : index,
        onTap: (i) => context.go(tabs[i].$2),
      ),
    );
  }
}

class _FonduOnglet extends StatefulWidget {
  const _FonduOnglet({required this.index, required this.child});
  final int index;
  final Widget child;

  @override
  State<_FonduOnglet> createState() => _FonduOngletState();
}

class _FonduOngletState extends State<_FonduOnglet>
    with SingleTickerProviderStateMixin {
  late final _ctrl = AnimationController(
    vsync: this,
    duration: AppMotion.base,
    value: 1,
  );
  late final _anim = CurvedAnimation(parent: _ctrl, curve: AppMotion.enter);

  @override
  void didUpdateWidget(covariant _FonduOnglet old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index &&
        !(MediaQuery.maybeOf(context)?.disableAnimations ?? false)) {
      _ctrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _anim,
    child: SlideTransition(
      position: Tween(
        begin: const Offset(0, .012),
        end: Offset.zero,
      ).animate(_anim),
      child: widget.child,
    ),
  );
}
