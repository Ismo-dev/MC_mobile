import 'package:mlc_mobile/features/competences/domain/citoyen_competence.dart';
import 'package:mlc_mobile/features/talents/domain/talent_models.dart';

String? _texte(Object? v) {
  final s = v?.toString().trim();
  return s == null || s.isEmpty ? null : s;
}

List<String> _codes(Object? v) =>
    v is List ? v.map((e) => e.toString()).toList() : const [];

List<Map<String, dynamic>> _maps(Object? v) => v is List
    ? v.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
    : const [];

/// Statut de l'organisation : seule une organisation approuvée peut publier un besoin.
enum StatutOrganisation {
  enAttente('EN_ATTENTE', 'En attente de vérification'),
  approuvee('APPROUVEE', 'Approuvée'),
  rejetee('REJETEE', 'Rejetée'),
  suspendue('SUSPENDUE', 'Suspendue');

  const StatutOrganisation(this.apiCode, this.label);
  final String apiCode;
  final String label;

  static StatutOrganisation fromApi(Object? v) => values.firstWhere(
    (e) => e.apiCode == v?.toString(),
    orElse: () => StatutOrganisation.enAttente,
  );
}

/// Nature juridique (droit malien / OHADA). Le numéro exigé dépend du type (règles du serveur).
enum TypeOrganisation {
  entreprise('ENTREPRISE', 'Entreprise (SA, SARL, SAS…)'),
  entrepriseIndividuelle('ENTREPRISE_INDIVIDUELLE', 'Entreprise individuelle'),
  gie('GIE', 'Groupement d’intérêt économique (GIE)'),
  cooperative('COOPERATIVE', 'Société coopérative'),
  association('ASSOCIATION', 'Association'),
  ong('ONG', 'Organisation non gouvernementale (ONG)'),
  etablissementPublic(
    'ETABLISSEMENT_PUBLIC',
    'Établissement ou service public',
  ),
  collectivite('COLLECTIVITE_TERRITORIALE', 'Collectivité territoriale'),
  internationale(
    'ORGANISATION_INTERNATIONALE',
    'Organisation internationale ou projet de coopération',
  );

  const TypeOrganisation(this.apiCode, this.label);
  final String apiCode;
  final String label;

  static TypeOrganisation? fromApi(Object? v) =>
      values.where((e) => e.apiCode == v?.toString()).firstOrNull;

  bool get exigeRccm =>
      this == entreprise ||
      this == entrepriseIndividuelle ||
      this == gie ||
      this == cooperative;
  bool get exigeNif => this == entreprise || this == entrepriseIndividuelle;
  bool get exigeRecepisse => this == association || this == ong;
  bool get exigeAccordCadre => this == ong;
  bool get exigeActe =>
      this == etablissementPublic ||
      this == collectivite ||
      this == internationale;
}

/// Profil de l'organisation connectée, avec son identité juridique et l'état de son dossier.
class OrganisationProfil {
  const OrganisationProfil({
    required this.id,
    required this.nom,
    this.description,
    required this.statut,
    this.motifStatut,
    this.type,
    this.sigle,
    this.formeJuridique,
    this.secteurActivite,
    this.dateCreation,
    this.effectif,
    this.numeroRccm,
    this.nif,
    this.numeroInps,
    this.numeroRecepisse,
    this.numeroAccordCadre,
    this.referenceActe,
    this.telephone,
    this.email,
    this.adresse,
    this.communeId,
    this.communeNom,
    this.regionId,
    this.regionNom,
    this.siteWeb,
    this.responsableNom,
    this.responsableFonction,
    this.responsableTelephone,
    this.documentsObligatoires = const [],
    this.documentsConseilles = const [],
    this.documentsManquants = const [],
    this.nombreDocuments = 0,
    this.dossierComplet = false,
  });

  final String id;
  final String nom;
  final String? description;
  final StatutOrganisation statut;
  final String? motifStatut;
  final TypeOrganisation? type;
  final String? sigle;
  final String? formeJuridique;
  final String? secteurActivite;
  final String? dateCreation;
  final int? effectif;
  final String? numeroRccm;
  final String? nif;
  final String? numeroInps;
  final String? numeroRecepisse;
  final String? numeroAccordCadre;
  final String? referenceActe;
  final String? telephone;
  final String? email;
  final String? adresse;
  final String? communeId;
  final String? communeNom;
  final String? regionId;
  final String? regionNom;
  final String? siteWeb;
  final String? responsableNom;
  final String? responsableFonction;
  final String? responsableTelephone;
  final List<String> documentsObligatoires;
  final List<String> documentsConseilles;
  final List<String> documentsManquants;
  final int nombreDocuments;
  final bool dossierComplet;

