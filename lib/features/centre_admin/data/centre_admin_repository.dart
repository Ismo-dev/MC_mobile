import 'package:dio/dio.dart';
import 'package:mlc_mobile/core/network/dio_provider.dart';

/// Citoyen pouvant être désigné évaluateur.
class CandidatEvaluateur {
  const CandidatEvaluateur({required this.id, required this.nomComplet});
  final String id;
  final String nomComplet;
  factory CandidatEvaluateur.fromJson(Map<String, dynamic> j) =>
      CandidatEvaluateur(
        id: (j['id'] ?? '').toString(),
        nomComplet: '${j['prenom'] ?? ''} ${j['nom'] ?? ''}'.trim(),
      );
}

/// Évaluateur désigné dans le centre.
class EvaluateurDuCentre {
  const EvaluateurDuCentre({
    required this.citoyenId,
    required this.nomComplet,
    this.specialite,
    required this.actif,
  });
  final String citoyenId;
  final String nomComplet;
  final String? specialite;
  final bool actif;
  factory EvaluateurDuCentre.fromJson(Map<String, dynamic> j) =>
      EvaluateurDuCentre(
        citoyenId: (j['citoyenId'] ?? '').toString(),
        nomComplet: '${j['prenomCitoyen'] ?? ''} ${j['nomCitoyen'] ?? ''}'
            .trim(),
        specialite: (j['specialite'] as String?)?.trim().isEmpty == true
            ? null
            : j['specialite'] as String?,
        actif: j['actif'] == true,
      );
}

class EspaceCentre {
  const EspaceCentre({
    required this.nom,
    required this.evaluateurs,
    required this.candidats,
  });
  final String nom;
  final List<EvaluateurDuCentre> evaluateurs;

  /// Citoyens qui ne sont pas encore évaluateurs du centre.
  final List<CandidatEvaluateur> candidats;
}

/// Espace de l'administrateur de centre.
class CentreAdminRepository {
  const CentreAdminRepository(this._dio);
  final Dio _dio;
  static const _base = '/api/v1/centre-admin';

  List<Map<String, dynamic>> _maps(Object? d) => d is List
      ? d.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
      : const [];

  Future<EspaceCentre> charger() async {
    final centre = await guardDio(
      () => _dio.get<Map<String, dynamic>>('$_base/mon-centre'),
    );
    final citoyens = await guardDio(() => _dio.get<dynamic>('$_base/citoyens'));
    final evaluateurs = await guardDio(
      () => _dio.get<dynamic>('$_base/evaluateurs'),
    );
    final evals = _maps(evaluateurs.data)
        .map(EvaluateurDuCentre.fromJson)
        .toList();
    final deja = evals.map((e) => e.citoyenId).toSet();
    return EspaceCentre(
      nom: (centre.data?['nom'] ?? 'Mon centre').toString(),
      evaluateurs: evals,
      candidats: _maps(citoyens.data)
          .map(CandidatEvaluateur.fromJson)
          .where((c) => !deja.contains(c.id))
          .toList(),
    );
  }

  Future<void> designer(String citoyenId, {String? specialite}) => guardDio(
    () => _dio.post<void>(
      '$_base/evaluateurs',
      data: {
        'citoyenId': citoyenId,
        'specialite': specialite == null || specialite.trim().isEmpty
            ? null
            : specialite.trim(),
      },
    ),
  );

  Future<void> activer(String citoyenId, bool actif) => guardDio(
    () => _dio.patch<void>(
      '$_base/evaluateurs/$citoyenId/activation',
      data: {'actif': actif},
    ),
  );
}
