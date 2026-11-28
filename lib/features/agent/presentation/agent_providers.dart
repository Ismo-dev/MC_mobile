import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:mlc_mobile/core/network/dio_provider.dart';
import 'package:mlc_mobile/features/agent/data/agent_repository.dart';

final agentRepositoryProvider = Provider(
  (ref) => AgentRepository(ref.watch(dioProvider)),
);

/// Inscription faite pendant la session de l'agent (aucune liste n'est servie par l'API).
class InscriptionDuJour {
  const InscriptionDuJour({
    required this.nomComplet,
    required this.enrolement,
    required this.date,
  });
  final String nomComplet;
  final Enrolement enrolement;
  final DateTime date;

  InscriptionDuJour avec(Enrolement e) =>
      InscriptionDuJour(nomComplet: nomComplet, enrolement: e, date: date);
}

/// Inscriptions de la session, la plus récente en premier. Gardées en mémoire seulement :
/// aucune donnée personnelle des citoyens n'est stockée sur le téléphone de l'agent.
final inscriptionsDuJourProvider = StateProvider<List<InscriptionDuJour>>(
  (ref) => const [],
);

void retenirInscription(WidgetRef ref, InscriptionDuJour inscription) {
  final notifier = ref.read(inscriptionsDuJourProvider.notifier);
  notifier.state = [
    inscription,
    for (final i in notifier.state)
      if (i.enrolement.utilisateurId != inscription.enrolement.utilisateurId) i,
  ];
}
