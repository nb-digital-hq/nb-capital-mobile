import 'package:drift/drift.dart';

import '../database/app_database.dart';
import 'base.dart';
import 'bolsillos.dart';
import 'cuentas.dart';
import 'dinero.dart';
import 'error.dart';
import 'fechas.dart';
import 'tasas.dart';

const List<String> tiposDeMovimiento = <String>['income', 'expense', 'transfer', 'adjustment'];
const Set<String> _origenes = <String>{'manual', 'import', 'receipt', 'qr_dian', 'voice', 'hub'};

/// Qué movimientos se enseñan.
class FiltroMovimientos {
  const FiltroMovimientos({
    this.cuenta,
    this.categoria,
    this.tipo,
    this.desde,
    this.hasta,
    this.texto = '',
  });

  final int? cuenta;
  final int? categoria;
  final String? tipo;
  final String? desde;
  final String? hasta;
  final String texto;

  bool get vacio =>
      cuenta == null &&
      categoria == null &&
      tipo == null &&
      desde == null &&
      hasta == null &&
      texto.trim().isEmpty;

  @override
  bool operator ==(Object other) =>
      other is FiltroMovimientos &&
      other.cuenta == cuenta &&
      other.categoria == categoria &&
      other.tipo == tipo &&
      other.desde == desde &&
      other.hasta == hasta &&
      other.texto == texto;

  @override
  int get hashCode => Object.hash(cuenta, categoria, tipo, desde, hasta, texto);
}

class PaginaMovimientos {
  const PaginaMovimientos(this.filas, this.total);

  final List<Movimiento> filas;
  final int total;
}

extension Movimientos on AppDatabase {
  /// Comprueba y completa un movimiento: la moneda es siempre la de su cuenta.
  Future<TransactionsCompanion> _revisar(TransactionsCompanion m) async {
    final String tipo = m.kind.value;
    final int monto = m.amountMinor.value;
    final int? contra = m.counterAccountId.present ? m.counterAccountId.value : null;
    final int cuotas = m.installments.present ? m.installments.value : 1;
    final String descripcion = m.description.present ? m.description.value.trim() : '';
    final String? notas = m.notes.present ? limpio(m.notes.value) : null;
    exigir(
      tiposDeMovimiento.contains(tipo) &&
          monto != 0 &&
          monto.abs() <= montoMaximo &&
          (tipo == 'adjustment' || monto > 0) &&
          deClave(m.occurredOn.value) != null &&
          descripcion.runes.length <= 200 &&
          (notas == null || notas.runes.length <= 2000) &&
          cuotas >= 1 &&
          cuotas <= 120 &&
          (tipo == 'transfer') == (contra != null) &&
          contra != m.accountId.value,
    );
    final String moneda = await monedaDeCuenta(m.accountId.value);
    // Con un solo monto por fila, 100 dólares llegarían como 100 pesos.
    if (contra != null && await monedaDeCuenta(contra) != moneda) {
      throw const ErrorCapital(CodigoError.monedasDistintas);
    }
    return m.copyWith(
      currency: Value(moneda),
      description: Value(descripcion),
      merchant: Value(m.merchant.present ? limpio(m.merchant.value) : null),
      notes: Value(notas),
      installments: Value(cuotas),
    );
  }

  /// Un monto en la moneda de la cuenta que lo paga. Sin tasa es mejor pedirla que registrar
  /// otra cantidad.
  Future<int> enMonedaDeCuenta(int monto, String moneda, int cuenta) async =>
      await convertir(monto, moneda, await monedaDeCuenta(cuenta)) ??
      (throw const ErrorCapital(CodigoError.faltaTasa));

  /// Vuelve a poner el descuento del bolsillo de un gasto. Los bolsillos viven en la moneda
  /// principal: un gasto en otra se descuenta convertido.
  Future<void> _sincronizarBolsillo(int id) async {
    await cambiar('DELETE FROM pocket_movements WHERE transaction_id = ?', <Object?>[id]);
    final QueryRow? g = await una(
      '''SELECT pocket_id, amount_minor, currency, occurred_on FROM transactions
         WHERE id = ? AND kind = 'expense' AND pocket_id IS NOT NULL''',
      <Object?>[id],
    );
    if (g != null) {
      final int enBase =
          await convertir(
            g.read<int>('amount_minor'),
            g.read<String>('currency'),
            await moneda(),
          ) ??
          (throw const ErrorCapital(CodigoError.faltaTasa));
      await cambiar(
        '''INSERT INTO pocket_movements (pocket_id, amount_minor, occurred_on, reason, transaction_id)
           VALUES (?, ?, ?, 'spend', ?)''',
        <Object?>[g.read<int>('pocket_id'), -enBase, g.read<String>('occurred_on'), id],
      );
    }
    await recalcularBolsillos();
  }

