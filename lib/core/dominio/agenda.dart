import 'package:drift/drift.dart';

import '../database/app_database.dart';
import 'base.dart';
import 'cuaderno.dart';
import 'fechas.dart';
import 'productos.dart';

enum TipoVencimiento {
  suscripcion,
  pruebaGratis,
  corteTarjeta,
  pagoTarjeta,
  cuotaDeuda,
  cobroCuaderno,
  vencimientoCdt,
}

class Vencimiento {
  const Vencimiento({
    required this.tipo,
    required this.origen,
    required this.nombre,
    required this.fecha,
    this.monto,
    this.moneda,
  });

  final TipoVencimiento tipo;

  /// Id de la suscripción, cuenta, deuda, acuerdo o CDT.
  final int origen;
  final String nombre;

  /// `AAAA-MM-DD`.
  final String fecha;
  final int? monto;
  final String? moneda;
}

extension Agenda on AppDatabase {
  /// Lo que vence entre [desde] y [dias] después, por fecha. Lo que sigue sin resolver de antes
  /// (cobros de suscripción y cuotas del Cuaderno) también está, con su fecha real.
  Future<List<Vencimiento>> proximosVencimientos(DateTime desde, int dias) async {
    final DateTime hasta = masDias(desde, dias);
    bool dentro(DateTime? d) => d != null && !d.isBefore(desde) && !d.isAfter(hasta);
    final List<Vencimiento> v = <Vencimiento>[];

    for (final QueryRow r in await consulta(
      'SELECT * FROM subscriptions WHERE cancelled_on IS NULL',
    )) {
      final Suscripcion s = await subscriptions.mapFromRow(r);
      void anotar(TipoVencimiento tipo, DateTime d) => v.add(
        Vencimiento(
          tipo: tipo,
          origen: s.id,
          nombre: s.name,
          fecha: clave(d),
          monto: s.amountMinor,
          moneda: s.currency,
        ),
      );
      final DateTime? prueba = deClave(s.trialEndsOn);
      final bool acaba = dentro(prueba);
      if (acaba) anotar(TipoVencimiento.pruebaGratis, prueba!);
      final DateTime? cobro = deClave(s.nextChargeOn);
      if (cobro == null || cobro.isAfter(hasta)) continue;
      // El cobro que llega al acabar la prueba es el mismo hecho que su aviso.
      final int trasPrueba = acaba ? diasEntre(prueba!, cobro) : -1;
      if (trasPrueba != 0 && trasPrueba != 1) anotar(TipoVencimiento.suscripcion, cobro);
    }

    for (final QueryRow r in await consulta(
      "SELECT * FROM accounts WHERE kind = 'credit_card' AND archived = 0",
    )) {
      final Cuenta c = await accounts.mapFromRow(r);
      for (final (int? dia, TipoVencimiento tipo) in <(int?, TipoVencimiento)>[
        (c.statementDay, TipoVencimiento.corteTarjeta),
        (c.dueDay, TipoVencimiento.pagoTarjeta),
      ]) {
        if (dia == null) continue;
        final DateTime d = proximoDiaDelMes(desde, dia);
        if (dentro(d)) {
          v.add(Vencimiento(tipo: tipo, origen: c.id, nombre: c.name, fecha: clave(d)));
        }
      }
    }

    for (final QueryRow r in await consulta(
      'SELECT * FROM debts WHERE closed_at IS NULL AND due_day IS NOT NULL',
    )) {
      final Deuda x = await debts.mapFromRow(r);
      final DateTime d = proximoDiaDelMes(desde, x.dueDay!);
      if (dentro(d)) {
        v.add(
          Vencimiento(
            tipo: TipoVencimiento.cuotaDeuda,
            origen: x.id,
            nombre: x.name,
            fecha: clave(d),
            monto: x.minPaymentMinor,
            moneda: x.currency,
          ),
        );
      }
    }

    final String limite = clave(hasta);
    for (final AcuerdoConAbonos a in await acuerdos()) {
      final Cuota? q = a.cerrado ? null : a.proxima;
      if (q == null || q.fecha.compareTo(limite) > 0) continue;
      v.add(
        Vencimiento(
          tipo: TipoVencimiento.cobroCuaderno,
          origen: a.fila.id,
          nombre: a.cliente,
          fecha: q.fecha,
          monto: q.falta,
          moneda: a.fila.currency,
        ),
      );
    }

    for (final CdtConRendimiento c in await cdts()) {
      if (c.fila.closedAt != null || !dentro(c.vence)) continue;
      v.add(
        Vencimiento(
          tipo: TipoVencimiento.vencimientoCdt,
          origen: c.fila.id,
          nombre: c.fila.institution,
          fecha: clave(c.vence),
          monto: c.fila.principalMinor,
          moneda: c.fila.currency,
        ),
      );
    }

    return v..sort((Vencimiento a, Vencimiento b) {
      final int f = a.fecha.compareTo(b.fecha);
      return f != 0 ? f : a.nombre.compareTo(b.nombre);
    });
  }
}
