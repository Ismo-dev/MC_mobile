import 'package:flutter/material.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';
import 'package:mlc_mobile/features/notifications/presentation/notification_tile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/paginated_list_view.dart';
import 'package:mlc_mobile/features/notifications/domain/notification_models.dart';
import 'package:mlc_mobile/features/notifications/presentation/notification_providers.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(unreadNotificationCountProvider).value ?? 0;
    final revision = ref.watch(notificationsRevisionProvider);
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (count > 0)
            TextButton.icon(
              onPressed: () async {
                final ok = await ref
                    .read(notificationsControllerProvider.notifier)
                    .markAllAsRead();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      ok
                          ? 'Toutes les notifications sont lues.'
                          : 'Impossible de mettre à jour les notifications.',
                    ),
                  ),
                );
              },
              icon: const Icon(AppIcons.markAllRead, size: 18),
              label: const Text('Tout lire'),
            ),
        ],
      ),
      body: PaginatedListView<AppNotification>(
        header: const PageHeading(title: 'Alertes'),
        key: ValueKey(revision),
        pageSize: 20,
        emptyTitle: 'Tout est calme',
        emptyMessage: 'Vous serez prévenu ici des décisions sur vos compétences, des demandes des organisations et des nouvelles offres.',
        emptyIcon: AppIcons.notifications,
        fetchPage: (page, size) => ref
            .read(notificationRepositoryProvider)
            .list(page: page, size: size),
        itemBuilder: (context, item) => NotificationTile(
          item: item,
          onTap: () => context.push('/notifications/${item.id}'),
        ),
      ),
    );
  }
}
