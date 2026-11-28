import 'package:flutter_test/flutter_test.dart';
import 'package:mlc_mobile/features/mise_en_relation/domain/mise_en_relation_models.dart';

void main() {
  // Règle v2.0 (§4.5) : l'organisation est nommée ; le talent reste un pseudonyme et ses coordonnées
  // ne sont jamais montrées avant son accord (même si une réponse les contenait par erreur).
  test('pending relation shows the organisation, keeps the talent pseudonym and hides coordinates', () {
    final relation = MiseEnRelation.fromJson({
      'id': 'request-1',
      'demandeurId': 'user-1',
      'demandeurNomComplet': 'Solaire Mali SA',
      'destinataireId': 'user-2',
      'destinataireNomComplet': 'Profil-1a2b3c4d',
      'statut': 'EN_ATTENTE',
      'telephone': '+223 70 00 00 00',
      'email': 'person@example.invalid',
      'message': 'Échange souhaité',
      'dateDemande': '2026-05-10T10:00:00Z',
    });

    expect(relation.senderName, 'Solaire Mali SA');
    expect(relation.recipientName, 'Profil-1a2b3c4d');
    expect(relation.contact, isNull);
  });

  test(
    'accepted relation exposes only coordinates present in server response',
    () {
      final relation = MiseEnRelation.fromJson({
        'id': 'request-2',
        'demandeurId': 'user-1',
        'demandeurNomComplet': 'Nom demandeur',
        'destinataireId': 'user-2',
        'destinataireNomComplet': 'Nom destinataire',
        'statut': 'ACCEPTEE',
        'telephone': '+223 70 00 00 00',
        'message': 'Échange souhaité',
        'dateDemande': '2026-05-10T10:00:00Z',
      });

      expect(relation.senderName, 'Nom demandeur');
      expect(relation.contact?.telephone, '+223 70 00 00 00');
      expect(relation.contact?.email, isNull);
    },
  );

  test('accepted relation reads the v2.0 coordinate fields', () {
    final relation = MiseEnRelation.fromJson({
      'id': 'request-3',
      'demandeurId': 'org-1',
      'destinataireId': 'user-2',
      'destinataireNomComplet': 'Awa Traoré',
      'statut': 'ACCEPTEE',
      'destinataireTelephone': '+22370000000',
      'destinataireEmail': 'awa@example.invalid',
      'message': 'Mission',
      'dateDemande': '2026-11-25T10:00:00',
    });
    expect(relation.contact?.telephone, '+22370000000');
    expect(relation.contact?.email, 'awa@example.invalid');
  });
}
