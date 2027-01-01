import 'dart:math' as math;

import 'package:drift/drift.dart';

import '../database/app_database.dart';
import 'base.dart';
import 'calculadoras.dart';
import 'categorias.dart';
import 'dinero.dart';
import 'error.dart';
import 'fechas.dart';
import 'movimientos.dart';
import 'tasas.dart';

const List<String> tiposDeDeuda = <String>[
  'credit_card',
  'loan',
  'personal',
  'mortgage',
  'vehicle',
  'student',
];

class DeudaConAvance {
  const DeudaConAvance(
    this.fila, {
    required this.interesesPagados,
    required this.cuotaBase,
    required this.saldoBase,
    this.ultimoPago,
  });

  final Deuda fila;
  final int interesesPagados;

  /// La cuota mínima y el saldo en la moneda principal; `null` si falta la tasa.
  final int? cuotaBase;
  final int? saldoBase;

  /// Fecha del último pago registrado, el que se puede deshacer.
  final String? ultimoPago;

  bool get cerrada => fila.closedAt != null;

  /// Porcentaje del capital ya liquidado.
  int get avancePct => fila.principalMinor <= 0
      ? 100
      : (math.max(0, fila.principalMinor - fila.balanceMinor) * 100 ~/ fila.principalMinor).clamp(
          0,
          100,
        );

  DeudaSimple? get simple => saldoBase == null || cuotaBase == null
      ? null
      : DeudaSimple(
          id: fila.id,
          nombre: fila.name,
          saldo: saldoBase!,
          tasaBp: fila.annualRateBp,
          cuota: cuotaBase!,
        );
}

extension Deudas on AppDatabase {
  Future<List<DeudaConAvance>> deudas() async {
    final String base = await moneda();
    final Cambio cambio = Cambio(await tasas());
    return <DeudaConAvance>[
      for (final QueryRow r in await consulta('''SELECT d.*,
              coalesce((SELECT sum(interest_minor) FROM debt_payments p WHERE p.debt_id = d.id), 0)
                  AS intereses,
              (SELECT paid_on FROM debt_payments p WHERE p.debt_id = d.id ORDER BY p.id DESC LIMIT 1)
                  AS ultimo
           FROM debts d ORDER BY d.closed_at IS NOT NULL, d.balance_minor DESC, d.id'''))
        () {
          final Deuda d = debts.map(r.data);
          return DeudaConAvance(
            d,
            interesesPagados: r.read<int>('intereses'),
            cuotaBase: cambio.convertir(d.minPaymentMinor, d.currency, base),
            saldoBase: cambio.convertir(d.balanceMinor, d.currency, base),
            ultimoPago: r.read<String?>('ultimo'),
          );
        }(),
    ];
  }

  Future<int> guardarDeuda(DebtsCompanion d, {int? id}) {
    exigirNombre(d.name, 60);
    exigirMonto(d.principalMinor.value, cero: true);
    exigirMonto(d.balanceMinor.value, cero: true);
    exigirMonto(d.minPaymentMinor.value, cero: true);
    final int? dia = d.dueDay.present ? d.dueDay.value : null;
    exigir(
      tiposDeDeuda.contains(d.kind.value) &&
          d.annualRateBp.value >= 0 &&
          d.annualRateBp.value <= 50000 &&
          monedaValida(d.currency.value) &&
          (dia == null || dia >= 1 && dia <= 31) &&
          deClave(d.startedOn.value) != null,
    );
    return guardar(debts, d.copyWith(name: Value(d.name.value.trim())), id);
  }

  Future<void> borrarDeuda(int id) => borrarDe(debts, id);

  /// Registra un pago: separa el interés del mes del capital, baja el saldo y cierra la deuda
  /// si llega a cero. Con [cuenta], crea también el gasto en la moneda de esa cuenta.
  ///
  /// El interés de un mes se cobra una sola vez, aunque se pague en partes, y nunca sale del
  /// abono extra, que va entero a capital. Siempre `monto = interés + capital`.
  Future<void> pagarDeuda(
    int deuda,
    int monto, {
    int extra = 0,
    required String fecha,
    int? cuenta,
  }) {
    exigirMonto(monto);
    exigir(extra >= 0 && extra <= monto && deClave(fecha) != null);
    return escribir(() async {
      final Deuda d =
          await (select(debts)..where((Debts t) => t.id.equals(deuda))).getSingleOrNull() ??
          (throw const ErrorCapital(CodigoError.noExiste));
      final int yaCobrado = await entero(
        '''SELECT coalesce(sum(interest_minor), 0) FROM debt_payments
           WHERE debt_id = ? AND substr(paid_on, 1, 7) = ?''',
        <Object?>[deuda, fecha.substring(0, 7)],
      );
      final int delMes = (interesMensual(d.balanceMinor, d.annualRateBp) - yaCobrado).clamp(
        0,
        monto - extra,
      );
      final int capital = math.min(monto - delMes, d.balanceMinor);
      final int? mov = cuenta == null
          ? null
          : await insertarMovimiento(
              TransactionsCompanion(
                accountId: Value(cuenta),
                kind: const Value('expense'),
                amountMinor: Value(await enMonedaDeCuenta(monto, d.currency, cuenta)),
                occurredOn: Value(fecha),
                description: Value(d.name),
                categoryId: Value(await categoriaPorClave('interest_paid')),
              ),
            );
      await cambiar(
        '''INSERT INTO debt_payments
             (debt_id, amount_minor, extra_minor, interest_minor, paid_on, transaction_id)
           VALUES (?, ?, ?, ?, ?, ?)''',
        <Object?>[deuda, monto, extra, monto - capital, fecha, mov],
      );
      final int queda = d.balanceMinor - capital;
      await editar(
        debts,
        DebtsCompanion(
          balanceMinor: Value(queda),
          closedAt: Value(queda == 0 ? textoHora(ahora()) : null),
        ),
        deuda,
      );
    });
  }

  /// Devuelve el capital del último pago al saldo, reabre la deuda y borra el gasto que creó.
  Future<void> deshacerPagoDeuda(int deuda) => escribir(() async {
    final QueryRow p =
        await una(
          '''SELECT id, amount_minor - interest_minor AS capital, transaction_id FROM debt_payments
             WHERE debt_id = ? ORDER BY id DESC LIMIT 1''',
          <Object?>[deuda],
        ) ??
        (throw const ErrorCapital(CodigoError.noExiste));
    await cambiar('DELETE FROM debt_payments WHERE id = ?', <Object?>[p.read<int>('id')]);
    final int? mov = p.read<int?>('transaction_id');
    if (mov != null) await quitarMovimientos(<int>[mov]);
    await cambiar(
      'UPDATE debts SET balance_minor = balance_minor + ?, closed_at = NULL WHERE id = ?',
      <Object?>[p.read<int>('capital'), deuda],
    );
  });
}

/// Simula pagar las deudas abiertas en la moneda principal. Las que no tienen tasa quedan
/// fuera y el plan dice cuáles.
PlanDeDeudas planDeDeudas(List<DeudaConAvance> deudas, int presupuesto, Estrategia estrategia) {
  final Iterable<DeudaConAvance> abiertas = deudas.where((DeudaConAvance d) => !d.cerrada);
  return simular(
    <DeudaSimple>[for (final DeudaConAvance d in abiertas) ?d.simple],
    presupuesto,
    estrategia,
    sinTasa: <String>{
      for (final DeudaConAvance d in abiertas)
        if (d.simple == null) d.fila.currency,
    }.toList(),
  );
}