  bool get peutPublier => statut == StatutOrganisation.approuvee;

  factory OrganisationProfil.fromJson(Map<String, dynamic> j) =>
      OrganisationProfil(
        id: (j['id'] ?? '').toString(),
        nom: (j['nom'] ?? '').toString(),
        description: _texte(j['description']),
        statut: StatutOrganisation.fromApi(j['statut']),
        motifStatut: _texte(j['motifStatut']),
        type: TypeOrganisation.fromApi(j['typeOrganisation']),
        sigle: _texte(j['sigle']),
        formeJuridique: _texte(j['formeJuridique']),
        secteurActivite: _texte(j['secteurActivite']),
        dateCreation: _texte(j['dateCreation']),
        effectif: (j['effectif'] as num?)?.toInt(),
        numeroRccm: _texte(j['numeroRccm']),
        nif: _texte(j['nif']),
        numeroInps: _texte(j['numeroInps']),
        numeroRecepisse: _texte(j['numeroRecepisse']),
        numeroAccordCadre: _texte(j['numeroAccordCadre']),
        referenceActe: _texte(j['referenceActe']),
        telephone: _texte(j['telephone']),
        email: _texte(j['utilisateurEmail']),
        adresse: _texte(j['adresse']),
        communeId: _texte(j['communeId']),
        communeNom: _texte(j['communeNom']),
        regionId: _texte(j['regionId']),
        regionNom: _texte(j['regionNom']),
        siteWeb: _texte(j['siteWeb']),
        responsableNom: _texte(j['responsableNom']),
        responsableFonction: _texte(j['responsableFonction']),
        responsableTelephone: _texte(j['responsableTelephone']),
        documentsObligatoires: _codes(j['documentsObligatoires']),
        documentsConseilles: _codes(j['documentsConseilles']),
        documentsManquants: _codes(j['documentsManquants']),
        nombreDocuments: (j['nombreDocuments'] as num?)?.toInt() ?? 0,
        dossierComplet: j['dossierComplet'] == true,
      );
}

/// Modification du profil. Le serveur remplace toute l'identité : chaque champ est renvoyé, même inchangé.
class OrganisationProfilSaisie {
  const OrganisationProfilSaisie({
    required this.nom,
    this.description,
    required this.type,
    required this.communeId,
    required this.responsableNom,
    this.base,
    this.sigle,
    this.secteurActivite,
    this.effectif,
    this.numeroRccm,
    this.nif,
    this.numeroRecepisse,
    this.numeroAccordCadre,
    this.referenceActe,
    this.adresse,
    this.siteWeb,
    this.responsableFonction,
    this.responsableTelephone,
  });

  /// Profil d'origine : les champs non présentés à l'écran sont repris tels quels.
  final OrganisationProfil? base;
  final String nom;
  final String? description;
  final TypeOrganisation type;
  final String communeId;
  final String responsableNom;
  final String? sigle;
  final String? secteurActivite;
  final int? effectif;
  final String? numeroRccm;
  final String? nif;
  final String? numeroRecepisse;
  final String? numeroAccordCadre;
  final String? referenceActe;
  final String? adresse;
  final String? siteWeb;
  final String? responsableFonction;
  final String? responsableTelephone;

  Map<String, dynamic> toJson() => {
    'nom': nom.trim(),
    'description': _texte(description),
    'identite': {
      'typeOrganisation': type.apiCode,
      'sigle': _texte(sigle),
      'formeJuridique': base?.formeJuridique,
      'secteurActivite': _texte(secteurActivite),
      'dateCreation': base?.dateCreation,
      'effectif': effectif,
      'numeroRccm': _texte(numeroRccm),
      'nif': _texte(nif),
      'numeroInps': base?.numeroInps,
      'numeroRecepisse': _texte(numeroRecepisse),
      'numeroAccordCadre': _texte(numeroAccordCadre),
      'referenceActe': _texte(referenceActe),
      'adresse': _texte(adresse),
      'communeId': communeId,
      'siteWeb': _texte(siteWeb),
      'responsableNom': responsableNom.trim(),
      'responsableFonction': _texte(responsableFonction),
      'responsableTelephone': _texte(responsableTelephone),
    },
  };
}

/// Tableau de bord : statut et besoins par état.
class OrganisationTableauDeBord {
  const OrganisationTableauDeBord({
    required this.statut,
    required this.brouillons,
    required this.ouverts,
    required this.clotures,
  });
  final StatutOrganisation statut;
  final int brouillons;
  final int ouverts;
  final int clotures;

