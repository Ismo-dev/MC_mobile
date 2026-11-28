import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mlc_mobile/core/network/dio_provider.dart';
import 'package:mlc_mobile/features/organisation/data/organisation_repository.dart';
import 'package:mlc_mobile/features/organisation/domain/organisation_models.dart';

final organisationRepositoryProvider = Provider(
  (ref) => OrganisationRepository(ref.watch(dioProvider)),
);

final organisationProfilProvider =
    FutureProvider.autoDispose<OrganisationProfil>(
      (ref) => ref.watch(organisationRepositoryProvider).monProfil(),
    );

final organisationTableauProvider =
    FutureProvider.autoDispose<OrganisationTableauDeBord>(
      (ref) => ref.watch(organisationRepositoryProvider).tableauDeBord(),
    );

final besoinsProvider = FutureProvider.autoDispose<List<Besoin>>(
  (ref) => ref.watch(organisationRepositoryProvider).besoins(),
);

final besoinProvider = FutureProvider.autoDispose.family<Besoin, String>(
  (ref, id) => ref.watch(organisationRepositoryProvider).besoin(id),
);

final correspondancesProvider = FutureProvider.autoDispose
    .family<List<CorrespondanceTalent>, String>(
      (ref, besoinId) =>
          ref.watch(organisationRepositoryProvider).correspondances(besoinId),
    );

final mesDocumentsProvider =
    FutureProvider.autoDispose<List<DocumentOrganisation>>(
      (ref) => ref.watch(organisationRepositoryProvider).mesDocuments(),
    );

/// Libellés officiels des pièces : changent rarement, gardés en mémoire.
final exigencesDocumentsProvider = FutureProvider<ExigencesDocuments>(
  (ref) => ref.watch(organisationRepositoryProvider).exigences(),
);

/// Après une création, modification ou suppression : rafraîchit les listes et chiffres.
void rafraichirBesoins(WidgetRef ref, {String? id}) {
  ref
    ..invalidate(besoinsProvider)
    ..invalidate(organisationTableauProvider);
  if (id != null) ref.invalidate(besoinProvider(id));
}
