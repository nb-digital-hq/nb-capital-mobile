import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nb_capital/app/router/app_router.dart';
import 'package:nb_capital/core/database/app_database.dart';

import '../support/app_harness.dart';
import '../support/layout_probe.dart';

/// Con las letras de verdad (las de prueba son mucho más anchas), ninguna palabra se corta
/// por la mitad en una pantalla de 320 px con la letra del teléfono en 1,3.
void main() {
  setUpAll(() async {
    final Object? manifiesto = jsonDecode(await rootBundle.loadString('FontManifest.json'));
    for (final Map<String, Object?> f
        in (manifiesto! as List<Object?>).cast<Map<String, Object?>>()) {
      final FontLoader familia = FontLoader(f['family']! as String);
      for (final Map<String, Object?> a
          in (f['fonts']! as List<Object?>).cast<Map<String, Object?>>()) {
        familia.addFont(rootBundle.load(a['asset']! as String));
      }
      await familia.load();
    }
  });

  // El ancho de la mayoría de los teléfonos con la letra de fábrica: aquí nada se recorta.
  for (final String idioma in <String>['es', 'en', 'pt']) {
    testWidgets('nada se recorta a 360 ($idioma)', (WidgetTester tester) async {
      final AppDatabase db = (await tester.runAsync(
        () => baseSembrada(SeedProfile.typical, 'capital_papel_moneda', idioma: idioma),
      ))!;
      final Set<String> recortados = <String>{};
      final ProviderContainer app = await pumpHarness(
        tester,
        db: db,
        themeKey: 'capital_papel_moneda',
        route: '/hoy',
        size: const Size(360, 800),
        idioma: idioma,
      );
      for (final String ruta in rutasDeLaApp) {
        app.read(appRouterProvider).go(ruta);
        await settleHarness(tester, rounds: 3);
        void mirar() => recortados.addAll(textosRecortados(tester).map((String t) => '$ruta: $t'));
        mirar();
        final Finder lista = listasVerticales();
        for (int i = 0; i < 12 && lista.evaluate().isNotEmpty; i++) {
          await tester.drag(lista.last, const Offset(0, -500), warnIfMissed: false);
          await tester.pump(const Duration(milliseconds: 120));
          mirar();
        }
      }
      expect(recortados, isEmpty, reason: recortados.join('\n'));
      await unmountHarness(tester, db);
    });
  }

  for (final String idioma in <String>['es', 'en', 'pt']) {
    for (final String ruta in rutasDeLaApp) {
      testWidgets('$idioma $ruta', (WidgetTester tester) async {
        final AppDatabase db = (await tester.runAsync(
          () => baseSembrada(SeedProfile.typical, 'capital_papel_moneda', idioma: idioma),
        ))!;
        await pumpHarness(
          tester,
          db: db,
          themeKey: 'capital_papel_moneda',
          route: ruta,
          size: const Size(320, 568),
          textScale: 1.3,
          idioma: idioma,
        );
        final Set<String> partidas = palabrasPartidas(tester);
        final Finder lista = listasVerticales();
        for (int i = 0; i < 24 && lista.evaluate().isNotEmpty; i++) {
          await tester.drag(lista.first, const Offset(0, -300), warnIfMissed: false);
          await tester.pump(const Duration(milliseconds: 120));
          partidas.addAll(palabrasPartidas(tester));
        }
        expect(partidas, isEmpty);
        expect(tester.takeException(), isNull);
        await unmountHarness(tester, db);
      });
    }
  }
}
