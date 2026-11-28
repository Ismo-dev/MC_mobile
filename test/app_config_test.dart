import 'package:flutter_test/flutter_test.dart';
import 'package:mlc_mobile/app/config/app_config.dart';

void main() {
  test('sans configuration, l’URL de l’API reste locale (http, port 8080)', () {
    // `ip` et `API_BASE_URL` ne sont pas passés aux tests : la valeur par défaut s'applique.
    expect(AppConfig.apiBaseUrl, anyOf('http://localhost:8080', 'http://10.0.2.2:8080'));
  });
}
