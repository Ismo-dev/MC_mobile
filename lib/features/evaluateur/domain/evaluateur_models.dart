import 'package:mlc_mobile/features/competences/domain/citoyen_competence.dart';

/// Désignation de l'évaluateur dans un centre agréé.
class DesignationEvaluateur {
  const DesignationEvaluateur({
    required this.id,
    required this.centreId,
    required this.centreNom,
    this.specialite,
    this.actif = true,
  });
  final String id;
  final String centreId;
  final String centreNom;
  final String? specialite;
  final bool actif;

  factory DesignationEvaluateur.fromJson(Map<String, dynamic> j) =>
      DesignationEvaluateur(
        id: (j['id'] ?? '').toString(),
        centreId: (j['centreId'] ?? '').toString(),
        centreNom: (j['nomCentre'] ?? 'Centre').toString(),
        specialite: (j['specialite'] as String?)?.trim().isEmpty == true
            ? null
            : j['specialite'] as String?,
        actif: j['actif'] != false,
      );
}

/// Demande de validation à évaluer : le candidat, la compétence et sa preuve (s'il y en a une).
class DemandeEvaluation {
  const DemandeEvaluation({
    required this.id,
    required this.citoyenNom,
    required this.competenceNom,
    required this.dateDemande,
    this.centreNom,
    this.niveauDeclare,
    this.type,
    this.preuveTitre,
    this.preuveDescription,
    this.commentaire,
  });
  final String id;
  final String citoyenNom;
  final String competenceNom;
  final DateTime dateDemande;
  final String? centreNom;
  final Niveau? niveauDeclare;
  final String? type;
  final String? preuveTitre;
  final String? preuveDescription;
  final String? commentaire;

  /// Sans preuve : secteur informel, test pratique à faire passer au centre.
  bool get sansPreuve => preuveTitre == null;

  String get typeLibelle => switch (type) {
    'VALIDATION_DOCUMENTAIRE' => 'Validation documentaire',
    'PORTFOLIO_MEDIA' => 'Portfolio de réalisations',
    'MAITRE_ARTISAN' => 'Évaluation par un maître artisan',
    _ => 'Validation pratique',
  };

  factory DemandeEvaluation.fromJson(Map<String, dynamic> j) =>
      DemandeEvaluation(
        id: (j['id'] ?? '').toString(),
        citoyenNom: '${j['citoyenPrenom'] ?? ''} ${j['citoyenNom'] ?? ''}'
            .trim(),
        competenceNom: (j['competenceNom'] ?? 'Compétence').toString(),
        dateDemande:
            DateTime.tryParse((j['dateDemande'] ?? '').toString()) ??
            DateTime.now(),
        centreNom: j['centreNom'] as String?,
        niveauDeclare: j['niveauCompetence'] == null
            ? null
            : Niveau.fromApi(j['niveauCompetence'].toString()),
        type: j['type'] as String?,
        preuveTitre: j['preuveTitre'] as String?,
        preuveDescription:
            (j['preuveDescription'] as String?)?.trim().isEmpty == true
            ? null
            : j['preuveDescription'] as String?,
        commentaire: (j['commentaire'] as String?)?.trim().isEmpty == true
            ? null
            : j['commentaire'] as String?,
      );
}