  factory OrganisationTableauDeBord.fromJson(Map<String, dynamic> j) =>
      OrganisationTableauDeBord(
        statut: StatutOrganisation.fromApi(j['statutOrganisation']),
        brouillons: (j['besoinsBrouillon'] as num?)?.toInt() ?? 0,
        ouverts: (j['besoinsOuverts'] as num?)?.toInt() ?? 0,
        clotures: (j['besoinsClotures'] as num?)?.toInt() ?? 0,
      );
}

enum StatutBesoin {
  brouillon('BROUILLON', 'Brouillon'),
  ouvert('OUVERT', 'Publié'),
  cloture('CLOTURE', 'Clôturé');

  const StatutBesoin(this.apiCode, this.label);
  final String apiCode;
  final String label;

  static StatutBesoin fromApi(Object? v) => values.firstWhere(
    (e) => e.apiCode == v?.toString(),
    orElse: () => StatutBesoin.brouillon,
  );
}

/// Compétence recherchée dans un besoin : niveau minimum et nombre de personnes.
class BesoinCompetence {
  const BesoinCompetence({
    required this.competenceId,
    required this.competenceNom,
    required this.niveauMinimum,
    required this.quantite,
  });
  final String competenceId;
  final String competenceNom;
  final Niveau niveauMinimum;
  final int quantite;

  factory BesoinCompetence.fromJson(Map<String, dynamic> j) => BesoinCompetence(
    competenceId: (j['competenceId'] ?? '').toString(),
    competenceNom: (j['competenceNom'] ?? 'Compétence').toString(),
    niveauMinimum: Niveau.fromApi(
      (j['niveauMinimum'] ?? 'DEBUTANT').toString(),
    ),
    quantite: (j['quantite'] as num?)?.toInt() ?? 1,
  );

  Map<String, dynamic> toJson() => {
    'competenceId': competenceId,
    'niveauMinimum': niveauMinimum.name.toUpperCase(),
    'quantite': quantite,
  };

  BesoinCompetence copyWith({Niveau? niveauMinimum, int? quantite}) =>
      BesoinCompetence(
        competenceId: competenceId,
        competenceNom: competenceNom,
        niveauMinimum: niveauMinimum ?? this.niveauMinimum,
        quantite: quantite ?? this.quantite,
      );
}

/// Besoin en compétences publié par une organisation (zone vide = national).
class Besoin {
  const Besoin({
    required this.id,
    required this.titre,
    this.description,
    required this.statut,
    this.dateDebut,
    this.dateFin,
    this.dateCreation,
    this.competences = const [],
    this.regionId,
    this.regionNom,
    this.communeId,
    this.communeNom,
  });

  final String id;
  final String titre;
  final String? description;
  final StatutBesoin statut;
  final DateTime? dateDebut;
  final DateTime? dateFin;
  final DateTime? dateCreation;
  final List<BesoinCompetence> competences;
  final String? regionId;
  final String? regionNom;
  final String? communeId;
  final String? communeNom;

  String get zone => communeNom ?? regionNom ?? 'Tout le Mali';
  int get postes => competences.fold(0, (s, c) => s + c.quantite);

  factory Besoin.fromJson(Map<String, dynamic> j) => Besoin(
    id: (j['id'] ?? '').toString(),
    titre: (j['titre'] ?? '').toString(),
    description: _texte(j['description']),
    statut: StatutBesoin.fromApi(j['statut']),
    dateDebut: DateTime.tryParse('${j['dateDebut'] ?? ''}'),
    dateFin: DateTime.tryParse('${j['dateFin'] ?? ''}'),
    dateCreation: DateTime.tryParse('${j['dateCreation'] ?? ''}'),
    competences: _maps(j['competences'])
        .map(BesoinCompetence.fromJson)
        .toList(),
    regionId: _texte(j['regionId']),
    regionNom: _texte(j['regionNom']),
    communeId: _texte(j['communeId']),
    communeNom: _texte(j['communeNom']),
  );
}

/// Saisie d'un besoin (création ou modification).
class BesoinSaisie {
  const BesoinSaisie({
    required this.titre,
    this.description,
    required this.statut,
    this.dateDebut,
    this.dateFin,
    required this.competences,
    this.regionId,
    this.communeId,
  });
  final String titre;
  final String? description;
  final StatutBesoin statut;
  final DateTime? dateDebut;
  final DateTime? dateFin;
  final List<BesoinCompetence> competences;
  final String? regionId;
  final String? communeId;

