import 'package:mlc_mobile/features/tests/domain/test_numerique_models.dart';

abstract interface class TestNumeriqueRepository {
  Future<List<TestNumerique>> list({int page = 0, int size = 20});
  Future<TestNumerique> get(String id);

  /// Tests proposés pour une compétence du référentiel (avec le dernier résultat du citoyen).
  Future<List<TestNumerique>> listForCompetence(String competenceId);

  /// Démarre (ou reprend) un passage chronométré : questions tirées au hasard, échéance fixée.
  Future<SessionTest> startSession(String testId);

  /// Remet les réponses d'une session avant l'échéance ; un test réussi devient une preuve.
  Future<ResultatTest> submitSession(SessionTest session, TestAnswers answers);
  Future<List<ResultatTest>> listResults();
}
