import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:nb_capital/core/dominio/agenda.dart';
import 'package:nb_capital/core/l10n/l10n.dart';
import 'package:nb_capital/core/platform/notification_gateway.dart';
import 'package:nb_capital/features/profile_goals/application/avisos_service.dart';

void main() {
  final DateTime ahora = DateTime(2026, 10, 26, 13, 30);
  Vencimiento cobro(String fecha, {TipoVencimiento tipo = TipoVencimiento.suscripcion}) =>
      Vencimiento(
        tipo: tipo,
        origen: 1,
        nombre: 'Música',
        fecha: fecha,
        monto: 1990000,
        moneda: 'COP',
      );

  ({List<AvisoProgramado> avisos, Map<String, DateTime> programados}) plan(
    List<Vencimiento> v, {
    AjustesAvisos ajustes = const AjustesAvisos(),
    Map<String, DateTime> previos = const <String, DateTime>{},
    DateTime? hora,
    bool discretos = false,
    String idioma = 'es',
  }) => planDeAvisos(
    ajustes: ajustes,
    vencimientos: v,
    previos: previos,
    ahora: hora ?? ahora,
    discretos: discretos,
    l10n: lookupAppLocalizations(Locale(idioma)),
    tc: textosDe(idioma),
    fecha: (String c) => c,
  );

  test('avisa tres días antes a la hora elegida, y abre la pantalla que toca', () {
    final AvisoProgramado a = plan(<Vencimiento>[cobro('2026-11-10')]).avisos.single;
    expect(a.cuando, DateTime(2026, 11, 7, 8));
    expect(a.seccion, 'suscripciones');
    expect(a.cuerpo, 'Música · 2026-11-10');
  });

  test('ningún aviso lleva una cifra, y en modo discreto ni el nombre', () {
    final AvisoProgramado normal = plan(<Vencimiento>[cobro('2026-11-10')]).avisos.single;
    expect('${normal.titulo}${normal.cuerpo}', isNot(contains('19.900')));
    final AvisoProgramado discreto = plan(<Vencimiento>[
      cobro('2026-11-10'),
    ], discretos: true).avisos.single;
    expect(discreto.cuerpo, isNot(contains('Música')));
  });

  test('lo que vence antes de la antelación se avisa en la siguiente hora elegida', () {
    expect(
      plan(<Vencimiento>[cobro('2026-10-27')]).avisos.single.cuando,
      DateTime(2026, 10, 27, 8),
    );
  });

  test('cada vencimiento se avisa una sola vez', () {
    final Map<String, DateTime> antes = plan(<Vencimiento>[cobro('2026-11-10')]).programados;
    final despues = plan(
      <Vencimiento>[cobro('2026-11-10')],
      previos: antes,
      hora: DateTime(2026, 11, 8, 9),
    );
    expect(despues.avisos, isEmpty);
    expect(despues.programados, antes);
  });

  test('un tema apagado y un cobro ya vencido no avisan', () {
    expect(
      plan(<Vencimiento>[
        cobro('2026-11-10'),
      ], ajustes: const AjustesAvisos(apagados: <String>{'suscripciones'})).avisos,
      isEmpty,
    );
    expect(plan(<Vencimiento>[cobro('2026-10-20')]).avisos, isEmpty);
  });

  test('salen en orden, sin pasar del tope que admite Android', () {
    final List<AvisoProgramado> a = plan(<Vencimiento>[
      for (int i = 150; i > 0; i--)
        Vencimiento(
          tipo: TipoVencimiento.cuotaDeuda,
          origen: i,
          nombre: 'Cuota $i',
          fecha: '2027-${'${1 + i % 12}'.padLeft(2, '0')}-15',
        ),
    ]).avisos;
    expect(a, hasLength(maximoDeAvisos));
    for (int i = 1; i < a.length; i++) {
      expect(a[i].cuando.isBefore(a[i - 1].cuando), isFalse);
    }
    expect(a.map((AvisoProgramado x) => x.id).toSet(), hasLength(maximoDeAvisos));
  });

  test('todos los tipos tienen texto en los tres idiomas', () {
    for (final String idioma in <String>['es', 'en', 'pt']) {
      final List<AvisoProgramado> a = plan(<Vencimiento>[
        for (final TipoVencimiento t in TipoVencimiento.values) cobro('2026-11-20', tipo: t),
      ], idioma: idioma).avisos;
      expect(a, hasLength(TipoVencimiento.values.length));
      expect(a.every((AvisoProgramado x) => x.titulo.isNotEmpty), isTrue);
    }
  });

  test('los ajustes sobreviven a su propio JSON y a uno dañado', () {
    const AjustesAvisos a = AjustesAvisos(hora: 545, diasAntes: 1, apagados: <String>{'cdts'});
    final AjustesAvisos b = AjustesAvisos.desde(a.aJson());
    expect((b.hora, b.diasAntes), (545, 1));
    expect(b.apagados, <String>{'cdts'});
    for (final String? malo in <String?>[
      null,
      '',
      '{',
      '[]',
      '{"hora":9999,"dias":3,"apagados":[]}',
    ]) {
      expect(AjustesAvisos.desde(malo).hora, 480, reason: '$malo');
    }
  });
}
