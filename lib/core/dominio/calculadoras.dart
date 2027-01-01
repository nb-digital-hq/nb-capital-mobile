import 'dart:math' as math;

import 'dinero.dart';

/// Las cuentas del Laboratorio y de los productos financieros. Todo puro: sin base ni reloj.

/// Tasa mensual equivalente a una efectiva anual en puntos básicos.
double tasaMensual(int eaBp) => math.pow(1 + eaBp / 10000, 1 / 12).toDouble() - 1;

int interesMensual(int saldo, int eaBp) => (saldo * tasaMensual(eaBp)).round();

class CostoCuotas {
  const CostoCuotas(this.cuota, this.total, this.intereses);

  final int cuota;
  final int total;
  final int intereses;
}

/// Cuota fija (sistema francés) de [monto] a [cuotas] meses.
CostoCuotas costoCuotas(int monto, int cuotas, int eaBp) {
  if (cuotas <= 1) return CostoCuotas(monto, monto, 0);
  final double i = tasaMensual(eaBp);
  final int cuota = (i == 0 ? monto / cuotas : monto * i / (1 - math.pow(1 + i, -cuotas))).round();
  return CostoCuotas(cuota, cuota * cuotas, cuota * cuotas - monto);
}

class CostoAvance {
  const CostoAvance({
    required this.cuota,
    required this.comision,
    required this.intereses,
    required this.total,
    required this.sobrecostoBp,
  });

  final int cuota;
  final int comision;
  final int intereses;
  final int total;

  /// Cuánto más de lo recibido se paga.
  final int sobrecostoBp;
}

/// Un adelanto causa intereses desde el primer día, aun a una sola cuota, y suma una comisión.
CostoAvance costoAvance(int monto, int cuotas, int eaBp, int comision) {
  final int m = math.max(monto, 0), c = math.max(comision, 0);
  final int unMes = interesMensual(m, eaBp);
  final CostoCuotas base = cuotas <= 1
      ? CostoCuotas(m + unMes, m + unMes, unMes)
      : costoCuotas(m, cuotas, eaBp);
  final int total = base.total + c;
  return CostoAvance(
    cuota: base.cuota,
    comision: c,
    intereses: base.intereses,
    total: total,
    sobrecostoBp: m == 0 ? 0 : math.max(0, (total - m) * 10000 ~/ m),
  );
}

class FilaAmortizacion {
  const FilaAmortizacion(this.mes, this.cuota, this.interes, this.capital, this.saldo);

  final int mes;
  final int cuota;
  final int interes;
  final int capital;
  final int saldo;
}

class Amortizacion {
  const Amortizacion(this.cuota, this.meses, this.tabla);

  final int cuota;
  final int meses;
  final List<FilaAmortizacion> tabla;

  int get totalIntereses => tabla.fold(0, (int s, FilaAmortizacion f) => s + f.interes);
}

/// Tabla de cuota fija con un abono extra mensual opcional, que acorta el plazo.
Amortizacion amortizar(int capital, int eaBp, int plazo, {int extra = 0}) {
  final int cuota = plazo <= 1 ? capital : costoCuotas(capital, plazo, eaBp).cuota;
  final List<FilaAmortizacion> tabla = <FilaAmortizacion>[];
  int saldo = capital, mes = 0;
  while (saldo > 0 && mes < 1200) {
    mes++;
    final int interes = interesMensual(saldo, eaBp);
    // La última cuota absorbe el residuo del redondeo, como hacen los bancos, en vez de
    // abrir un mes extra de unos pesos.
    final int pago = mes >= math.max(plazo, 1)
        ? saldo + interes
        : math.min(cuota + math.max(extra, 0), saldo + interes);
    final int aCapital = pago - interes;
    if (aCapital <= 0) break;
    saldo -= aCapital;
    tabla.add(FilaAmortizacion(mes, pago, interes, aCapital, saldo));
  }
  return Amortizacion(cuota, mes, tabla);
}

class Crecimiento {
  const Crecimiento(this.total, this.aportado, this.porAno);

  final int total;
  final int aportado;

  /// Saldo al final de cada año.
  final List<int> porAno;

  int get rendimiento => total - aportado;
}

/// Interés compuesto mensual con aporte al final de cada mes.
Crecimiento interesCompuesto(int inicial, int aporteMensual, int eaBp, int anos) {
  final double i = tasaMensual(eaBp);
  double saldo = inicial.toDouble();
  final List<int> porAno = <int>[];
  for (int m = 1; m <= anos * 12; m++) {
    saldo = saldo * (1 + i) + aporteMensual;
    if (m % 12 == 0) porAno.add(saldo.round());
  }
  return Crecimiento(saldo.round(), inicial + aporteMensual * anos * 12, porAno);
}

class ImpactoAbonoCapital {
  const ImpactoAbonoCapital({
    required this.mesesAntes,
    required this.mesesDespues,
    required this.ahorroPlazo,
    required this.cuotaNueva,
    required this.ahorroCuota,
  });

  final int mesesAntes;
  final int mesesDespues;
  final int ahorroPlazo;
  final int cuotaNueva;
  final int ahorroCuota;
}

