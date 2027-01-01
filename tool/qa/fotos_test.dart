// Dibuja pantallas de la app en el PC, sin teléfono, con las letras de verdad.
//
//   NB_FOTOS=/ruta NB_RUTAS=/hoy,/mas NB_TEMAS=capital_boveda_esmeralda \
//     NB_IDIOMA=es NB_LETRA=1 NB_BAJAR=0 NB_LENGUAJE=suave NB_TAMANO=873x393 \
//     NB_DATOS=extreme NB_TOCAR='Texto>Otro' NB_ESCALA=1.8 flutter test tool/qa/fotos_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nb_capital/core/database/app_database.dart';
import 'package:nb_capital/shared/theme/sc_estilo.dart';
import 'package:nb_capital/shared/theme/theme_controller.dart';

import '../../test/support/app_harness.dart';
import 'letras.dart';

void main() {
  final Map<String, String> e = Platform.environment;
  final String? salida = e['NB_FOTOS'];
  setUpAll(cargarLetras);
  for (final String tema in (e['NB_TEMAS'] ?? 'capital_boveda_esmeralda').split(',')) {
    for (final String ruta in (e['NB_RUTAS'] ?? rutasDeLaApp.join(',')).split(',')) {
      testWidgets('$tema $ruta', (WidgetTester tester) async {
        debugDisableShadows = false;
        laVersionDeVerdad();
        final String idioma = e['NB_IDIOMA'] ?? 'es';
        Intl.defaultLocale = idioma;
        final AppDatabase db = (await tester.runAsync(
          () => baseSembrada(
            SeedProfile.values.byName(e['NB_DATOS'] ?? 'typical'),
            tema,
            idioma: idioma,
          ),
        ))!;
        final List<double> lados = <double>[
          for (final String x in (e['NB_TAMANO'] ?? '393x873').split('x')) double.parse(x),
        ];
        final ProviderContainer app = await pumpHarness(
          tester,
          size: Size(lados.first, lados.last),
          db: db,
          themeKey: tema,
          route: ruta,
          textScale: double.parse(e['NB_LETRA'] ?? '1'),
          idioma: idioma,
        );
        final String? lenguaje = e['NB_LENGUAJE'];
        if (lenguaje != null) {
          await tester.runAsync(
            () => app
                .read(lenguajeControllerProvider.notifier)
                .elegir(ScLenguaje.values.byName(lenguaje)),
          );
          await settleHarness(tester);
        }
        final double bajar = double.parse(e['NB_BAJAR'] ?? '0');
        if (bajar > 0 && find.byType(Scrollable).evaluate().isNotEmpty) {
          await tester.drag(find.byType(Scrollable).first, Offset(0, -bajar), warnIfMissed: false);
          await settleHarness(tester);
        }
        // NB_TOCAR='Vender>Brownie>Cobrar' toca por el texto o por el nombre accesible.
        for (final String que in (e['NB_TOCAR'] ?? '').split('>').where((String t) => t != '')) {
          // «@x,y» toca un punto de la pantalla.
          if (que.startsWith('@')) {
            final List<double> xy = que.substring(1).split(',').map(double.parse).toList();
            await tester.tapAt(Offset(xy[0], xy[1]));
            await settleHarness(tester);
            continue;
          }
          final Finder texto = find.textContaining(que);
          final Finder f = texto.evaluate().isNotEmpty ? texto : find.byTooltip(que);
          await tester.ensureVisible(f.first);
          await settleHarness(tester);
          await tester.tap(f.first, warnIfMissed: false);
          await settleHarness(tester);
        }
        final RenderView vista = tester.binding.renderViews.first;
        final OffsetLayer capa = vista.debugLayer! as OffsetLayer;
        await tester.runAsync(() async {
          final ui.Image foto = await capa.toImage(
            vista.paintBounds,
            pixelRatio: double.parse(e['NB_ESCALA'] ?? '1'),
          );
          final ByteData? png = await foto.toByteData(format: ui.ImageByteFormat.png);
          final String nombre =
              '${tema}_${ruta.replaceAll(RegExp('[^a-z]'), '_')}'
              '${bajar > 0 ? '_b' : ''}${e['NB_MARCA'] ?? ''}_$idioma.png';
          File('$salida/$nombre').writeAsBytesSync(png!.buffer.asUint8List());
        });
        debugDisableShadows = true;
        await unmountHarness(tester, db);
      }, skip: salida == null);
    }
  }
}
