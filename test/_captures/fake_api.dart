import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:mlc_mobile/core/network/dio_provider.dart';

/// Faux serveur pour le banc de captures : répond aux appels du citoyen avec des données réalistes.
/// Les chemins sont comparés par préfixe (le plus long gagne).
const _uid = 'c0ffee00-0000-4000-8000-000000000001';
const _cc1 = 'cc-couture';
const _cc2 = 'cc-2';
const _cc3 = 'cc-cuisine';

final _now = DateTime(2026, 11, 20);
String _d(int joursAvant) =>
    _now.subtract(Duration(days: joursAvant)).toIso8601String();

final Map<String, Object> _routes = {
  '/api/v1/citoyens/me': {
    'id': _uid,
    'nom': 'Traoré',
    'prenom': 'Aminata',
    'sexe': 'FEMME',
    'codePasseport': 'MC-7K4P-29',
    'disponibilite': 'DISPONIBLE',
    'commune': {
      'id': 'com-4',
      'nom': 'Commune IV',
      'regionId': 'reg-bko',
      'regionNom': 'District de Bamako',
    },
    'quartierVillageNom': 'Lafiabougou',
  },
  '/api/v1/citoyens/$_uid/competences': [
    {
      'id': _cc1,
      'competenceId': 'k-couture',
      'competenceNom': 'Couture et retouche de vêtements',
      'secteurNom': 'Textile et habillement',
      'niveau': 'EXPERT',
      'etat': 'VALIDEE',
      'dateDeclaration': _d(120),
      'parcours': 'INFORMEL',
      'nombrePreuves': 3,
    },
    {
      'id': _cc2,
      'competenceId': 'k-solaire',
      'competenceNom': 'Installation de panneaux solaires',
      'secteurNom': 'Énergie',
      'niveau': 'INTERMEDIAIRE',
      'etat': 'EN_COURS',
      'dateDeclaration': _d(30),
      'parcours': 'FORMEL',
      'nombrePreuves': 1,
    },
    {
      'id': _cc3,
      'competenceId': 'k-cuisine',
      'competenceNom': 'Cuisine et restauration',
      'secteurNom': 'Hôtellerie et restauration',
      'niveau': 'DEBUTANT',
      'etat': 'NON_VERIFIEE',
      'dateDeclaration': _d(4),
      'parcours': 'INFORMEL',
      'nombrePreuves': 0,
    },
  ],
  '/api/v1/notifications/utilisateur/$_uid/non-lues': [
    {
      'id': 'n1',
      'destinataireId': 'nd1',
      'titre': 'Compétence validée',
      'message': 'Votre compétence « Couture » a été validée par le centre CFP Bamako.',
      'type': 'VALIDATION',
      'dateCreation': _d(1),
      'lu': false,
    },
  ],
  '/api/v1/notifications/utilisateur/$_uid': [
    {
      'id': 'n1',
      'destinataireId': 'nd1',
      'titre': 'Compétence validée',
      'message': 'Votre compétence « Couture » a été validée par le centre CFP Bamako.',
      'type': 'VALIDATION',
      'dateCreation': _d(1),
      'lu': false,
    },
    {
      'id': 'n2',
      'destinataireId': 'nd2',
      'titre': 'Une organisation veut vous contacter',
      'message': 'Atelier Sahel Mode souhaite échanger avec vous.',
      'type': 'MISE_EN_RELATION',
      'dateCreation': _d(3),
      'lu': true,
    },
    {
      'id': 'n3',
      'destinataireId': 'nd3',
      'titre': 'Nouvelle formation près de chez vous',
      'message': 'Formation gratuite en installation solaire à Kati.',
      'type': 'OPPORTUNITE',
      'dateCreation': _d(6),
      'lu': true,
    },
  ],
  '/api/v1/opportunites/pour-moi': [
    for (final (i, o) in _opportunites.indexed)
      {
        'opportunite': o,
        'proximite': ['COMMUNE', 'NATIONALE', 'REGION'][i],
        'dejaPostule': i == 1,
        'statutCandidature': i == 1 ? 'EN_ATTENTE' : null,
      },
  ],
  '/api/v1/opportunites': _opportunites,
  '/api/v1/citoyens/$_uid/experiences': [
    {
      'id': 'e1',
      'titre': 'Couturière',
      'entreprise': 'Atelier Sahel Mode',
      'description': 'Confection de tenues sur mesure et retouches.',
      'dateDebut': '2019-03-01',
      'enCours': true,
      'competences': [
        {
          'citoyenCompetenceId': _cc1,
          'competenceNom': 'Couture et retouche de vêtements',
        },
      ],
    },
    {
      'id': 'e2',
      'titre': 'Aide-installatrice solaire',
      'entreprise': 'Soleil du Mali',
      'dateDebut': '2017-01-01',
      'dateFin': '2018-12-31',
      'enCours': false,
      'competences': [],
    },
  ],
  '/api/v1/citoyens/$_uid/portfolio': [
    {
      'id': 'p1',
      'titre': 'Robe de cérémonie en bazin',
      'description': 'Broderie main, coupe sur mesure.',
      'dateRealisation': '2026-08-14',
      'medias': [],
    },
    {
      'id': 'p2',
      'titre': 'Installation solaire d’une boutique',
      'description': '4 panneaux, batterie 200 Ah.',
      'dateRealisation': '2026-05-02',
      'medias': [],
    },
  ],
  '/api/v1/citoyens/$_uid/validations': [
    {
      'id': 'v1',
      'type': 'VALIDATION_PRATIQUE',
      'statut': 'APPROUVEE',
      'citoyenCompetenceId': _cc1,
      'competenceNom': 'Couture et retouche de vêtements',
      'validateurLabel': 'CFP Bamako',
      'dateDemande': _d(40),
      'dateDecision': _d(20),
    },
    {
      'id': 'v2',
      'type': 'DIPLOME_VERIFIE',
      'statut': 'EN_ATTENTE',
      'citoyenCompetenceId': _cc2,
      'competenceNom': 'Installation de panneaux solaires',
      'validateurLabel': 'Centre Songhaï',
      'dateDemande': _d(5),
    },
  ],
  '/api/v1/citoyen-competences/$_cc1/preuves': _preuves,
  '/api/v1/citoyen-competences/$_cc2/preuves': _preuves.take(1).toList(),
  '/api/v1/citoyen-competences/$_cc3/preuves': <Object>[],
  '/api/v1/demandes-mise-en-relation/mes-demandes': [
    {
      'id': 'r1',
      'demandeurId': 'org1',
      'destinataireId': _uid,
      'message': 'Bonjour, nous cherchons une couturière expérimentée pour un contrat de 3 mois.',
      'statut': 'EN_ATTENTE',
      'dateDemande': _d(2),
      'demandeurNomComplet': 'Atelier Sahel Mode',
    },
    {
      'id': 'r2',
      'demandeurId': 'org2',
      'destinataireId': _uid,
      'message': 'Mission d’installation solaire à Ségou.',
      'statut': 'ACCEPTEE',
      'dateDemande': _d(15),
      'dateReponse': _d(14),
      'demandeurNomComplet': 'Soleil du Mali',
      'destinataireTelephone': '76001234',
    },
  ],
  '/api/v1/citoyens/$_uid/experiences/e1': {
    'id': 'e1',
    'titre': 'Couturière',
    'entreprise': 'Atelier Sahel Mode',
    'description': 'Confection de tenues sur mesure et retouches. Gestion des commandes et des essayages.',
    'dateDebut': '2019-03-01',
    'enCours': true,
    'competences': [
      {
        'citoyenCompetenceId': _cc1,
        'competenceNom': 'Couture et retouche de vêtements',
      },
    ],
  },
  '/api/v1/citoyens/$_uid/portfolio/p1': {
    'id': 'p1',
    'titre': 'Robe de cérémonie en bazin',
    'description':
        'Broderie main, coupe sur mesure, réalisée en 5 jours pour un mariage.',
    'dateRealisation': '2026-08-14',
    'medias': [],
  },
  '/api/v1/preuves/pr1': {
    'id': 'pr1',
    'type': 'ATTESTATION_EMPLOYEUR',
    'citoyenCompetenceId': _cc1,
    'competenceNom': 'Couture et retouche de vêtements',
    'date': _d(60),
    'fichierNom': 'attestation-sahel-mode.pdf',
    'statut': 'APPROUVEE',
  },
  '/api/v1/validations/v1': {
    'id': 'v1',
    'type': 'VALIDATION_PRATIQUE',
    'statut': 'APPROUVEE',
    'citoyenCompetenceId': _cc1,
    'competenceNom': 'Couture et retouche de vêtements',
    'validateurLabel': 'CFP Bamako',
    'dateDemande': _d(40),
    'dateDecision': _d(20),
    'commentaire': 'Très bonne maîtrise des finitions.',
  },
  '/api/v1/demandes-mise-en-relation/r1': {
    'id': 'r1',
    'demandeurId': 'org1',
    'destinataireId': _uid,
    'message': 'Bonjour, nous cherchons une couturière expérimentée pour un contrat de 3 mois à Bamako.',
    'statut': 'EN_ATTENTE',
    'dateDemande': _d(2),
    'demandeurNomComplet': 'Atelier Sahel Mode',
  },
  '/api/v1/talents/t1': {
    'resume': {
      'id': 't1',
      'regionNom': 'District de Bamako',
      'communeNom': 'Commune IV',
      'disponibilite': 'DISPONIBLE',
      'nbValidations': 1,
      'nbPreuves': 3,
      'aPortfolio': true,
      'competences': [
        {
          'competenceNom': 'Couture et retouche de vêtements',
          'niveau': 'EXPERT',
          'validee': true,
          'aPreuve': true,
        },
        {
          'competenceNom': 'Broderie',
          'niveau': 'INTERMEDIAIRE',
          'validee': false,
          'aPreuve': true,
        },
      ],
    },
    'portfolio': [
      {'titre': 'Robe de cérémonie en bazin'},
      {'titre': 'Uniformes scolaires (série de 40)'},
    ],
  },
  '/api/v1/talents/recherche': {
    'content': [
      {
        'id': 't1',
        'identifiantAnonyme': 'T-48K2',
        'regionNom': 'District de Bamako',
        'communeNom': 'Commune IV',
        'disponibilite': 'DISPONIBLE',
        'competences': [
          {
            'competenceNom': 'Couture et retouche de vêtements',
            'niveau': 'EXPERT',
            'validee': true,
            'aPreuve': true,
          },
        ],
      },
      {
        'id': 't2',
        'identifiantAnonyme': 'T-91Q7',
        'regionNom': 'Ségou',
        'disponibilite': 'EN_APPRENTISSAGE',
        'competences': [
          {
            'competenceNom': 'Couture et retouche de vêtements',
            'niveau': 'INTERMEDIAIRE',
            'validee': false,
            'aPreuve': true,
          },
        ],
      },
    ],
  },
  '/api/v1/tests-numeriques/competence/k-solaire': [_testSolaire],
  '/api/v1/tests-numeriques/competence/k-couture': [
    {
      'id': 'test-couture-01',
      'titre': 'Couture : bases de la coupe',
      'description': 'Mesures, patrons et finitions.',
      'competenceId': 'k-couture',
      'competenceNom': 'Couture et retouche de vêtements',
      'dureeMinutes': 10,
      'nombreQuestions': 8,
    },
  ],
  '/api/v1/tests-numeriques/competence/k-cuisine': <Object>[],
  '/api/v1/tests-numeriques/test-solaire-01': _testSolaire,
  '/api/v1/tests-numeriques/resultats/citoyen/$_uid': [
    {
      'id': 'res1',
      'testId': 'test-couture-01',
      'score': 87.5,
      'reussi': true,
      'datePassage': _d(12),
    },
  ],
  '/api/v1/admin/dashboard': {
    'citoyens': 12480,
    'organisations': 214,
    'validations': 37,
    'tests': 18,
  },
  '/api/v1/admin/users': [
    {'id': 'u1', 'role': 'CITOYEN', 'actif': true, 'telephone': '76001234'},
    {
      'id': 'u2',
      'role': 'ORGANISATION',
      'actif': true,
      'email': 'contact@sahel-energies.ml',
    },
    {
      'id': 'u3',
      'role': 'EVALUATEUR',
      'actif': false,
      'email': 'b.diarra@cfp-bamako.ml',
    },
  ],
  '/api/v1/admin/validations': [
    {
      'id': 'av1',
      'type': 'DIPLOME_VERIFIE',
      'libelle': 'Installation de panneaux solaires — Aminata Traoré',
      'statut': 'EN_ATTENTE',
    },
    {
      'id': 'av2',
      'type': 'VALIDATION_PRATIQUE',
      'libelle': 'Couture — Fatoumata Coulibaly',
      'statut': 'APPROUVEE',
    },
  ],
  '/api/v1/admin/organisations': [
    {
      'id': 'ao1',
      'nom': 'Sahel Énergies SARL',
      'statut': 'EN_ATTENTE',
      'email': 'contact@sahel-energies.ml',
      'description': 'Installation solaire, Kati.',
    },
    {
      'id': 'ao2',
      'nom': 'Atelier Sahel Mode',
      'statut': 'APPROUVEE',
      'email': 'atelier@sahelmode.ml',
    },
  ],
  '/api/v1/admin/tests-numeriques': [
    {
      'id': 'at1',
      'competenceId': 'k-solaire',
      'titre': 'Sécurité des installations solaires',
      'description': '6 questions',
      'statut': 'PUBLIE',
      'questions': [],
    },
    {
      'id': 'at2',
      'competenceId': 'k-couture',
      'titre': 'Couture : bases de la coupe',
      'description': '8 questions',
      'statut': 'BROUILLON',
      'questions': [],
    },
  ],
  '/api/v1/admin/opportunites': _opportunites,
  '/api/v1/admin/competences': [
    {'id': 'k1', 'nom': 'Installation photovoltaïque'},
    {'id': 'k2', 'nom': 'Couture et retouche de vêtements'},
  ],
  '/api/v1/categories-opportunites': [
    {'id': 'cat1', 'nom': 'Formation professionnelle'},
    {'id': 'cat2', 'nom': 'Bourse d’études'},
  ],
  '/api/v1/evaluateur/mes-centres': [
    {
      'id': 'd1',
      'centreId': 'c1',
      'nomCentre': 'CFP Bamako',
      'specialite': 'Textile',
      'actif': true,
    },
  ],
  '/api/v1/evaluateur/demandes': [
    {
      'id': 'de1',
      'citoyenPrenom': 'Aminata',
      'citoyenNom': 'Traoré',
      'competenceNom': 'Couture et retouche de vêtements',
      'dateDemande': _d(3),
      'centreNom': 'CFP Bamako',
      'niveauCompetence': 'EXPERT',
      'type': 'VALIDATION_PRATIQUE',
      'preuveTitre': 'Attestation d’employeur',
    },
    {
      'id': 'de2',
      'citoyenPrenom': 'Moussa',
      'citoyenNom': 'Keïta',
      'competenceNom': 'Broderie',
      'dateDemande': _d(6),
      'centreNom': 'CFP Bamako',
      'niveauCompetence': 'INTERMEDIAIRE',
      'type': 'PORTFOLIO_MEDIA',
    },
  ],
  '/api/v1/centre-admin/mon-centre': {
    'id': 'c1',
    'nom': 'CFP Bamako',
    'communeNom': 'Commune III',
  },
  '/api/v1/centre-admin/citoyens': [
    {'id': 'ci1', 'prenom': 'Bakary', 'nom': 'Diarra'},
    {'id': 'ci2', 'prenom': 'Awa', 'nom': 'Sidibé'},
  ],
  '/api/v1/centre-admin/evaluateurs': [
    {
      'citoyenId': 'ci1',
      'prenomCitoyen': 'Bakary',
      'nomCitoyen': 'Diarra',
      'specialite': 'Textile',
      'actif': true,
    },
  ],
  '/api/v1/utilisateurs/$_uid': {
    'id': _uid,
    'telephone': '76001234',
    'email': 'aminata.traore@exemple.ml',
  },
  '/api/v1/communes/region/reg-bko': [
    {
      'id': 'com-3',
      'nom': 'Commune III',
      'regionId': 'reg-bko',
      'regionNom': 'District de Bamako',
    },
    {
      'id': 'com-4',
      'nom': 'Commune IV',
      'regionId': 'reg-bko',
      'regionNom': 'District de Bamako',
    },
  ],
  '/api/v1/communes/com-4/quartiers': [
    {'id': 'q1', 'nom': 'Lafiabougou'},
    {'id': 'q2', 'nom': 'Hamdallaye'},
  ],
  '/api/v1/utilisateurs/me/preferences': {
    'lowDataMode': true,
    'notificationsEnabled': true,
  },
  '/api/v1/citoyens/me/localisation': {
    'communeId': 'com-4',
    'communeNom': 'Commune IV',
    'regionNom': 'District de Bamako',
    'source': 'DECLAREE',
    'confirmeeLe': _d(30),
    'gpsConsenti': false,
  },
  '/api/v1/parcours-validation/competences/cc-3': {
    'citoyenCompetenceId': 'cc-3',
    'competenceNom': 'Cuisine et restauration',
    'statut': 'DECLAREE',
    'enAttenteEvaluation': false,
    'recommandee': 'PRATIQUE_CENTRE',
    'message': 'Appris sur le terrain : une évaluation pratique dans un centre proche est la voie la plus simple.',
    'modalites': [
      {
        'modalite': 'PRATIQUE_CENTRE',
        'libelle': 'Évaluation pratique au centre',
        'description': 'Un évaluateur vous voit travailler.',
        'disponible': true,
        'recommandee': true,
        'centres': [
          {
            'id': 'c1',
            'nom': 'CFP Bamako',
            'adresse': 'Commune III',
            'proximiteLibelle': 'Dans votre région',
          },
        ],
      },
      {
        'modalite': 'PORTFOLIO_MEDIA',
        'libelle': 'Évaluation sur portfolio',
        'description': 'Photos ou vidéos de vos plats.',
        'disponible': true,
        'recommandee': false,
      },
      {
        'modalite': 'DOCUMENTAIRE',
        'libelle': 'Diplôme ou attestation',
        'description': 'Si vous avez un document.',
        'disponible': false,
        'recommandee': false,
        'raison': 'Aucun diplôme déclaré.',
      },
    ],
  },
  '/api/v1/regions': [
    {'id': 'reg-bko', 'nom': 'District de Bamako'},
    {'id': 'reg-kkr', 'nom': 'Koulikoro'},
    {'id': 'reg-sgu', 'nom': 'Ségou'},
  ],
};

