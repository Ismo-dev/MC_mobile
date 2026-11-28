import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:mlc_mobile/features/features.dart';
import 'package:mlc_mobile/features/agent/data/agent_repository.dart';
import 'package:mlc_mobile/features/agent/presentation/agent_providers.dart';
import 'package:mlc_mobile/features/auth/domain/auth_repository.dart';
import 'package:mlc_mobile/features/auth/presentation/auth_providers.dart';

import 'package:mlc_mobile/app/router/app_shell.dart';
import 'package:mlc_mobile/core/widgets/app_nav_bar.dart';

import 'package:mlc_mobile/features/tests/domain/test_numerique_models.dart';
import 'package:mlc_mobile/features/tests/presentation/test_numerique_providers.dart';

import 'captures_test.dart';
import 'fakes_espaces.dart';

class _Verif extends VerificationNotifier {
  _Verif(this.v);
  final VerificationEnCours v;
  @override
  VerificationEnCours? build() => v;
}

final captures = <String, Capture>{
  'experiences': Capture((_) => const ExperiencesListScreen()),
  'expdetail': Capture((_) => const ExperienceDetailScreen(id: 'e1')),
  'expform': Capture((_) => const ExperienceFormScreen()),
  'portfolio': Capture((_) => const PortfolioListScreen()),
  'portdetail': Capture((_) => const PortfolioDetailScreen(id: 'p1')),
  'portform': Capture((_) => const PortfolioFormScreen()),
  'preuvedetail': Capture((_) => const PreuveDetailScreen(id: 'pr1')),
  'valdetail': Capture((_) => const ValidationDetailScreen(id: 'v1')),
  'valhisto': Capture((_) => const ValidationsHistoryScreen()),
  'notifdetail': Capture((_) => const NotificationDetailScreen(id: 'nd1')),
  'offredetail': Capture((_) => const OpportuniteDetailScreen(id: 'o1')),
  'relationdetail': Capture((_) => const RelationDetailScreen(id: 'r1')),
  'talentprofil': Capture(
    (_) => const TalentProfileScreen(id: 't1'),
    role: 'ORGANISATION',
  ),
  'cv': Capture((_) => const CvScreen()),
  'compte': Capture((_) => const AccountSettingsScreen()),
  'lieuconsent': Capture((_) => const LocationSettingsScreen()),
  'preferences': Capture((_) => const PreferencesScreen()),
  'conditions': Capture((_) => const TermsScreen()),
  'corrections': Capture((_) => const CorrectionsScreen()),
  'addcomp': Capture((_) => const AddCompetenceScreen()),
  'evaluateur': Capture((_) => const EvaluateurScreen(), role: 'EVALUATEUR'),
  'centre': Capture(
    (_) => const CentreAdminEvaluateursScreen(),
    role: 'CENTRE_ADMIN',
  ),
  'adminusers': Capture((_) => const AdminUsersScreen(), role: 'ADMIN'),
  'adminorgs': Capture((_) => const AdminOrganizationsScreen(), role: 'ADMIN'),
  'adminvals': Capture((_) => const AdminValidationsScreen(), role: 'ADMIN'),
  'admintests': Capture((_) => const AdminTestsScreen(), role: 'ADMIN'),
  'adminoffres': Capture(
    (_) => const AdminOpportunitiesScreen(),
    role: 'ADMIN',
  ),
  'admintestform': Capture((_) => const AdminTestEditorScreen(), role: 'ADMIN'),
  'adminoffreform': Capture(
    (_) => const AdminOpportunityEditorScreen(),
    role: 'ADMIN',
  ),
  'home*': Capture((_) => const HomeScreen()),
  'admin': Capture((_) => const AdminHomeScreen(), role: 'ADMIN'),
  'orghome*': Capture(
    (_) => const HomeScreen(),
    role: 'ORGANISATION',
    overrides: overridesOrganisation,
  ),
  'besoins': Capture(
    (_) => const BesoinsScreen(),
    role: 'ORGANISATION',
    overrides: overridesOrganisation,
  ),
  'besoindetail': Capture(
    (_) => const BesoinDetailScreen(id: 'b-1'),
    role: 'ORGANISATION',
    overrides: overridesOrganisation,
  ),
  'besoinform': Capture(
    (_) => const BesoinFormScreen(besoinId: 'b-1'),
    role: 'ORGANISATION',
    overrides: overridesOrganisation,
  ),
  'orgprofil': Capture(
    (_) => const OrganisationProfilScreen(),
    role: 'ORGANISATION',
    overrides: overridesOrganisation,
  ),
  'orgprofilform': Capture(
    (_) => const OrganisationProfilFormScreen(),
    role: 'ORGANISATION',
    overrides: overridesOrganisation,
  ),
  'orgdocs': Capture(
    (_) => const OrganisationDocumentsScreen(),
    role: 'ORGANISATION',
    overrides: overridesOrganisation,
  ),
  'orgplus': Capture(
    (_) => const SettingsScreen(),
    role: 'ORGANISATION',
    overrides: overridesOrganisation,
  ),
  'agenthome': Capture(
    (_) => const HomeScreen(),
    role: 'AGENT_TERRAIN',
    overrides: overridesAgent,
  ),
  'agentinscription': Capture(
    (_) => const InscriptionAssisteeScreen(),
    role: 'AGENT_TERRAIN',
  ),
  'agentcode': Capture(
    (_) => InscriptionAssisteeScreen(
      reprise: InscriptionDuJour(
        nomComplet: 'Fatoumata Coulibaly',
        date: DateTime(2026, 11, 26),
        enrolement: const Enrolement(
          utilisateurId: 'u-2',
          statut: 'EN_ATTENTE_CONSENTEMENT',
          codeEnvoyeA: '66 •• •• 81',
        ),
      ),
    ),
    role: 'AGENT_TERRAIN',
  ),
  'talents': Capture((_) => const TalentsSearchScreen(), role: 'ORGANISATION'),
  'plus': Capture((_) => const SettingsScreen()),
  'lieu': Capture((_) => const LocationScreen()),
  'dispo': Capture((_) => const AvailabilityScreen()),
  'profiledit': Capture((_) => const ProfileEditScreen()),
  'securite': Capture((_) => const SecuritySettingsScreen()),
  'offres': Capture((_) => const OpportunitesListScreen()),
  'relations': Capture((_) => const RelationsScreen()),
  'alertes': Capture((_) => const NotificationsScreen()),
  'preuves': Capture((_) => const PreuvesListScreen()),
  'addpreuve': Capture((_) => const AddPreuveScreen(competenceId: 'cc-2')),
  'validations': Capture((_) => const ValidationsListScreen()),
  'requestval': Capture((_) => const RequestValidationScreen()),
  'parcoursval': Capture((_) => const ParcoursValidationScreen(id: 'cc-3')),
  'complist': Capture((_) => const CompetencesListScreen()),
  'compdetail': Capture((_) => const CompetenceDetailScreen(id: 'cc-2')),
  'tests': Capture((_) => const TestsListScreen()),
  'testintro': Capture((_) => const TestIntroScreen(id: 'test-solaire-01')),
  'testquestion': Capture(
    (_) => const TestQuestionScreen(id: 'test-solaire-01'),
    overrides: [
      testRunProvider('test-solaire-01').overrideWith(
        (ref) => TestRun(
          session: SessionTest(
            id: 's',
            testId: 'test-solaire-01',
            titre: 'Bases',
            dureeMinutes: 10,
            echeanceLocale: DateTime.now().add(
              const Duration(minutes: 7, seconds: 42),
            ),
            questions: const [
              TestQuestion(
                id: 'q1',
                prompt: 'Quels gestes contribuent à une installation solaire sûre ?',
                type: QuestionType.choixMultiple,
                order: 1,
                options: [
                  TestOption(
                    id: 'a',
                    label: 'Isoler l’installation avant intervention',
                  ),
                  TestOption(
                    id: 'b',
                    label: 'Vérifier la polarité des connexions',
                  ),
                  TestOption(id: 'c', label: 'Omettre les protections'),
                ],
              ),
              TestQuestion(
                id: 'q2',
                prompt: 'Q2',
                type: QuestionType.choixUnique,
                order: 2,
              ),
              TestQuestion(
                id: 'q3',
                prompt: 'Q3',
                type: QuestionType.choixUnique,
                order: 3,
              ),
            ],
          ),
          index: 0,
          answers: const {
            'q1': TestAnswer(optionIds: ['a', 'b']),
          },
        ),
      ),
    ],
  ),
  'testresult': Capture(
    (_) => TestResultScreen(
      id: 't',
      result: ResultatTest(
        id: 'r',
        testId: 't',
        score: 83,
        passed: true,
        date: DateTime(2026, 11, 25),
        proofId: 'p',
      ),
    ),
  ),
  'passport*': Capture((_) => const PassportScreen()),
  'navbar': Capture(
    (_) => Scaffold(
      body: const SizedBox.expand(),
      bottomNavigationBar: AppNavBar(
        items: [for (final t in ongletsPour('CITOYEN', 3)) t.$1],
        currentIndex: 1,
        onTap: (_) {},
      ),
    ),
  ),
  'splash': Capture((_) => const SplashScreen()),
  'login*': Capture((_) => const LoginScreen()),
  'register1': Capture((_) => const RegisterScreen()),
  'forgot': Capture((_) => const ForgotPasswordScreen()),
  'verify': Capture(
    (_) => const VerifyOtpScreen(),
    overrides: [
      verificationProvider.overrideWith(
        () => _Verif(
          const VerificationEnCours(
            identifiant: '76001234',
            canaux: [CanalVerification.telephone, CanalVerification.email],
            codeDejaEnvoye: true,
          ),
        ),
      ),
    ],
    after: (t) async {
      await t.enterText(find.byType(TextField).first, '418');
    },
  ),
  'activation': Capture(
    (_) => const ActivationScreen(),
    overrides: [
      verificationProvider.overrideWith(
        () => _Verif(
          const VerificationEnCours(
            identifiant: '76001234',
            canaux: [CanalVerification.telephone],
            codeDejaEnvoye: true,
            activation: true,
          ),
        ),
      ),
    ],
  ),
};
