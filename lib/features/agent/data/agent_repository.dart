import 'package:dio/dio.dart';
import 'package:mlc_mobile/core/network/api_endpoints.dart';
import 'package:mlc_mobile/core/network/dio_provider.dart';

enum Sexe {
  homme('HOMME', 'Homme'),
  femme('FEMME', 'Femme');

  const Sexe(this.apiCode, this.label);
  final String apiCode;
  final String label;
}

/// Citoyen inscrit par l'agent (le compte n'est actif qu'après le code de consentement).
class InscriptionAssistee {
  const InscriptionAssistee({
    required this.telephone,
    required this.nom,
    required this.prenom,
    this.email,
    this.sexe,
    this.communeId,
  });
  final String telephone;
  final String nom;
  final String prenom;
  final String? email;
  final Sexe? sexe;
  final String? communeId;

  Map<String, dynamic> toJson() => {
    'telephone': telephone.trim(),
    'nom': nom.trim(),
    'prenom': prenom.trim(),
    'email': email == null || email!.trim().isEmpty ? null : email!.trim(),
    'sexe': sexe?.apiCode,
    'communeId': communeId,
  };
}

/// État d'un enrôlement : EN_ATTENTE_CONSENTEMENT (code envoyé) ou ACTIF (consentement donné).
class Enrolement {
  const Enrolement({
    required this.utilisateurId,
    required this.statut,
    this.codeEnvoyeA,
    this.codeExpireLe,
    this.message,
  });
  final String utilisateurId;
  final String statut;

  /// Numéro masqué : l'agent vérifie que le code part sur le bon téléphone.
  final String? codeEnvoyeA;
  final DateTime? codeExpireLe;
  final String? message;

  bool get actif => statut == 'ACTIF';

  factory Enrolement.fromJson(Map<String, dynamic> j) => Enrolement(
    utilisateurId: (j['utilisateurId'] ?? '').toString(),
    statut: (j['statut'] ?? '').toString(),
    codeEnvoyeA: j['codeEnvoyeA'] as String?,
    codeExpireLe: DateTime.tryParse('${j['codeExpireLe'] ?? ''}'),
    message: j['message'] as String?,
  );
}

/// Enrôlement assisté (permission agent:assisted_signup).
class AgentRepository {
  const AgentRepository(this._dio);
  final Dio _dio;

  Future<Enrolement> inscrire(InscriptionAssistee saisie) async {
    final r = await guardDio(
      () => _dio.post<Map<String, dynamic>>(
        ApiEndpoints.agentInscriptions,
        data: saisie.toJson(),
      ),
    );
    return Enrolement.fromJson(r.data!);
  }

  Future<Enrolement> confirmer(String utilisateurId, String code) async {
    final r = await guardDio(
      () => _dio.post<Map<String, dynamic>>(
        ApiEndpoints.agentConsentement(utilisateurId),
        data: {'code': code.trim()},
      ),
    );
    return Enrolement.fromJson(r.data!);
  }

  Future<Enrolement> renvoyer(String utilisateurId) async {
    final r = await guardDio(
      () => _dio.post<Map<String, dynamic>>(
        ApiEndpoints.agentConsentementRenvoi(utilisateurId),
      ),
    );
    return Enrolement.fromJson(r.data!);
  }
}
