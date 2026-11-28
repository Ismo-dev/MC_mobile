import 'package:flutter/foundation.dart';

/// Configuration par environnement, injectée à la compilation :
/// `flutter run --dart-define-from-file=config/dev.json`
/// Aucun secret ici : uniquement des valeurs publiques (URL, drapeaux).
enum AppEnv { dev, test, prod }

class AppConfig {
  const AppConfig._();

  static const String _envName = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'dev',
  );
  static const String _configuredApiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  /// Adresse IP de la machine qui fait tourner le backend, pour un vrai téléphone sur le même Wi-Fi :
  /// `flutter run --dart-define=ip=192.168.1.20` (port 8080 par défaut, sinon `--dart-define=port=8081`).
  static const String _ip = String.fromEnvironment('ip');
  static const String _port = String.fromEnvironment(
    'port',
    defaultValue: '8080',
  );

  static String get apiBaseUrl {
    if (_configuredApiBaseUrl.isNotEmpty) return _configuredApiBaseUrl;
    if (_ip.isNotEmpty) return 'http://${_ip.trim()}:$_port';
    // Sans configuration : l'émulateur Android joint la machine hôte par 10.0.2.2.
    // Téléphone réel : passer API_BASE_URL (config/telephone.json ou config/telephone-adb.json).
    return !kIsWeb && defaultTargetPlatform == TargetPlatform.android
        ? 'http://10.0.2.2:8080'
        : 'http://localhost:8080';
  }

  static const bool _useMocksFlag = bool.fromEnvironment(
    'USE_MOCKS',
    defaultValue: false,
  );

  static AppEnv get env => AppEnv.values.firstWhere(
    (e) => e.name == _envName,
    orElse: () => AppEnv.dev,
  );

  /// Les mocks sont impossibles en production, quoi qu'il arrive.
  static bool get useMocks => env != AppEnv.prod && _useMocksFlag;
}
