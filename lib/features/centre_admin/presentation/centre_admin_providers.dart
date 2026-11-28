import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mlc_mobile/core/network/dio_provider.dart';
import 'package:mlc_mobile/features/centre_admin/data/centre_admin_repository.dart';

final centreAdminRepositoryProvider = Provider(
  (ref) => CentreAdminRepository(ref.watch(dioProvider)),
);
final espaceCentreProvider = FutureProvider.autoDispose(
  (ref) => ref.watch(centreAdminRepositoryProvider).charger(),
);
