import 'package:flutter_test/flutter_test.dart';
import 'package:nb_capital/core/dominio/calculadoras.dart';
import 'package:nb_capital/core/dominio/cuaderno.dart';
import 'package:nb_capital/core/dominio/dinero.dart';
import 'package:nb_capital/core/dominio/fechas.dart';
import 'package:nb_capital/core/dominio/grupos.dart';
import 'package:nb_capital/core/dominio/metas.dart';
import 'package:nb_capital/core/dominio/productos.dart';
import 'package:nb_capital/core/dominio/suscripciones.dart';

DateTime d(String t) => deClave(t)!;

DeudaSimple deuda(int id, int saldo, int tasa, int cuota) =>
    DeudaSimple(id: id, nombre: 'D$id', saldo: saldo, tasaBp: tasa, cuota: cuota);

void main() {
  group('amortización', () {
    test('la tabla cierra en cero y un extra acorta el plazo', () {
      final Amortizacion a = amortizar(10000000, 1800, 24);
      expect((a.meses, a.tabla.last.saldo), (24, 0));
      final Amortizacion b = amortizar(10000000, 1800, 24, extra: 100000);
      expect(b.meses, lessThan(24));
      expect(b.totalIntereses, lessThan(a.totalIntereses));
    });

    test('termina exactamente en el plazo y la última cuota apenas cambia', () {
      final Amortizacion a = amortizar(2000000000, 1800, 36);
      expect((a.meses, a.tabla.last.saldo), (36, 0));
      expect((a.tabla.last.cuota - a.cuota).abs(), lessThan(10000));
    });

    test('un abono a capital ahorra más por plazo que por cuota', () {
      final ImpactoAbonoCapital i = abonoACapital(20000000, 2000, 36, 3000000);
      expect(i.mesesDespues, lessThan(i.mesesAntes));
      expect(i.ahorroPlazo, greaterThan(i.ahorroCuota));
      expect(i.ahorroCuota, greaterThan(0));
    });
  });

  test('el interés compuesto sin tasa es la suma de los aportes', () {
    final Crecimiento c = interesCompuesto(100, 10, 0, 1);
    expect((c.total, c.rendimiento), (220, 0));
  });

  test('un CDT a un año rinde su tasa y la retención sale del rendimiento', () {
    final RendimientoCdt r = rendimientoCdt(10000000, 1000, 365, 400);
    expect((r.bruto, r.retencion, r.neto), (1000000, 40000, 960000));
  });

  group('tarjetas', () {
    test('comprar el día después del corte da la mayor gracia', () {
      // Corte el 15, pago el 5 del mes siguiente.
      expect(diasDeFinanciacion(d('2027-01-14'), 15, 5), 22);
      expect(diasDeFinanciacion(d('2027-01-16'), 15, 5), 48);
    });

    test('diferir cuesta intereses y de contado no', () {
      expect(costoCuotas(1200000, 1, 2800).intereses, 0);
      expect(costoCuotas(1200000, 12, 2800).intereses, inExclusiveRange(100000, 200000));
    });

    test('un adelanto cuesta intereses desde el primer mes, más la comisión', () {
      final CostoAvance a = costoAvance(10000000, 1, 3000, 500000);
      expect(a.intereses, greaterThan(0));
      expect(a.total, 10000000 + a.intereses + 500000);
      expect(a.sobrecostoBp, greaterThan(500));
      expect(costoAvance(10000000, 12, 3000, 500000).intereses, greaterThan(a.intereses));
    });
  });

  group('plan de deudas', () {
    test('la avalancha paga menos interés y la bola de nieve liquida antes la pequeña', () {
      final List<DeudaSimple> v = <DeudaSimple>[
        deuda(1, 1000000, 1000, 50000),
        deuda(2, 5000000, 3500, 150000),
      ];
      final PlanDeDeudas a = simular(v, 500000, Estrategia.avalancha);
      final PlanDeDeudas b = simular(v, 500000, Estrategia.bolaDeNieve);
      expect(a.alcanza && b.alcanza, isTrue);
      expect(a.intereses, lessThanOrEqualTo(b.intereses));
      expect((a.orden.first.deuda, b.orden.first.deuda, a.saldos.last), (2, 1, 0));
    });

    test('un presupuesto que no cubre los intereses no alcanza', () {
      final PlanDeDeudas p = simular(
        <DeudaSimple>[deuda(1, 10000000, 4000, 10000)],
        10000,
        Estrategia.avalancha,
      );
      expect(p.alcanza, isFalse);
    });

    test('el signo de porcentaje va pegado salvo en español', () {
      expect(enPorciento(38, 'es'), '38\u00a0%');
      expect(enPorciento(38, 'en'), '38%');
      expect(enPorciento(38, 'pt'), '38%');
    });

    test('la tasa mensual de un 12 % EA es cercana a 0,95 %', () {
      expect(tasaMensual(1200), closeTo(0.0094888, 1e-6));
    });
  });

  test('el aporte de una meta reparte lo que falta redondeando hacia arriba', () {
    expect(<int>[aporte(1000, 3), aporte(0, 3), aporte(-5, 3)], <int>[334, 0, 0]);
  });

  test('El Cuaderno: la última cuota absorbe el redondeo y los abonos van en orden', () {
    final List<Cuota> c = calendario(1000, 3, 15, d('2027-01-01'), 400);
    expect(c.map((Cuota q) => q.monto), <int>[333, 333, 334]);
    expect(c.map((Cuota q) => q.pagado), <int>[333, 67, 0]);
    expect(c.last.fecha, '2027-01-31');
    expect(conInteres(100000, 1000), 110000);
  });

  group('grupos', () {
    test('las partes iguales reparten el residuo', () {
      expect(partesIguales(100, 3), <int>[34, 33, 33]);
    });

    test('se simplifica a las menos transferencias', () {
      final List<Transferencia> t = simplificar(<int, int>{1: 200, 2: -100, 3: -100});
      expect(t.length, 2);
      expect(t.every((Transferencia x) => x.para == 1 && x.monto == 100), isTrue);
      final Transferencia u = simplificar(<int, int>{1: 50, 2: -50, 3: 0}).single;
      expect((u.de, u.para, u.monto), (2, 1, 50));
    });
  });

  group('fechas de cobro', () {
    test('el 31 cae al final del mes corto y vuelve al 31', () {
      expect(siguienteCobro(d('2027-01-31'), 'monthly', 31), d('2027-02-28'));
      expect(siguienteCobro(d('2027-02-28'), 'monthly', 31), d('2027-03-31'));
      expect(siguienteCobro(d('2028-02-29'), 'yearly', 29), d('2029-02-28'));
      expect(siguienteCobro(d('2027-01-31'), 'weekly', 31), d('2027-02-07'));
      expect(cobrosAlAno('quarterly'), 4);
    });

    test('el próximo día del mes', () {
      expect(proximoDiaDelMes(d('2027-02-10'), 31), d('2027-02-28'));
      expect(proximoDiaDelMes(d('2028-02-10'), 31), d('2028-02-29'));
      expect(proximoDiaDelMes(d('2026-12-20'), 5), d('2027-01-05'));
      expect(proximoDiaDelMes(d('2026-12-05'), 5), d('2026-12-05'));
    });
  });
}
