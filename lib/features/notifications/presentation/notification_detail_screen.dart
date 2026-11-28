import 'package:flutter/material.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/core/errors/app_failure.dart';
import 'package:mlc_mobile/core/utils/date_format.dart';
import 'package:mlc_mobile/core/widgets/app_button.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/state_views.dart';
import 'package:mlc_mobile/features/notifications/domain/notification_models.dart';
import 'package:mlc_mobile/features/notifications/presentation/notification_providers.dart';

class NotificationDetailScreen extends ConsumerStatefulWidget {
  const NotificationDetailScreen({super.key, this.id});
  final String? id;
  @override
  ConsumerState<NotificationDetailScreen> createState() =>
      _NotificationDetailScreenState();
}

class _NotificationDetailScreenState
    extends ConsumerState<NotificationDetailScreen> {
  bool _marked = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final id = widget.id;
    if (!_marked && id != null && id.isNotEmpty) {
      _marked = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ref.read(notificationsControllerProvider.notifier).markAsRead(id);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.id;
    if (id == null || id.isEmpty) {
      return const Scaffold(body: ErrorView(error: NotFoundFailure()));
    }
    final value = ref.watch(notificationDetailProvider(id));
    return value.when(
      loading: () =>
          Scaffold(appBar: AppBar(), body: const LoadingView(lines: 3)),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorView(
          error: e,
          onRetry: () => ref.invalidate(notificationDetailProvider(id)),
        ),
      ),
      data: (item) {
        final (label, icon, route) = switch (item.type) {
          NotificationType.miseEnRelation => (
            'Voir la mise en relation',
            AppIcons.relations,
            item.referenceId == null
                ? '/relations'
                : '/relations/${item.referenceId!}',
          ),
          NotificationType.validation => (
            'Voir la validation',
            AppIcons.validations,
            item.referenceId == null
                ? '/validations'
                : '/validations/${item.referenceId!}',
          ),
          NotificationType.opportunite => (
            'Voir l’offre',
            AppIcons.opportunites,
            item.referenceId == null
                ? '/opportunites'
                : '/opportunites/${item.referenceId!}',
          ),
          NotificationType.besoinCompetence => (
            'Ouvrir mon passeport',
            AppIcons.passport,
            '/passeport',
          ),
          NotificationType.systeme => (null, null, null),
        };
        final text = Theme.of(context).textTheme;
        return AppPage(
          eyebrow: item.type.label,
          title: item.title,
          subtitle: 'Reçue le ${formatDateFr(item.receivedAt)}',
          bottomBar: label == null
              ? null
              : BottomActionBar(
                  child: AppButton(
                    label: label,
                    icon: icon,
                    onPressed: () => context.push(route!),
                  ),
                ),
          slivers: [
            SliverBody(
              children: [
                Text(
                  item.message,
                  style: text.bodyLarge?.copyWith(height: 1.6),
                ),
                if (item.readAt != null)
                  Row(
                    children: [
                      const Icon(
                        AppIcons.selected,
                        size: 16,
                        color: AppColors.muted,
                      ),
                      const SizedBox(width: AppSpace.xxs),
                      Text(
                        'Lue le ${formatDateFr(item.readAt!)}',
                        style: text.bodySmall?.copyWith(color: AppColors.muted),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}
