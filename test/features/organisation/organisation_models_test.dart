import 'package:flutter_test/flutter_test.dart';
import 'package:mlc_mobile/app/router/app_shell.dart';
import 'package:mlc_mobile/features/competences/domain/citoyen_competence.dart';
import 'package:mlc_mobile/features/organisation/domain/organisation_models.dart';

void main() {
  final profil = OrganisationProfil.fromJson(const {
    'id': 'org-1',
    'nom': 'Sahel Énergies',
    'statut': 'EN_ATTENTE',
    'typeOrganisation': 'ENTREPRISE',
    'formeJuridique': 'SARL',
    'dateCreation': '2019-03-01',
    'numeroInps': 'INPS-77',
    'numeroRccm': 'MA.BKO.2019.B.1',
    'nif': 'N1',
    'communeId': 'c-1',
    'responsableNom': 'A. Traoré',
    'documentsManquants': ['NIF'],
  });

  test('une organisation en attente ne peut pas publier', () {
    expect(profil.statut, StatutOrganisation.enAttente);
    expect(profil.peutPublier, isFalse);
    expect(profil.type, TypeOrganisation.entreprise);
  });

  test('la modification du profil renvoie les champs absents de l’écran (le serveur remplace tout)', () {
    final json = OrganisationProfilSaisie(
      base: profil,
      nom: ' Sahel Énergies SA ',
      type: TypeOrganisation.entreprise,
      communeId: 'c-1',
      responsableNom: 'A. Traoré',
      numeroRccm: 'MA.BKO.2019.B.1',
      nif: 'N1',
      sigle: '  ',
    ).toJson();
    final identite = json['identite'] as Map<String, dynamic>;
    expect(json['nom'], 'Sahel Énergies SA');
    expect(identite['formeJuridique'], 'SARL');
    expect(identite['dateCreation'], '2019-03-01');
    expect(identite['numeroInps'], 'INPS-77');
    expect(identite['typeOrganisation'], 'ENTREPRISE');
    expect(identite['sigle'], isNull, reason: 'un champ vide est envoyé à null');
  });

  test('les numéros exigés suivent le type, comme les règles du serveur', () {
    expect(TypeOrganisation.entreprise.exigeNif, isTrue);
    expect(TypeOrganisation.gie.exigeRccm, isTrue);
    expect(TypeOrganisation.gie.exigeNif, isFalse);
    expect(TypeOrganisation.ong.exigeAccordCadre, isTrue);
    expect(TypeOrganisation.collectivite.exigeActe, isTrue);
  });

  test('un besoin est envoyé avec son organisation, ses compétences et des dates ISO', () {
    final json = BesoinSaisie(
      titre: ' Électriciens ',
      statut: StatutBesoin.ouvert,
      dateDebut: DateTime(2026, 12, 7),
      competences: const [
        BesoinCompetence(competenceId: 'k1', competenceNom: 'PV', niveauMinimum: Niveau.intermediaire, quantite: 3),
      ],
    ).toJson('org-1');
    expect(json['organisationId'], 'org-1');
    expect(json['titre'], 'Électriciens');
    expect(json['statut'], 'OUVERT');
    expect(json['dateDebut'], '2026-12-07');
    expect(json['dateFin'], isNull);
    expect(json['competences'], [
      {'competenceId': 'k1', 'niveauMinimum': 'INTERMEDIAIRE', 'quantite': 3},
    ]);
  });

  test('un besoin sans zone vaut pour tout le Mali et compte ses postes', () {
    final b = Besoin.fromJson(const {
      'id': 'b',
      'titre': 't',
      'statut': 'BROUILLON',
      'competences': [
        {'competenceId': 'a', 'competenceNom': 'A', 'niveauMinimum': 'EXPERT', 'quantite': 2},
        {'competenceId': 'b', 'competenceNom': 'B', 'niveauMinimum': 'DEBUTANT', 'quantite': 1},
      ],
    });
    expect(b.zone, 'Tout le Mali');
    expect(b.postes, 3);
    expect(b.competences.first.niveauMinimum, Niveau.expert);
  });

  test('une correspondance lit le détail du score et le talent anonyme', () {
    final c = CorrespondanceTalent.fromJson(const {
      'talentId': 't-1',
      'score': 86,
      'competencesCorrespondantes': ['PV'],
      'competencesManquantes': [],
      'scoreCompetences': 100,
      'scoreVerification': 80,
      'scoreProximite': 75,
      'scoreExperience': 60,
      'talent': {'id': 't-1', 'communeNom': 'Kati', 'regionNom': 'Koulikoro'},
    });
    expect(c.score, 86);
    expect(c.scoreProximite, 75);
    expect(c.talent?.communeName, 'Kati');
  });

  test('l’organisation a un onglet Besoins, l’agent garde trois onglets', () {
    expect(ongletsPour('ORGANISATION', 0).map((t) => t.$2), contains('/organisation/besoins'));
    expect(ongletsPour('AGENT_TERRAIN', 0), hasLength(3));
  });
}