/// Un abono único a capital: qué se ahorra si se reduce el plazo o si se reduce la cuota.
ImpactoAbonoCapital abonoACapital(int saldo, int eaBp, int meses, int abono) {
  final Amortizacion antes = amortizar(saldo, eaBp, meses);
  final int nuevo = math.max(0, saldo - abono);
  int s = nuevo, n = 0, intereses = 0;
  while (s > 0 && n < 1200) {
    n++;
    final int i = interesMensual(s, eaBp);
    intereses += i;
    s -= math.min(math.max(antes.cuota - i, 1), s);
  }
  final Amortizacion conCuota = amortizar(nuevo, eaBp, meses);
  return ImpactoAbonoCapital(
    mesesAntes: antes.meses,
    mesesDespues: n,
    ahorroPlazo: antes.totalIntereses - intereses,
    cuotaNueva: conCuota.cuota,
    ahorroCuota: antes.totalIntereses - conCuota.totalIntereses,
  );
}

class RendimientoCdt {
  const RendimientoCdt(this.bruto, this.retencion);

  final int bruto;
  final int retencion;

  int get neto => bruto - retencion;
}

/// Rendimiento de un CDT: capitalización efectiva anual por días, base 365.
RendimientoCdt rendimientoCdt(int capital, int eaBp, int dias, int retencionBp) {
  final int bruto = (capital * (math.pow(1 + eaBp / 10000, dias / 365) - 1)).round();
  return RendimientoCdt(bruto, parteBp(bruto, retencionBp));
}

// --- Deudas -------------------------------------------------------------------------

enum Estrategia {
  /// Primero la de menor saldo: victorias rápidas.
  bolaDeNieve,

  /// Primero la de mayor tasa: menos interés.
  avalancha,
}

/// Una deuda para simular, ya en la moneda principal.
class DeudaSimple {
  const DeudaSimple({
    required this.id,
    required this.nombre,
    required this.saldo,
    required this.tasaBp,
    required this.cuota,
  });

  final int id;
  final String nombre;
  final int saldo;
  final int tasaBp;
  final int cuota;
}

class Liquidacion {
  const Liquidacion(this.deuda, this.nombre, this.mes);

  final int deuda;
  final String nombre;

  /// 1 es el próximo mes.
  final int mes;
}

class PlanDeDeudas {
  const PlanDeDeudas({
    required this.meses,
    required this.intereses,
    required this.orden,
    required this.saldos,
    required this.alcanza,
    this.sinTasa = const <String>[],
  });

  final int meses;
  final int intereses;
  final List<Liquidacion> orden;

  /// Saldo total al final de cada mes.
  final List<int> saldos;

  /// `false` si el presupuesto no alcanza ni para los intereses.
  final bool alcanza;

  /// Monedas de las deudas que quedaron fuera por falta de tasa.
  final List<String> sinTasa;
}

/// Más de cincuenta años es una deuda que no se paga con ese presupuesto.
const int _maximoMeses = 600;

/// Paga siempre las mínimas; lo que sobra va a la prioritaria, y al liquidarla su cuota pasa
/// a la siguiente.
PlanDeDeudas simular(
  List<DeudaSimple> deudas,
  int presupuesto,
  Estrategia estrategia, {
  List<String> sinTasa = const <String>[],
}) {
  final List<DeudaSimple> v = deudas.where((DeudaSimple d) => d.saldo > 0).toList()
    ..sort((DeudaSimple a, DeudaSimple b) {
      final int saldo = a.saldo.compareTo(b.saldo), tasa = b.tasaBp.compareTo(a.tasaBp);
      final List<int> orden = <int>[
        if (estrategia == Estrategia.bolaDeNieve) ...<int>[saldo, tasa] else ...<int>[tasa, saldo],
        a.id.compareTo(b.id),
      ];
      return orden.firstWhere((int x) => x != 0, orElse: () => 0);
    });
  final List<int> s = <int>[for (final DeudaSimple d in v) d.saldo];
  final List<Liquidacion> orden = <Liquidacion>[];
  final List<int> saldos = <int>[];
  int meses = 0, intereses = 0;
  bool alcanza = true;
  while (s.any((int x) => x > 0)) {
    meses++;
    if (meses > _maximoMeses) {
      alcanza = false;
      break;
    }
    int disponible = presupuesto;
    for (int k = 0; k < s.length; k++) {
      if (s[k] == 0) continue;
      final int i = interesMensual(s[k], v[k].tasaBp);
      s[k] += i;
      intereses += i;
    }
    void pagar(int k, int tope) {
      if (s[k] == 0 || disponible <= 0) return;
      final int pago = math.min(math.min(tope, s[k]), disponible);
      s[k] -= pago;
      disponible -= pago;
    }

    for (int k = 0; k < s.length; k++) {
      pagar(k, v[k].cuota);
    }
    for (int k = 0; k < s.length; k++) {
      pagar(k, s[k]);
    }
    for (int k = 0; k < s.length; k++) {
      if (s[k] == 0 && !orden.any((Liquidacion l) => l.deuda == v[k].id)) {
        orden.add(Liquidacion(v[k].id, v[k].nombre, meses));
      }
    }
    saldos.add(s.fold(0, (int a, int b) => a + b));
    if (disponible == presupuesto && s.any((int x) => x > 0)) {
      alcanza = false;
      break;
    }
  }
  return PlanDeDeudas(
    meses: meses,
    intereses: intereses,
    orden: orden,
    saldos: saldos,
    alcanza: alcanza,
    sinTasa: sinTasa,
  );
}