  /// Inserta un movimiento. Se llama dentro de [Reglas.escribir].
  Future<int> insertarMovimiento(TransactionsCompanion m, {String origen = 'manual'}) async {
    exigir(_origenes.contains(origen));
    final int id = await into(transactions)
        .insert((await _revisar(m)).copyWith(source: Value(origen)));
    await _sincronizarBolsillo(id);
    return id;
  }

  Future<int> guardarMovimiento(TransactionsCompanion m, {int? id, String origen = 'manual'}) =>
      escribir(() async {
        if (id == null) return insertarMovimiento(m, origen: origen);
        await editar(transactions, await _revisar(m), id);
        await _sincronizarBolsillo(id);
        return id;
      });

  /// Borra movimientos con su descuento del bolsillo. Dentro de [Reglas.escribir].
  Future<void> quitarMovimientos(Iterable<int> ids) async {
    for (final int id in ids) {
      await cambiar('DELETE FROM pocket_movements WHERE transaction_id = ?', <Object?>[id]);
      await cambiar('DELETE FROM transactions WHERE id = ?', <Object?>[id]);
    }
    await recalcularBolsillos();
  }

  Future<void> borrarMovimientos(Iterable<int> ids) => escribir(() => quitarMovimientos(ids));

  /// Devuelve a su sitio movimientos recién borrados, con su descuento del bolsillo.
  Future<void> restaurarMovimientos(Iterable<Movimiento> filas) => escribir(() async {
    for (final Movimiento m in filas) {
      await into(transactions).insert(m);
      await _sincronizarBolsillo(m.id);
    }
  });

  /// Una categoría de gasto no llega a los ingresos que hubiera en la selección, ni al revés.
  Future<void> recategorizar(Iterable<int> ids, int? categoria) => escribir(() async {
    for (final int id in ids) {
      await cambiar(
        '''UPDATE transactions SET category_id = ?2 WHERE id = ?1
             AND (?2 IS NULL OR kind = (SELECT kind FROM categories WHERE id = ?2))''',
        <Object?>[id, categoria],
      );
    }
  });

  Future<PaginaMovimientos> movimientos(
    FiltroMovimientos f, {
    int limite = 100,
    int desde = 0,
  }) async {
    final List<String> donde = <String>['1 = 1'];
    final List<Object?> args = <Object?>[];
    void si(Object? valor, String sql, [int veces = 1]) {
      if (valor == null) return;
      donde.add(sql);
      args.addAll(List<Object?>.filled(veces, valor));
    }

    si(f.cuenta, '(account_id = ? OR counter_account_id = ?)', 2);
    si(f.categoria, 'category_id = ?');
    si(f.tipo, 'kind = ?');
    si(f.desde, 'occurred_on >= ?');
    si(f.hasta, 'occurred_on <= ?');
    final String t = f.texto.trim().replaceAll(RegExp('[%_]'), '');
    si(
      t.isEmpty ? null : '%$t%',
      "(description LIKE ? OR coalesce(merchant, '') LIKE ? OR coalesce(notes, '') LIKE ?)",
      3,
    );
    final String w = donde.join(' AND ');
    return PaginaMovimientos(<Movimiento>[
      for (final QueryRow r in await consulta(
        'SELECT * FROM transactions WHERE $w ORDER BY occurred_on DESC, id DESC LIMIT ? OFFSET ?',
        <Object?>[...args, limite, desde],
      ))
        await transactions.mapFromRow(r),
    ], await entero('SELECT count(*) FROM transactions WHERE $w', args));
  }

  Future<Movimiento?> movimiento(int id) =>
      (select(transactions)..where((Transactions t) => t.id.equals(id))).getSingleOrNull();
}
