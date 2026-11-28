import 'package:dio/dio.dart';
import 'package:mlc_mobile/core/network/dio_provider.dart';
import 'package:mlc_mobile/features/competences/domain/citoyen_competence.dart';
import 'package:mlc_mobile/features/evaluateur/domain/evaluateur_models.dart';

/// Espace évaluateur : désignations, demandes à évaluer, décisions.
class EvaluateurRepository {
  const EvaluateurRepository(this._dio);
  final Dio _dio;

  static const _base = '/api/v1/evaluateur';

  List<Map<String, dynamic>> _maps(Object? data) => data is List
      ? data.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
      : const [];

  Future<List<DesignationEvaluateur>> mesCentres() async {
    final res = await guardDio(() => _dio.get<dynamic>('$_base/mes-centres'));
    return _maps(res.data).map(DesignationEvaluateur.fromJson).toList();
  }

  Future<List<DemandeEvaluation>> demandes() async {
    final res = await guardDio(() => _dio.get<dynamic>('$_base/demandes'));
    return _maps(res.data).map(DemandeEvaluation.fromJson).toList();
  }

  /// [niveauValide] : niveau reconnu par l'évaluateur (peut différer du niveau déclaré).
  Future<void> decider(
    String demandeId, {
    required bool approuver,
    String? commentaire,
    Niveau? niveauValide,
  }) => guardDio(
    () => _dio.patch<void>(
      '$_base/demandes/$demandeId/decision',
      data: {
        'statut': approuver ? 'APPROUVEE' : 'REJETEE',
        if (commentaire != null && commentaire.trim().isNotEmpty)
          'commentaire': commentaire.trim(),
        if (approuver && niveauValide != null)
          'niveauValide': niveauValide.name.toUpperCase(),
      },
    ),
  );
}
