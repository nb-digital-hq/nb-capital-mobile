import 'dart:convert';

import 'package:drift/drift.dart';

import '../database/app_database.dart';
import 'base.dart';
import 'dinero.dart';
import 'error.dart';
import 'fechas.dart';
import 'movimientos.dart';
import 'tasas.dart';

const List<String> ciclos = <String>['weekly', 'monthly', 'quarterly', 'semiannual', 'yearly'];

/// Preferencia local: el día 29, 30 o 31 de cada suscripción que se cobra a fin de mes.
/// `next_charge_on` solo guarda la fecha siguiente, y tras un febrero ya no se sabría si era
/// el 28 o el 31.
const String _prefDias = 'dias_de_cobro';

int cobrosAlAno(String ciclo) => switch (ciclo) {
  'weekly' => 52,
  'monthly' => 12,
  'quarterly' => 4,
  'semiannual' => 2,
  _ => 1,
};

/// El cobro siguiente a [fecha] en el día [dia], o en el último si el mes es más corto:
/// 31 de enero → 28 de febrero → 31 de marzo.
DateTime siguienteCobro(DateTime fecha, String ciclo, int dia) {
  if (ciclo == 'weekly') return masDias(fecha, 7);
  final DateTime d = masMeses(fecha, 12 ~/ cobrosAlAno(ciclo));
  return DateTime(d.year, d.month, dia.clamp(1, ultimoDia(d.year, d.month)));
}

/// El día en que se cobra: el recordado si [fecha] cayó en el último día de un mes más corto.
int _diaDeCobro(DateTime fecha, int? recordado) =>
    recordado != null && recordado > fecha.day && fecha.day == ultimoDia(fecha.year, fecha.month)
    ? recordado
    : fecha.day;

class SuscripcionConCosto {
  const SuscripcionConCosto(this.fila, this.anualBase);

  final Suscripcion fila;

  /// El costo anual en la moneda principal; `null` si falta la tasa.
  final int? anualBase;

  int get anual => fila.amountMinor * cobrosAlAno(fila.cycle);
  bool get cancelada => fila.cancelledOn != null;
}

/// Una posible suscripción encontrada en los gastos.
class Candidata {
  const Candidata({
    required this.comercio,
    required this.monto,
    required this.moneda,
    required this.veces,
    required this.proximo,
    required this.cuenta,
  });

  final String comercio;
  final int monto;
  final String moneda;
  final int veces;

  /// El primer cobro mensual desde hoy.
  final String proximo;
  final int cuenta;
}

extension Suscripciones on AppDatabase {
  Future<Map<String, Object?>> _diasDeCobro() async {
    final String? t = await readUiPreference(_prefDias);
    final Object? v = t == null ? null : jsonDecode(t);
    return v is Map<String, Object?> ? v : <String, Object?>{};
  }

  Future<void> _recordarDia(int id, int dia) async {
    final Map<String, Object?> dias = await _diasDeCobro();
    if (dia > 28) {
      dias['$id'] = dia;
    } else if (dias.remove('$id') == null) {
      return;
    }
    await writeUiPreference(_prefDias, jsonEncode(dias));
  }

  Future<List<SuscripcionConCosto>> suscripciones() async {
    final String base = await moneda();
    final Cambio cambio = Cambio(await tasas());
    return <SuscripcionConCosto>[
      for (final QueryRow r in await consulta(
        'SELECT * FROM subscriptions ORDER BY cancelled_on IS NOT NULL, next_charge_on, id',
      ))
        () {
          final Suscripcion s = subscriptions.map(r.data);
          return SuscripcionConCosto(
            s,
            cambio.convertir(s.amountMinor * cobrosAlAno(s.cycle), s.currency, base),
          );
        }(),
    ];
  }

