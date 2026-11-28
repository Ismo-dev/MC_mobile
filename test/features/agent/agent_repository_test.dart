import 'package:flutter_test/flutter_test.dart';
import 'package:mlc_mobile/features/agent/data/agent_repository.dart';

void main() {
  test('l’inscription assistée n’envoie pas d’e-mail vide et nettoie les champs', () {
    final json = const InscriptionAssistee(
      telephone: ' 76001234 ',
      nom: ' Keïta ',
      prenom: 'Moussa',
      email: '  ',
      sexe: Sexe.homme,
    ).toJson();
    expect(json, {
      'telephone': '76001234',
      'nom': 'Keïta',
      'prenom': 'Moussa',
      'email': null,
      'sexe': 'HOMME',
      'communeId': null,
    });
  });

  test('le consentement donné rend le compte actif', () {
    final e = Enrolement.fromJson(const {'utilisateurId': 'u', 'statut': 'ACTIF', 'codeEnvoyeA': '76••34'});
    expect(e.actif, isTrue);
    expect(Enrolement.fromJson(const {'utilisateurId': 'u', 'statut': 'EN_ATTENTE_CONSENTEMENT'}).actif, isFalse);
  });
}
