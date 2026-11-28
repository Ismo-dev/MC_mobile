import 'package:dio/dio.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:mlc_mobile/features/agent/data/agent_repository.dart';
import 'package:mlc_mobile/features/agent/presentation/agent_providers.dart';
import 'package:mlc_mobile/features/organisation/data/organisation_repository.dart';
import 'package:mlc_mobile/features/organisation/domain/organisation_models.dart';
import 'package:mlc_mobile/features/organisation/presentation/organisation_providers.dart';

/// Données fictives des espaces organisation et agent, pour le banc de captures.
class FakeOrganisationRepository extends OrganisationRepository {
  FakeOrganisationRepository() : super(Dio());

  static final profil = OrganisationProfil.fromJson(const {
    'id': 'org-1',
    'nom': 'Sahel Énergies SARL',
    'description': 'Installation et maintenance de systèmes solaires dans la région de Koulikoro.',
    'statut': 'APPROUVEE',
    'typeOrganisation': 'ENTREPRISE',
    'sigle': 'SE',
    'secteurActivite': 'Énergie solaire',
    'effectif': 24,
    'numeroRccm': 'MA.BKO.2019.B.1234',
    'nif': '084512369X',
    'telephone': '76 00 12 34',
    'utilisateurEmail': 'contact@sahel-energies.ml',
    'adresse': 'Rue 312, ACI 2000',
    'communeId': 'c-1',
    'communeNom': 'Commune IV',
    'regionId': 'r-1',
    'regionNom': 'Bamako',
    'responsableNom': 'Aminata Traoré',
    'responsableFonction': 'Gérante',
    'documentsObligatoires': ['RCCM', 'NIF'],
    'documentsConseilles': ['STATUTS', 'ATTESTATION_INPS'],
    'documentsManquants': ['NIF'],
    'nombreDocuments': 1,
    'dossierComplet': false,
  });

  static final besoinsFictifs = [
    Besoin.fromJson(const {
      'id': 'b-1',
      'titre': '3 électriciens solaires pour un chantier à Kati',
      'description': 'Pose de 40 kits solaires dans des écoles. Mission de 6 semaines, transport assuré.',
      'statut': 'OUVERT',
      'dateDebut': '2026-12-07',
      'dateFin': '2027-01-18',
      'dateCreation': '2026-11-20T09:00:00',
      'regionNom': 'Koulikoro',
      'communeNom': 'Kati',
      'competences': [
        {
          'competenceId': 'k1',
          'competenceNom': 'Installation photovoltaïque',
          'niveauMinimum': 'INTERMEDIAIRE',
          'quantite': 3,
        },
        {
          'competenceId': 'k2',
          'competenceNom': 'Câblage basse tension',
          'niveauMinimum': 'DEBUTANT',
          'quantite': 1,
        },
      ],
    }),
    Besoin.fromJson(const {
      'id': 'b-2',
      'titre': 'Technicien de maintenance',
      'statut': 'BROUILLON',
      'dateCreation': '2026-11-18T09:00:00',
      'competences': [
        {
          'competenceId': 'k3',
          'competenceNom': 'Maintenance de batteries',
          'niveauMinimum': 'EXPERT',
          'quantite': 1,
        },
      ],
    }),
    Besoin.fromJson(const {
      'id': 'b-3',
      'titre': 'Commerciaux terrain',
      'statut': 'CLOTURE',
      'dateCreation': '2026-10-02T09:00:00',
      'regionNom': 'Ségou',
      'competences': [
        {
          'competenceId': 'k4',
          'competenceNom': 'Vente directe',
          'niveauMinimum': 'INTERMEDIAIRE',
          'quantite': 2,
        },
      ],
    }),
  ];

  @override
  Future<OrganisationProfil> monProfil() async => profil;

  @override
  Future<OrganisationTableauDeBord> tableauDeBord() async =>
      const OrganisationTableauDeBord(
        statut: StatutOrganisation.approuvee,
        brouillons: 1,
        ouverts: 1,
        clotures: 1,
      );

  @override
  Future<List<Besoin>> besoins() async => besoinsFictifs;

  @override
  Future<Besoin> besoin(String id) async =>
      besoinsFictifs.firstWhere((b) => b.id == id);

  @override
  Future<List<CorrespondanceTalent>> correspondances(String besoinId) async => [
    for (final (score, c, v, p, e, commune) in const [
      (86, 100, 80, 75, 60, 'Kati'),
      (71, 75, 70, 75, 50, 'Kalaban Coro'),
    ])
      CorrespondanceTalent.fromJson({
        'talentId': 't-$score',
        'score': score,
        'statut': 'FORT',
        'competencesCorrespondantes': ['Installation photovoltaïque'],
        'competencesManquantes': score < 80
            ? ['Câblage basse tension']
            : <String>[],
        'scoreCompetences': c,
        'scoreVerification': v,
        'scoreProximite': p,
        'scoreExperience': e,
        'talent': {
          'id': 't-$score',
          'communeNom': commune,
          'regionNom': 'Koulikoro',
          'disponibilite': 'IMMEDIATE',
        },
      }),
  ];

  @override
  Future<ExigencesDocuments> exigences() async =>
      ExigencesDocuments.fromJson(const [
        {
          'code': 'ENTREPRISE',
          'obligatoires': [
            {'code': 'RCCM', 'libelle': 'Immatriculation au RCCM'},
            {'code': 'NIF', 'libelle': 'Numéro d’identification fiscale (NIF)'},
          ],
          'conseillees': [
            {'code': 'STATUTS', 'libelle': 'Statuts signés'},
            {
              'code': 'ATTESTATION_INPS',
              'libelle': 'Attestation d’immatriculation à l’INPS',
            },
          ],
        },
      ]);

  @override
  Future<List<DocumentOrganisation>> mesDocuments() async => [
    DocumentOrganisation.fromJson(const {
      'id': 'd-1',
      'typeDocument': 'RCCM',
      'typeDocumentLibelle': 'Immatriculation au RCCM',
      'nomFichier': 'rccm-sahel-energies.pdf',
      'statut': 'VALIDE',
      'dateDepot': '2026-11-12T10:00:00',
    }),
  ];
}

final overridesOrganisation = <Override>[
  organisationRepositoryProvider.overrideWith(
    (ref) => FakeOrganisationRepository(),
  ),
];

final overridesAgent = <Override>[
  inscriptionsDuJourProvider.overrideWith(
    (ref) => [
      InscriptionDuJour(
        nomComplet: 'Moussa Keïta',
        date: DateTime(2026, 11, 26, 9),
        enrolement: const Enrolement(
          utilisateurId: 'u-1',
          statut: 'ACTIF',
          codeEnvoyeA: '76 •• •• 34',
        ),
      ),
      InscriptionDuJour(
        nomComplet: 'Fatoumata Coulibaly',
        date: DateTime(2026, 11, 26, 10),
        enrolement: const Enrolement(
          utilisateurId: 'u-2',
          statut: 'EN_ATTENTE_CONSENTEMENT',
          codeEnvoyeA: '66 •• •• 81',
        ),
      ),
    ],
  ),
];