  Future<int> guardarSuscripcion({
    required String nombre,
    required int monto,
    required String moneda,
    required String ciclo,
    required String proximoCobro,
    required int avisarDiasAntes,
    String? finPrueba,
    int? cuenta,
    int? categoria,
    int? id,
  }) {
    exigirNombre(Value<String>(nombre), 60);
    exigirMonto(monto);
    final DateTime? cobro = deClave(proximoCobro);
    exigir(
      monedaValida(moneda) &&
          ciclos.contains(ciclo) &&
          cobro != null &&
          (finPrueba == null || deClave(finPrueba) != null) &&
          avisarDiasAntes >= 0 &&
          avisarDiasAntes <= 30,
    );
    return escribir(() async {
      final SubscriptionsCompanion s = SubscriptionsCompanion(
        name: Value(nombre.trim()),
        amountMinor: Value(monto),
        currency: Value(moneda),
        cycle: Value(ciclo),
        nextChargeOn: Value(proximoCobro),
        trialEndsOn: Value(finPrueba),
        accountId: Value(cuenta),
        categoryId: Value(categoria),
        remindDaysBefore: Value(avisarDiasAntes),
      );
      if (id == null) {
        final int nueva = await into(subscriptions).insert(s);
        await _recordarDia(nueva, cobro!.day);
        return nueva;
      }
      final String? antes = (await una(
        'SELECT next_charge_on AS f FROM subscriptions WHERE id = ?',
        <Object?>[id],
      ))?.read<String>('f');
      // Cambiar el nombre de una que hoy cae el 28 de febrero no le quita su día 31.
      if (antes != proximoCobro) await _recordarDia(id, cobro!.day);
      await editar(subscriptions, s, id);
      return id;
    });
  }

  Future<void> cancelarSuscripcion(int id, bool cancelar) => escribir(
    () => editar(
      subscriptions,
      SubscriptionsCompanion(cancelledOn: Value(cancelar ? clave(hoy()) : null)),
      id,
    ),
  );

  Future<void> borrarSuscripcion(int id) => escribir(() async {
    await cambiar('DELETE FROM subscriptions WHERE id = ?', <Object?>[id]);
    await _recordarDia(id, 0);
  });

  /// Registra el cobro: crea el gasto, si tiene cuenta, y adelanta la fecha.
  Future<void> cobrarSuscripcion(int id) => escribir(() async {
    final Suscripcion s =
        await (select(
          subscriptions,
        )..where((Subscriptions t) => t.id.equals(id))).getSingleOrNull() ??
        (throw const ErrorCapital(CodigoError.noExiste));
    final int? cuenta = s.accountId;
    if (cuenta != null) {
      await insertarMovimiento(
        TransactionsCompanion(
          accountId: Value(cuenta),
          kind: const Value('expense'),
          amountMinor: Value(await enMonedaDeCuenta(s.amountMinor, s.currency, cuenta)),
          occurredOn: Value(s.nextChargeOn),
          description: Value(s.name),
          merchant: Value(s.name),
          categoryId: Value(s.categoryId),
        ),
      );
    }
    final DateTime base = deClave(s.nextChargeOn) ?? hoy();
    final int dia = _diaDeCobro(base, (await _diasDeCobro())['$id'] as int?);
    await editar(
      subscriptions,
      SubscriptionsCompanion(
        nextChargeOn: Value(clave(siguienteCobro(base, s.cycle, dia))),
        trialEndsOn: const Value(null),
      ),
      id,
    );
  });

  /// Gastos del mismo comercio en al menos tres meses distintos, con montos que no varían más
  /// de un 10 %, y que aún no están en el radar.
  Future<List<Candidata>> candidatasASuscripcion() async {
    final DateTime h = hoy();
    return <Candidata>[
      for (final QueryRow r in await consulta(
        '''SELECT lower(trim(coalesce(merchant, description))) AS k,
              max(coalesce(merchant, description)) AS comercio, avg(amount_minor) AS monto,
              currency, count(DISTINCT substr(occurred_on, 1, 7)) AS veces,
              max(occurred_on) AS ultimo, max(account_id) AS cuenta
           FROM transactions WHERE kind = 'expense' AND occurred_on >= ? AND k <> ''
           GROUP BY k, currency
           HAVING veces >= 3 AND max(amount_minor) * 10 <= min(amount_minor) * 11
              AND k NOT IN (SELECT lower(trim(name)) FROM subscriptions)
           ORDER BY count(*) DESC LIMIT 20''',
        <Object?>[clave(masDias(h, -400))],
      ))
        () {
          final DateTime ultimo = deClave(r.read<String>('ultimo')) ?? h;
          DateTime d = siguienteCobro(ultimo, 'monthly', ultimo.day);
          while (d.isBefore(h)) {
            d = siguienteCobro(d, 'monthly', ultimo.day);
          }
          return Candidata(
            comercio: r.read<String>('comercio'),
            monto: r.read<double>('monto').round(),
            moneda: r.read<String>('currency'),
            veces: r.read<int>('veces'),
            proximo: clave(d),
            cuenta: r.read<int>('cuenta'),
          );
        }(),
    ];
  }
}
