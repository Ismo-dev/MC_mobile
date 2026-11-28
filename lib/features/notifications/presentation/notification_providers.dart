import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:mlc_mobile/app/config/app_config.dart';
import 'package:mlc_mobile/core/network/dio_provider.dart';
import 'package:mlc_mobile/core/security/session.dart';
import 'package:mlc_mobile/features/notifications/data/api_notification_repository.dart';
import 'package:mlc_mobile/features/notifications/data/mock_notification_repository.dart';
import 'package:mlc_mobile/features/notifications/domain/notification_models.dart';
import 'package:mlc_mobile/features/notifications/domain/notification_repository.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return AppConfig.useMocks
      ? const MockNotificationRepository()
      : ApiNotificationRepository(
          ref.watch(dioProvider),
          ref.watch(tokenStorageProvider),
        );
});

/// Compteur d'invalidation pour notifier les listeners d'un changement de statut de lecture
final notificationsRevisionProvider = StateProvider<int>((ref) => 0);

/// Nombre de notifications non lues (pour la pastille sur l'onglet Alertes)
final unreadNotificationCountProvider = FutureProvider.autoDispose<int>((
  ref,
) async {
  ref.watch(notificationsRevisionProvider);
  return ref.watch(notificationRepositoryProvider).unreadCount();
});

/// Bloc des 3 dernières notifications pour la page d'accueil
final recentNotificationsProvider =
    FutureProvider.autoDispose<List<AppNotification>>((ref) async {
      ref.watch(notificationsRevisionProvider);
      return ref.watch(notificationRepositoryProvider).list(size: 3);
    });

/// Détail d'une notification spécifique
final notificationDetailProvider = FutureProvider.autoDispose
    .family<AppNotification, String>((ref, id) {
      ref.watch(notificationsRevisionProvider);
      return ref.watch(notificationRepositoryProvider).get(id);
    });

/// Contrôleur d'actions pour les notifications (marquer lu, tout marquer lu)
class NotificationsController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  /// Marque une notification comme lue et rafraîchit l'état
  Future<bool> markAsRead(String id) async {
    // Tout ce qui sert après l'appel est lu avant : le contrôleur (autoDispose) peut être
    // libéré pendant l'attente si l'écran qui l'a lancé se ferme.
    final repository = ref.read(notificationRepositoryProvider);
    final revision = ref.read(notificationsRevisionProvider.notifier);
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() => repository.markRead(id));
    if (ref.mounted) state = result;
    if (result.hasError) return false;
    revision.state++;
    return true;
  }

  /// Marque toutes les notifications comme lues
  Future<bool> markAllAsRead() async {
    // Tout ce qui sert après l'appel est lu avant : le contrôleur (autoDispose) peut être
    // libéré pendant l'attente si l'écran qui l'a lancé se ferme.
    final repository = ref.read(notificationRepositoryProvider);
    final revision = ref.read(notificationsRevisionProvider.notifier);
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() => repository.markAllRead());
    if (ref.mounted) state = result;
    if (result.hasError) return false;
    revision.state++;
    return true;
  }
}

final notificationsControllerProvider =
    AsyncNotifierProvider.autoDispose<NotificationsController, void>(
      NotificationsController.new,
    );
