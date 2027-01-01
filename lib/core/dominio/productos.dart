import 'dart:math' as math;

import 'package:drift/drift.dart';

import '../database/app_database.dart';
import 'base.dart';
import 'calculadoras.dart';
import 'cuentas.dart';
import 'dinero.dart';
import 'error.dart';
import 'fechas.dart';

/// Lo que conviene saber de una tarjeta de crédito hoy.
class EstadoTarjeta {
  EstadoTarjeta(CuentaConSaldo c, DateTime hoy)
    : cuenta = c.fila,
      deuda = math.max(0, -c.saldo),
      proximoCorte = _dia(hoy, c.fila.statementDay),
      proximoPago = _dia(hoy, c.fila.dueDay),
      diaOptimo = c.fila.statementDay == null ? null : _optimo(hoy, c.fila.statementDay!),
      diasDeGracia = c.fila.statementDay == null || c.fila.dueDay == null
          ? null
          : diasDeFinanciacion(hoy, c.fila.statementDay!, c.fila.dueDay!);

  final Cuenta cuenta;
  final int deuda;
  final DateTime? proximoCorte;
  final DateTime? proximoPago;

  /// El mejor día para comprar: el siguiente al corte.
  final DateTime? diaOptimo;

  /// Días sin intereses si se compra hoy.
  final int? diasDeGracia;

  /// Uso del cupo, de 0 a 100 o más.
  int? get usoPct {
    final int? cupo = cuenta.creditLimitMinor;
    return cupo == null || cupo <= 0 ? null : deuda * 100 ~/ cupo;
  }

  int? get manejoAnual => cuenta.handlingFeeMinor == null ? null : cuenta.handlingFeeMinor! * 12;

  static DateTime? _dia(DateTime hoy, int? d) => d == null ? null : proximoDiaDelMes(hoy, d);

  static DateTime _optimo(DateTime hoy, int corte) {
    final DateTime ayer = masDias(hoy, -1);
    return proximoDiaDelMes(ayer, corte) == ayer ? hoy : masDias(proximoDiaDelMes(hoy, corte), 1);
  }
}

/// Días entre comprar [hoy] y el pago que cubre esa compra.
int diasDeFinanciacion(DateTime hoy, int diaCorte, int diaPago) =>
    diasEntre(hoy, proximoDiaDelMes(masDias(proximoDiaDelMes(hoy, diaCorte), 1), diaPago));

class CdtConRendimiento {
  CdtConRendimiento(this.fila, DateTime hoy)
    : rendimiento = rendimientoCdt(
        fila.principalMinor,
        fila.annualRateBp,
        fila.termDays,
        fila.withholdingBp,
      ),
      vence = masDias(deClave(fila.openedOn) ?? hoy, fila.termDays),
      _hoy = hoy;

  final Cdt fila;
  final RendimientoCdt rendimiento;
  final DateTime vence;
  final DateTime _hoy;

  int get diasRestantes => diasEntre(_hoy, vence);
}

extension Productos on AppDatabase {
  Future<List<EstadoTarjeta>> tarjetas() async => <EstadoTarjeta>[
    for (final CuentaConSaldo c in await cuentas())
      if (c.fila.kind == 'credit_card') EstadoTarjeta(c, hoy()),
  ];

  Future<List<CdtConRendimiento>> cdts() async => <CdtConRendimiento>[
    for (final QueryRow r in await consulta(
      'SELECT * FROM term_deposits ORDER BY closed_at IS NOT NULL, opened_on, id',
    ))
      CdtConRendimiento(await termDeposits.mapFromRow(r), hoy()),
  ];

  Future<int> guardarCdt(TermDepositsCompanion c, {int? id}) {
    exigirNombre(c.institution, 60);
    exigirMonto(c.principalMinor.value);
    exigir(
      monedaValida(c.currency.value) &&
          c.annualRateBp.value >= 0 &&
          c.annualRateBp.value <= 10000 &&
          c.termDays.value >= 1 &&
          c.termDays.value <= 3650 &&
          c.withholdingBp.value >= 0 &&
          c.withholdingBp.value <= 10000 &&
          deClave(c.openedOn.value) != null,
    );
    return guardar(termDeposits, c, id);
  }

  Future<void> cerrarCdt(int id, bool cerrar) => escribir(
    () => editar(
      termDeposits,
      TermDepositsCompanion(closedAt: Value(cerrar ? textoHora(ahora()) : null)),
      id,
    ),
  );

  Future<void> borrarCdt(int id) => borrarDe(termDeposits, id);
}
