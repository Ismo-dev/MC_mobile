import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'dart:convert';

import 'package:mlc_mobile/app/theme/app_theme.dart';
import 'package:mlc_mobile/core/storage/token_storage.dart';
import 'package:mlc_mobile/core/security/session.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_api.dart';
import 'screens.dart';

const out = String.fromEnvironment('OUT', defaultValue: '/tmp');
const only = String.fromEnvironment('ONLY', defaultValue: '');
const root = '/home/ismodev/Desktop/Workplace/MaliCompetences/mc-mobile';

Future<void> loadFont(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    loader.addFont(
      Future.value(ByteData.view(File(f).readAsBytesSync().buffer)),
    );
  }
  await loader.load();
}

/// Banc de captures d'écran (outil de conception) : ne s'exécute que si OUT est fourni.
///   flutter test test/_captures/captures_test.dart --dart-define=OUT=/chemin [--dart-define=ONLY=login]
void main() {
  if (!const bool.hasEnvironment('OUT')) return;
  setUpAll(() async {
    await loadFont('Fraunces', [
      '$root/assets/fonts/Fraunces-VariableFont_SOFT,WONK,opsz,wght.ttf',
    ]);
    await loadFont('PlusJakartaSans', [
      '$root/assets/fonts/PlusJakartaSans-Regular.ttf',
      '$root/assets/fonts/PlusJakartaSans-Medium.ttf',
      '$root/assets/fonts/PlusJakartaSans-Bold.ttf',
    ]);
    await loadFont('MaterialIcons', [
      '/home/ismodev/development/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ]);
  });

  const sizes = {'phone': Size(360, 760), 'tablet': Size(820, 1100)};
  for (final s in captures.entries) {
    if (only.isNotEmpty && !s.key.contains(only)) continue;
    for (final size in sizes.entries) {
      if (size.key == 'tablet' && !s.key.endsWith('*')) continue;
      final name = s.key.replaceAll('*', '');
      testWidgets('$name ${size.key}', (tester) async {
        tester.view.physicalSize = size.value * 2;
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        SharedPreferences.setMockInitialValues({});
        final storage = InMemoryTokenStorage();
        String b64(Map<String, Object> m) =>
            base64Url.encode(utf8.encode(jsonEncode(m))).replaceAll('=', '');
        await storage.save(
          access:
              '${b64({'alg': 'none'})}.${b64({'sub': 'c0ffee00-0000-4000-8000-000000000001', 'role': s.value.role, 'exp': 4740000000})}.sig',
        );
        final key = GlobalKey();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              tokenStorageProvider.overrideWith((ref) => storage),
              ...overridesCitoyen,
              ...s.value.overrides,
            ],
            child: RepaintBoundary(
              key: key,
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: AppTheme.light(),
                home: Builder(builder: s.value.builder),
              ),
            ),
          ),
        );
        for (var i = 0; i < 12; i++) {
          await tester.pump(const Duration(milliseconds: 120));
        }
        await s.value.after?.call(tester);
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 120));
        }
        final errors = <String>[];
        await tester.runAsync(() async {
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await boundary.toImage(pixelRatio: 1.5);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          File('$out/$name-${size.key}.png')
              .writeAsBytesSync(bytes!.buffer.asUint8List());
        });
        final ex = tester.takeException();
        if (ex != null) errors.add('$ex');
        if (errors.isNotEmpty) fail(errors.join('\n'));
      });
    }
  }
}

class Capture {
  const Capture(
    this.builder, {
    this.overrides = const [],
    this.after,
    this.role = 'CITOYEN',
  });
  final String role;
  final WidgetBuilder builder;
  final List<Override> overrides;
  final Future<void> Function(WidgetTester)? after;
}