  static String? _jour(DateTime? d) => d == null
      ? null
      : '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Map<String, dynamic> toJson(String organisationId) => {
    'organisationId': organisationId,
    'titre': titre.trim(),
    'description': _texte(description),
    'statut': statut.apiCode,
    'dateDebut': _jour(dateDebut),
    'dateFin': _jour(dateFin),
    'competences': [for (final c in competences) c.toJson()],
    'regionId': regionId,
    'communeId': communeId,
  };
}

/// Talent suggéré pour un besoin : score sur 100, pondéré compétences 40, vérification 30, proximité 20,
/// expérience 10 (cahier des charges v2.0, §4.5). Le talent reste anonyme.
class CorrespondanceTalent {
  const CorrespondanceTalent({
    required this.talentId,
    required this.talent,
    required this.score,
    this.statut,
    this.correspondantes = const [],
    this.manquantes = const [],
    this.explication,
    this.scoreCompetences = 0,
    this.scoreVerification = 0,
    this.scoreProximite = 0,
    this.scoreExperience = 0,
  });

  final String talentId;
  final TalentSummary? talent;
  final int score;
  final String? statut;
  final List<String> correspondantes;
  final List<String> manquantes;
  final String? explication;
  final int scoreCompetences;
  final int scoreVerification;
  final int scoreProximite;
  final int scoreExperience;

  factory CorrespondanceTalent.fromJson(Map<String, dynamic> j) {
    final t = j['talent'];
    return CorrespondanceTalent(
      talentId: (j['talentId'] ?? '').toString(),
      talent: t is Map
          ? TalentSummary.fromJson(Map<String, dynamic>.from(t))
          : null,
      score: (j['score'] as num?)?.toInt() ?? 0,
      statut: _texte(j['statut']),
      correspondantes: _codes(j['competencesCorrespondantes']),
      manquantes: _codes(j['competencesManquantes']),
      explication: _texte(j['explication']),
      scoreCompetences: (j['scoreCompetences'] as num?)?.toInt() ?? 0,
      scoreVerification: (j['scoreVerification'] as num?)?.toInt() ?? 0,
      scoreProximite: (j['scoreProximite'] as num?)?.toInt() ?? 0,
      scoreExperience: (j['scoreExperience'] as num?)?.toInt() ?? 0,
    );
  }
}

enum StatutDocument {
  enAttente('EN_ATTENTE', 'En vérification'),
  valide('VALIDE', 'Validé'),
  rejete('REJETE', 'Refusé');

  const StatutDocument(this.apiCode, this.label);
  final String apiCode;
  final String label;

  static StatutDocument fromApi(Object? v) => values.firstWhere(
    (e) => e.apiCode == v?.toString(),
    orElse: () => StatutDocument.enAttente,
  );
}

/// Pièce justificative déposée par l'organisation.
class DocumentOrganisation {
  const DocumentOrganisation({
    required this.id,
    required this.type,
    required this.typeLibelle,
    required this.nomFichier,
    required this.statut,
    this.commentaire,
    this.dateDepot,
    this.tailleOctets,
  });
  final String id;
  final String type;
  final String typeLibelle;
  final String nomFichier;
  final StatutDocument statut;
  final String? commentaire;
  final DateTime? dateDepot;
  final int? tailleOctets;

  factory DocumentOrganisation.fromJson(Map<String, dynamic> j) =>
      DocumentOrganisation(
        id: (j['id'] ?? '').toString(),
        type: (j['typeDocument'] ?? '').toString(),
        typeLibelle:
            (j['typeDocumentLibelle'] ?? j['typeDocument'] ?? 'Document')
                .toString(),
        nomFichier: (j['nomFichier'] ?? '').toString(),
        statut: StatutDocument.fromApi(j['statut']),
        commentaire: _texte(j['commentaire']),
        dateDepot: DateTime.tryParse('${j['dateDepot'] ?? ''}'),
        tailleOctets: (j['tailleOctets'] as num?)?.toInt(),
      );
}

/// Pièces exigées (obligatoires) et conseillées pour un type d'organisation.
class ExigencesDocuments {
  const ExigencesDocuments({required this.libelles});

  /// Code de pièce → libellé officiel.
  final Map<String, String> libelles;

  String libelle(String code) => libelles[code] ?? code;

  factory ExigencesDocuments.fromJson(Object? data) {
    final libelles = <String, String>{};
    for (final type in _maps(data)) {
      for (final cle in const ['obligatoires', 'conseillees']) {
        for (final d in _maps(type[cle])) {
          libelles[(d['code'] ?? '').toString()] =
              (d['libelle'] ?? d['code'] ?? '').toString();
        }
      }
    }
    return ExigencesDocuments(libelles: libelles);
  }
}