final _testSolaire = {
  'id': 'test-solaire-01',
  'titre': 'Sécurité des installations solaires',
  'description': 'Vérifiez vos connaissances sur la pose et la protection d’une installation photovoltaïque.',
  'competenceId': 'k-solaire',
  'competenceNom': 'Installation de panneaux solaires',
  'dureeMinutes': 8,
  'nombreQuestions': 6,
};

final _opportunites = [
  {
    'id': 'o1',
    'titre': 'Formation gratuite : installation solaire',
    'description': 'Six semaines de formation pratique, avec kit offert.',
    'type': 'FORMATION_GRATUITE',
    'statut': 'PUBLIEE',
    'datePublication': _d(2),
    'dateExpiration': _now.add(const Duration(days: 20)).toIso8601String(),
    'categorieNom': 'Énergie',
    'regionNom': 'Koulikoro',
    'communeNom': 'Kati',
    'localite': 'Kati',
  },
  {
    'id': 'o2',
    'titre': 'Bourse d’installation pour artisanes',
    'description': 'Jusqu’à 500 000 FCFA pour ouvrir ou équiper un atelier.',
    'type': 'BOURSE',
    'statut': 'PUBLIEE',
    'datePublication': _d(5),
    'dateExpiration': _now.add(const Duration(days: 45)).toIso8601String(),
    'categorieNom': 'Artisanat',
    'localite': 'Tout le Mali',
  },
  {
    'id': 'o3',
    'titre': 'Programme d’insertion des jeunes',
    'description': 'Accompagnement vers un premier emploi dans le BTP.',
    'type': 'INSERTION',
    'statut': 'PUBLIEE',
    'datePublication': _d(9),
    'categorieNom': 'BTP',
    'regionNom': 'District de Bamako',
    'localite': 'Bamako',
  },
];

