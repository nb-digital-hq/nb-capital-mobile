import 'package:drift/drift.dart';

import '../database/app_database.dart';
import 'base.dart';
import 'dinero.dart';
import 'error.dart';

const List<String> tiposDeCuenta = <String>[
  'cash',
  'bank',
  'savings',
  'credit_card',
  'digital_wallet',
  'investment',
  'loan',
];

/// Una cuenta con lo que hay en ella. El saldo nunca se guarda: es el inicial más sus
/// movimientos, así que no hay dos verdades que puedan divergir.
class CuentaConSaldo {
  const CuentaConSaldo(this.fila, this.saldo);

  final Cuenta fila;
  final int saldo;
}

/// Una transferencia es una sola fila: resta en `account_id` y suma en `counter_account_id`.
const String saldoSql = '''a.opening_balance_minor
    + coalesce((SELECT sum(CASE t.kind WHEN 'income' THEN t.amount_minor
                                       WHEN 'adjustment' THEN t.amount_minor
                                       ELSE -t.amount_minor END)
                FROM transactions t WHERE t.account_id = a.id AND t.pending = 0), 0)
    + coalesce((SELECT sum(t.amount_minor) FROM transactions t
                WHERE t.counter_account_id = a.id AND t.kind = 'transfer' AND t.pending = 0), 0)''';

void _validar(AccountsCompanion c) {
  exigirNombre(c.name, 60);
  bool dia(Value<int?> d) => d.value == null || d.value! >= 1 && d.value! <= 31;
  exigir(
    tiposDeCuenta.contains(c.kind.value) &&
        monedaValida(c.currency.value) &&
        (!c.statementDay.present || dia(c.statementDay)) &&
        (!c.dueDay.present || dia(c.dueDay)) &&
        (!c.creditLimitMinor.present || (c.creditLimitMinor.value ?? 0) >= 0) &&
        (!c.lastFour.present ||
            c.lastFour.value == null ||
            RegExp(r'^\d{4}$').hasMatch(c.lastFour.value!)),
  );
}

extension Cuentas on AppDatabase {
  Future<List<CuentaConSaldo>> cuentas({bool conArchivadas = false}) async => <CuentaConSaldo>[
    for (final QueryRow r in await consulta(
      '''SELECT a.*, $saldoSql AS saldo FROM accounts a WHERE (? OR a.archived = 0)
         ORDER BY a.archived, a.sort_order, a.id''',
      <Object?>[conArchivadas],
    ))
      CuentaConSaldo(await accounts.mapFromRow(r), r.read<int>('saldo')),
  ];

  /// Inserta una cuenta al final. Se llama dentro de [Reglas.escribir].
  Future<int> insertarCuenta(AccountsCompanion c) async {
    _validar(c);
    final int orden = await entero('SELECT coalesce(max(sort_order), 0) + 1 FROM accounts');
    return into(accounts).insert(c.copyWith(sortOrder: Value(orden)));
  }

  Future<bool> cuentaConMovimientos(int id) async =>
      await entero(
        '''SELECT EXISTS (SELECT 1 FROM transactions
             WHERE account_id = ?1 OR counter_account_id = ?1)''',
        <Object?>[id],
      ) ==
      1;

  /// Cambiar la moneda de una cuenta con movimientos sumaría pesos como si fueran dólares.
  Future<int> guardarCuenta(AccountsCompanion c, {int? id}) => escribir(() async {
    if (id == null) return insertarCuenta(c);
    _validar(c);
    if (await monedaDeCuenta(id) != c.currency.value && await cuentaConMovimientos(id)) {
      throw const ErrorCapital(CodigoError.cuentaEnUso);
    }
    await editar(accounts, c, id);
    return id;
  });

  Future<void> archivarCuenta(int id, bool archivar) =>
      escribir(() => editar(accounts, AccountsCompanion(archived: Value(archivar)), id));

  /// Solo sin movimientos: el borrado en cascada se llevaría su historial y el de las cuentas
  /// con las que hizo transferencias. Con ellos se archiva.
  Future<void> borrarCuenta(int id) => escribir(() async {
    if (await cuentaConMovimientos(id)) throw const ErrorCapital(CodigoError.cuentaEnUso);
    await cambiar('DELETE FROM accounts WHERE id = ?', <Object?>[id]);
  });

  Future<void> ordenarCuentas(List<int> ids) => escribir(() async {
    for (int i = 0; i < ids.length; i++) {
      await cambiar('UPDATE accounts SET sort_order = ? WHERE id = ?', <Object?>[i, ids[i]]);
    }
  });

  Future<String> monedaDeCuenta(int id) async =>
      (await una('SELECT currency FROM accounts WHERE id = ?', <Object?>[
        id,
      ]))?.read<String>('currency') ??
      (throw const ErrorCapital(CodigoError.noExiste));
}
