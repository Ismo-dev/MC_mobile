import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mlc_mobile/app/config/app_config.dart';
import 'package:mlc_mobile/core/errors/app_failure.dart';
import 'package:mlc_mobile/core/network/dio_provider.dart';
import 'package:mlc_mobile/core/security/session.dart';
import 'package:mlc_mobile/features/auth/data/api_auth_repository.dart';
import 'package:mlc_mobile/features/auth/data/mock_auth_repository.dart';
import 'package:mlc_mobile/features/auth/domain/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final storage = ref.watch(tokenStorageProvider);
  return AppConfig.useMocks
      ? MockAuthRepository(storage)
      : ApiAuthRepository(ref.watch(dioProvider), storage);
});

/// Inscription ou connexion en attente du code de vérification (gardée en mémoire seulement).
class VerificationEnCours {
  const VerificationEnCours({
    required this.identifiant,
    required this.canaux,
    required this.codeDejaEnvoye,
    this.activation = false,
  });
  final String identifiant;
  final List<CanalVerification> canaux;

  /// Vrai : le code sert à activer un compte créé pour la personne (écran « Activer mon compte »).
  final bool activation;

  /// Vrai juste après l'inscription (le code vient de partir) ; faux depuis la connexion (on en redemande un).
  final bool codeDejaEnvoye;
}

class VerificationNotifier extends Notifier<VerificationEnCours?> {
  @override
  VerificationEnCours? build() => null;
  void definir(VerificationEnCours v) => state = v;
  void effacer() => state = null;
}

final verificationProvider =
    NotifierProvider<VerificationNotifier, VerificationEnCours?>(
      VerificationNotifier.new,
    );

/// État d'une action d'authentification (login/register/logout) : loading / error / data.
class AuthController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<bool> login(String identifiant, String password) async {
    final ok = await _run(
      () => ref
          .read(authRepositoryProvider)
          .login(identifiant: identifiant, password: password),
    );
    // Mot de passe correct mais compte non vérifié : on prépare l'écran du code.
    if (!ok && state.error is AccountNotVerifiedFailure) {
      final estEmail = identifiant.contains('@');
      ref
          .read(verificationProvider.notifier)
          .definir(
            VerificationEnCours(
              identifiant: identifiant,
              canaux: [
                estEmail
                    ? CanalVerification.email
                    : CanalVerification.telephone,
              ],
              codeDejaEnvoye: false,
            ),
          );
    }
    return ok;
  }

  /// Crée le compte (bloqué). Succès = l'écran du code doit s'ouvrir ; aucune session n'est ouverte.
  Future<bool> register(RegisterData data) async {
    RegisterResult? resultat;
    final ok = await _run(() async {
      resultat = await ref.read(authRepositoryProvider).register(data);
    }, ouvreSession: false);
    if (ok && resultat != null) {
      ref
          .read(verificationProvider.notifier)
          .definir(
            VerificationEnCours(
              identifiant: data.telephone,
              canaux: resultat!.canaux,
              codeDejaEnvoye: true,
              activation: resultat!.compteEnAttente,
            ),
          );
    }
    return ok;
  }

  /// « Activer mon compte » : code reçu + mot de passe choisi ; la session s'ouvre.
  Future<bool> activer({
    required String identifiant,
    required String code,
    required String motDePasse,
  }) async {
    final ok = await _run(
      () => ref
          .read(authRepositoryProvider)
          .activate(
            identifiant: identifiant,
            code: code,
            motDePasse: motDePasse,
          ),
    );
    if (ok) ref.read(verificationProvider.notifier).effacer();
    return ok;
  }

  /// Bon code : le compte s'ouvre et la session démarre (le routeur ouvre l'accueil).
  Future<bool> verifyOtp({
    required String identifiant,
    required CanalVerification canal,
    required String code,
  }) async {
    final ok = await _run(
      () => ref
          .read(authRepositoryProvider)
          .verifyOtp(identifiant: identifiant, canal: canal, code: code),
    );
    if (ok) ref.read(verificationProvider.notifier).effacer();
    return ok;
  }

  /// La session locale se ferme tout de suite ; la révocation côté serveur se termine en arrière-plan
  /// (elle a déjà lu les jetons au moment de son lancement).
  Future<void> logout() async {
    final serveur = ref.read(authRepositoryProvider).logout();
    await ref.read(sessionProvider.notifier).expire();
    try {
      await serveur;
    } catch (_) {
      // Serveur injoignable : la session locale est déjà fermée.
    }
  }

  Future<bool> _run(
    Future<void> Function() action, {
    bool ouvreSession = true,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(action);
    if (state.hasError) return false;
    if (ouvreSession) ref.read(sessionProvider.notifier).setAuthenticated();
    return true;
  }
}

final authControllerProvider =
    AsyncNotifierProvider.autoDispose<AuthController, void>(AuthController.new);