final _preuves = [
  {
    'id': 'pr1',
    'type': 'ATTESTATION_EMPLOYEUR',
    'citoyenCompetenceId': _cc1,
    'competenceNom': 'Couture et retouche de vêtements',
    'date': _d(60),
    'fichierNom': 'attestation-sahel-mode.pdf',
    'statut': 'APPROUVEE',
  },
  {
    'id': 'pr2',
    'type': 'PORTFOLIO',
    'citoyenCompetenceId': _cc1,
    'competenceNom': 'Couture et retouche de vêtements',
    'date': _d(58),
    'fichierNom': 'robe-bazin.jpg',
    'statut': 'APPROUVEE',
  },
  {
    'id': 'pr3',
    'type': 'CERTIFICAT',
    'citoyenCompetenceId': _cc1,
    'competenceNom': 'Couture et retouche de vêtements',
    'date': _d(10),
    'fichierNom': 'certificat-cfp.pdf',
    'statut': 'EN_ATTENTE',
  },
];

class _FakeAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions o,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = Uri.parse(o.path).path;
    Object? data;
    var best = -1;
    for (final e in _routes.entries) {
      if (path == e.key && e.key.length > best) {
        data = e.value;
        best = e.key.length;
      }
    }
    if (data == null) {
      return ResponseBody.fromString(
        '{"message":"absent du faux serveur"}',
        404,
        headers: _json,
      );
    }
    return ResponseBody.fromString(jsonEncode(data), 200, headers: _json);
  }

  static const _json = {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  };

  @override
  void close({bool force = false}) {}
}

/// Remplace le client HTTP de l'application par le faux serveur.
final List<Override> overridesCitoyen = [
  dioProvider.overrideWith((ref) {
    final dio = Dio(BaseOptions(baseUrl: 'http://faux'));
    dio.httpClientAdapter = _FakeAdapter();
    return dio;
  }),
];
