import 'package:flutter/widgets.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:nb_capital/core/dominio/dinero.dart';
import 'package:nb_capital/core/dominio/futuro.dart';
import 'package:nb_capital/core/dominio/partida_futuro.dart';
import 'package:nb_capital/core/dominio/plantillas_futuro.dart';
import 'package:nb_capital/core/dominio/rio.dart';
import 'package:nb_capital/core/dominio/rio_reparto.dart';
import 'package:nb_capital/shared/capital/lienzo.dart';
import 'package:nb_capital/shared/capital/trazado_svg.dart';

void main() {
  test('el signo de porcentaje va con espacio en español y pegado en inglés y portugués', () {
    final String? antes = Intl.defaultLocale;
    addTearDown(() => Intl.defaultLocale = antes);
    Intl.defaultLocale = 'es';
    expect(porcentaje(3800), '38\u00a0%');
    Intl.defaultLocale = 'en';
    expect(porcentaje(3800), '38%');
    Intl.defaultLocale = 'pt';
    expect(porcentaje(3800), '38%');
  });

  test('una estimación no presume céntimos', () {
    expect(estimado(12048381634), 12048381600);
    expect(estimado(-250), -300);
    expect(estimado(0), 0);
  });

  test('cada plantilla vuelve a reconocerse y da una decisión que cambia la línea', () {
    const Partida partida = Partida(
      aMano: 1000000000,
      ingreso: 500000000,
      gasto: 300000000,
      variacion: 0,
      rendimientoBp: 0,
      deudas: <DeudaFutura>[
        DeudaFutura(id: 7, nombre: 'Banco', saldo: 200000000, tasaBp: 2000, cuota: 10000000),
      ],
    );
    final Futuro igual = proyectar(partida, const <Decision>[], 36);
    for (final Plantilla p in plantillas) {
      final DecisionFutura d = decisionNueva(
        p.id,
        plan: 1,
        empieza: '2027-04',
        ingreso: partida.ingreso,
        deuda: (id: 7, cuota: 10000000),
      );
      expect(plantillaDe(d), p.id);
      expect(d.activa, isTrue);
      final Futuro f = proyectar(partida, <Decision>[?d.paraElMotor('2026-10')], 36);
      expect(
        f.puntos.any((PuntoFuturo x) => x.aMano != igual.puntos[x.mes].aMano),
        isTrue,
        reason: p.id,
      );
    }
  });

  test('el río reparte sin perder un centavo', () {
    Corriente c(String clave, int monto) => Corriente(clave, clave, 'otros', monto);
    final List<MesDeRio> meses = <MesDeRio>[
      MesDeRio(
        '2026-01',
        <Corriente>[c('1', 700), c('2', 300)],
        <Corriente>[for (int i = 0; i < 12; i++) c('${10 + i}', 10 + i)],
      ),
      MesDeRio('2026-02', <Corriente>[c('1', 100)], <Corriente>[c('10', 500)]),
    ];
    final List<Cauce> fuentes = cauces(meses.map((MesDeRio m) => m.entradas), fuentesPropias);
    final List<Cauce> ramas = cauces(meses.map((MesDeRio m) => m.ramas), ramasPropias);
    for (final List<MesDeRio> v in <List<MesDeRio>>[
      meses,
      <MesDeRio>[meses[0]],
      <MesDeRio>[meses[1]],
    ]) {
      final Reparto r = repartir(fuentes, ramas, v);
      final int entra = r.fuentes.fold(0, (int s, int x) => s + x);
      final int sale = r.ramas.fold(0, (int s, int x) => s + x);
      expect(entra, sale, reason: 'lo que entra y lo que sale miden lo mismo');
      expect(r.sale, v.fold(0, (int s, MesDeRio m) => s + m.sale));
      expect(r.entra, v.fold(0, (int s, MesDeRio m) => s + m.entra));
    }
  });

  test('un trazado SVG conserva su sitio y su tamaño', () {
    expect(trazadoSvg('M72 56h66v46H72z').getBounds(), const Rect.fromLTRB(72, 56, 138, 102));
    expect(
      trazadoSvg('M10 20a10 10 0 1 0 20 0a10 10 0 1 0 -20 0z').getBounds().center.dy,
      closeTo(20, 0.1),
    );
    expect(trazadoSvg('m0 0 10 10-5 5').getBounds(), const Rect.fromLTRB(0, 0, 10, 15));
  });

  testWidgets('la gráfica aguanta que cambie cuántos números lleva', (WidgetTester tester) async {
    final List<int> vistos = <int>[];
    Widget con(int n) => ListaAnimada(
      valores: List<double>.filled(n, 1),
      duration: const Duration(milliseconds: 300),
      builder: (_, List<double> v) {
        vistos.add(v.length);
        return const SizedBox.shrink();
      },
    );
    await tester.pumpWidget(con(3));
    vistos.clear();
    await tester.pumpWidget(con(5));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(vistos, everyElement(5));
  });

  test('lo lejano se redondea a cuatro cifras, igual que en el escritorio', () {
    expect(aproximado(15455891400), 15460000000);
    expect(aproximado(-3393509700), -3394000000);
    expect(aproximado(12345), 12300);
    expect(aproximado(0), 0);
  });
}
