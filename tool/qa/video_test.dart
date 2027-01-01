// Graba el vídeo de la documentación con la app de verdad, cuadro a cuadro y sin teléfono.
//
//   NB_VIDEO=/ruta/salida.mp4 NB_IDIOMA=es NB_FECHA='2026-10-31 13:30' \
//     flutter test tool/qa/video_test.dart
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nb_capital/app/router/app_router.dart';
import 'package:nb_capital/core/database/app_database.dart';
import 'package:nb_capital/core/l10n/l10n.dart';

import '../../test/support/app_harness.dart';
import 'letras.dart';

const int _porSegundo = 30;
const Duration _cuadro = Duration(microseconds: 1000000 ~/ _porSegundo);

/// La cámara: cada cuadro que se bombea se escribe en ffmpeg.
class _Camara {
  _Camara(this.tester, this.app, this.ffmpeg);

  final WidgetTester tester;
  final ProviderContainer app;
  final Process ffmpeg;
  int _n = 0;

  Future<void> cuadro() async {
    await tester.pump(_cuadro);
    final RenderView vista = tester.binding.renderViews.first;
    final OffsetLayer capa = vista.debugLayer! as OffsetLayer;
    await tester.runAsync(() async {
      // La base contesta en el bucle real: se le da un respiro de vez en cuando.
      if (_n++ % 4 == 0) await Future<void>.delayed(const Duration(milliseconds: 6));
      final ui.Image foto = await capa.toImage(vista.paintBounds);
      final ByteData datos = (await foto.toByteData())!;
      foto.dispose();
      ffmpeg.stdin.add(datos.buffer.asUint8List());
      if (_n % 15 == 0) await ffmpeg.stdin.flush();
    });
  }

  Future<void> espera(double segundos) async {
    for (int i = 0; i < segundos * _porSegundo; i++) {
      await cuadro();
    }
  }

  Future<void> ir(String ruta, [double segundos = 1.8]) async {
    app.read(appRouterProvider).go(ruta);
    await espera(segundos);
  }

  Future<void> toca(Finder f, [double segundos = 1]) async {
    expect(f, findsWidgets);
    final TestGesture dedo = await tester.startGesture(tester.getCenter(f.first));
    await espera(0.1);
    await dedo.up();
    await espera(segundos);
  }

  /// Desplaza como un dedo: arranca y frena con suavidad.
  Future<void> desliza(double alto, [double segundos = 1.2]) async {
    final int n = (segundos * _porSegundo).round();
    final Size s = tester.view.physicalSize / tester.view.devicePixelRatio;
    final TestGesture dedo = await tester.startGesture(Offset(s.width / 2, s.height * 0.55));
    double antes = 0;
    for (int i = 1; i <= n; i++) {
      final double ahora = Curves.easeInOutCubic.transform(i / n) * alto;
      await dedo.moveBy(Offset(0, antes - ahora));
      antes = ahora;
      await cuadro();
    }
    await dedo.up();
    await espera(0.5);
  }
}

void main() {
  final Map<String, String> e = Platform.environment;
  final String? salida = e['NB_VIDEO'];
  setUpAll(cargarLetras);
  testWidgets(
    'vídeo de la documentación',
    (WidgetTester tester) async {
      debugDisableShadows = false;
      final String idioma = e['NB_IDIOMA'] ?? 'es';
      Intl.defaultLocale = idioma;
      const String tema = 'capital_boveda_esmeralda';
      final AppDatabase db = (await tester.runAsync(
        () => baseSembrada(SeedProfile.typical, tema, idioma: idioma),
      ))!;
      final ProviderContainer app = await pumpHarness(
        tester,
        size: const Size(400, 2000 / 2.25),
        db: db,
        themeKey: tema,
        route: '/hoy',
        idioma: idioma,
      );
      tester.view
        ..devicePixelRatio = 2.25
        ..physicalSize = const Size(900, 2000);
      await settleHarness(tester);
      final Process ffmpeg = (await tester.runAsync(
        () => Process.start('ffmpeg', <String>[
          ...'-hide_banner -loglevel error -y -f rawvideo -pix_fmt rgba -s 900x2000'.split(' '),
          ...'-r $_porSegundo -i - -c:v libx264 -preset slow -crf 23 -pix_fmt yuv420p'.split(' '),
          ...'-movflags +faststart -an'.split(' '),
          salida!,
        ]),
      ))!;
      final _Camara c = _Camara(tester, app, ffmpeg);
      final TextosExperiencias x = experienciasDe(idioma);

      await c.espera(1.4);
      await c.desliza(420);
      await c.desliza(-420, 0.9);
      await c.ir('/nuevo', 0.9);
      for (final String tecla in <String>['2', '4', '000']) {
        await c.toca(find.text(tecla), 0.25);
      }
      await c.espera(0.8);
      await c.ir('/mas', 1.2);
      await c.ir('/mas/futuro', 2);
      await c.toca(find.text(x.futuro.comparar), 1.6);
      await c.desliza(330);
      await c.ir('/mas/rio', 1.6);
      await c.toca(find.text(x.rio.reproducir), 4.6);
      await c.ir('/mas/cierre', 1.6);
      await c.toca(find.text(x.cierre.siguiente), 1.3);
      await c.toca(find.text(x.cierre.siguiente), 1.3);
      await c.ir('/mas/mostrador', 1.2);
      for (final int n in <int>[0, 1, 1]) {
        await c.toca(
          find.text(<String>['Brownie', if (idioma == 'en') 'Coffee' else 'Café'][n]),
          0.45,
        );
      }
      await c.espera(0.9);
      await c.ir('/mas/metas', 1.4);
      await c.desliza(520, 1.6);
      await c.ir('/cuaderno', 1.6);
      await c.ir('/hoy', 1.6);

      final int fin = (await tester.runAsync(() async {
        await ffmpeg.stdin.flush();
        await ffmpeg.stdin.close();
        return ffmpeg.exitCode;
      }))!;
      expect(fin, 0);
      debugDisableShadows = true;
      await unmountHarness(tester, db);
    },
    skip: salida == null,
    timeout: const Timeout(Duration(minutes: 15)),
  );
}
