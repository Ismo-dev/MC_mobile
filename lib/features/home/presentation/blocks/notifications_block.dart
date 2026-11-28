import 'package:flutter/material.dart';
import 'package:mlc_mobile/core/widgets/state_views.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/features/notifications/presentation/notification_tile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/core/errors/app_failure.dart';
import 'package:mlc_mobile/core/widgets/app_card.dart';
import 'package:mlc_mobile/core/widgets/section_header.dart';
import 'package:mlc_mobile/features/notifications/presentation/notification_providers.dart';

class NotificationsBlock extends ConsumerWidget {
  const NotificationsBlock({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(recentNotificationsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Dernières nouvelles',
          actionLabel: 'Tout voir',
          onAction: () => context.push('/notifications'),
        ),
        async.when(
          loading: () => const SkeletonCard(),
          error: (e, _) => AppCard(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    failureMessage(e),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                TextButton(
                  onPressed: () => ref.invalidate(recentNotificationsProvider),
                  child: const Text('Réessayer'),
                ),
              ],
            ),
          ),
          data: (items) => items.isEmpty
              ? AppCard(
                  tone: AppCardTone.soft,
                  child: Text(
                    'Rien de nouveau pour le moment.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                )
              : Column(
                  children: [
                    for (var i = 0; i < items.length; i++) ...[
                      if (i > 0) const SizedBox(height: AppSpace.xs),
                      NotificationTile(
                        item: items[i],
                        compact: true,
                        onTap: () =>
                            context.push('/notifications/${items[i].id}'),
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}
