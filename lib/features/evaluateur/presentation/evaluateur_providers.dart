import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mlc_mobile/core/network/dio_provider.dart';
import 'package:mlc_mobile/features/admin/presentation/admin_providers.dart';
import 'package:mlc_mobile/features/evaluateur/data/evaluateur_repository.dart';
import 'package:mlc_mobile/features/evaluateur/domain/evaluateur_models.dart';

final evaluateurRepositoryProvider = Provider<EvaluateurRepository>(
  (ref) => EvaluateurRepository(ref.watch(dioProvider)),
);

/// Désignations de l'utilisateur comme évaluateur (vide si ce n'est pas un évaluateur).
final evaluatorCentresProvider =
    FutureProvider.autoDispose<List<DesignationEvaluateur>>((ref) async {
      final role = await ref.watch(currentRoleProvider.future);
      if (role != 'CITOYEN' && role != 'EVALUATEUR') return const [];
      return ref.watch(evaluateurRepositoryProvider).mesCentres();
    });

final demandesEvaluationProvider =
    FutureProvider.autoDispose<List<DemandeEvaluation>>(
      (ref) => ref.watch(evaluateurRepositoryProvider).demandes(),
    );
