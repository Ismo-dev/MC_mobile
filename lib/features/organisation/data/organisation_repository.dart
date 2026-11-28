import 'package:dio/dio.dart';
import 'package:mlc_mobile/core/media/picked_media.dart';
import 'package:mlc_mobile/core/network/api_endpoints.dart';
import 'package:mlc_mobile/core/network/dio_provider.dart';
import 'package:mlc_mobile/core/network/page_utils.dart';
import 'package:mlc_mobile/core/network/upload.dart';
import 'package:mlc_mobile/features/organisation/domain/organisation_models.dart';

/// Espace de l'organisation connectée : profil, pièces justificatives, besoins et talents suggérés.
class OrganisationRepository {
  const OrganisationRepository(this._dio);
  final Dio _dio;

  List<Map<String, dynamic>> _maps(Object? d) =>
      pageItems(d)
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();

  Future<OrganisationProfil> monProfil() async {
    final r = await guardDio(
      () => _dio.get<Map<String, dynamic>>(ApiEndpoints.organisationMoi),
    );
    return OrganisationProfil.fromJson(r.data!);
  }

  Future<OrganisationProfil> modifierProfil(
    OrganisationProfilSaisie saisie,
  ) async {
    final r = await guardDio(
      () => _dio.put<Map<String, dynamic>>(
        ApiEndpoints.organisationMoi,
        data: saisie.toJson(),
      ),
    );
    return OrganisationProfil.fromJson(r.data!);
  }

  Future<OrganisationTableauDeBord> tableauDeBord() async {
    final r = await guardDio(
      () => _dio.get<Map<String, dynamic>>(ApiEndpoints.besoinsTableauDeBord),
    );
    return OrganisationTableauDeBord.fromJson(r.data!);
  }

  // --- Besoins ---

  Future<List<Besoin>> besoins() async {
    final r = await guardDio(() => _dio.get<dynamic>(ApiEndpoints.besoins));
    final items = _maps(r.data).map(Besoin.fromJson).toList()
      ..sort(
        (a, b) => (b.dateCreation ?? DateTime(0)).compareTo(
          a.dateCreation ?? DateTime(0),
        ),
      );
    return items;
  }

  Future<Besoin> besoin(String id) async {
    final r = await guardDio(
      () => _dio.get<Map<String, dynamic>>(ApiEndpoints.besoin(id)),
    );
    return Besoin.fromJson(r.data!);
  }

  Future<Besoin> creerBesoin(String organisationId, BesoinSaisie saisie) async {
    final r = await guardDio(
      () => _dio.post<Map<String, dynamic>>(
        ApiEndpoints.besoins,
        data: saisie.toJson(organisationId),
      ),
    );
    return Besoin.fromJson(r.data!);
  }

  Future<Besoin> modifierBesoin(
    String id,
    String organisationId,
    BesoinSaisie saisie,
  ) async {
    final r = await guardDio(
      () => _dio.put<Map<String, dynamic>>(
        ApiEndpoints.besoin(id),
        data: saisie.toJson(organisationId),
      ),
    );
    return Besoin.fromJson(r.data!);
  }

  Future<Besoin> cloturerBesoin(String id) async {
    final r = await guardDio(
      () => _dio.patch<Map<String, dynamic>>(ApiEndpoints.besoinCloture(id)),
    );
    return Besoin.fromJson(r.data!);
  }

  /// Talents suggérés pour un besoin, du plus pertinent au moins pertinent.
  Future<List<CorrespondanceTalent>> correspondances(String besoinId) async {
    final r = await guardDio(
      () => _dio.get<dynamic>(ApiEndpoints.matchingBesoin(besoinId)),
    );
    return _maps(r.data).map(CorrespondanceTalent.fromJson).toList()
      ..sort((a, b) => b.score.compareTo(a.score));
  }

  // --- Pièces justificatives ---

  Future<ExigencesDocuments> exigences() async {
    final r = await guardDio(
      () => _dio.get<dynamic>(ApiEndpoints.organisationExigences),
    );
    return ExigencesDocuments.fromJson(r.data);
  }

  Future<List<DocumentOrganisation>> mesDocuments() async {
    final r = await guardDio(
      () => _dio.get<dynamic>(ApiEndpoints.organisationMesDocuments),
    );
    return _maps(r.data).map(DocumentOrganisation.fromJson).toList();
  }

  Future<DocumentOrganisation> deposerDocument(
    String type,
    PickedMedia fichier, {
    void Function(double progress)? onProgress,
  }) async {
    final r = await guardDio(
      () => uploadMultipart<Map<String, dynamic>>(
        _dio,
        '${ApiEndpoints.organisationMesDocuments}?type=$type',
        file: fichier,
        onProgress: onProgress,
      ),
    );
    return DocumentOrganisation.fromJson(r.data!);
  }

  Future<void> supprimerDocument(String id) => guardDio(
    () => _dio.delete<void>(ApiEndpoints.organisationMonDocument(id)),
  );
}
