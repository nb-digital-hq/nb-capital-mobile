import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nb_capital/core/database/app_database.dart';
import 'package:nb_capital/core/dominio/cuaderno.dart';
import 'package:nb_capital/core/dominio/cuentas.dart';
import 'package:nb_capital/core/dominio/error.dart';
import 'package:nb_capital/core/dominio/fechas.dart';
import 'package:nb_capital/core/dominio/movimientos.dart';
import 'package:nb_capital/core/dominio/perfil.dart';
import 'package:nb_capital/core/dominio/suscripciones.dart';

export 'package:drift/drift.dart' show QueryRow, Value;
export 'package:flutter_test/flutter_test.dart';
export 'package:nb_capital/core/database/app_database.dart';
export 'package:nb_capital/core/dominio/error.dart';

AccountsCompanion cuentaNueva(
  String nombre, {
  String moneda = 'COP',
  String tipo = 'cash',
  int saldo = 0,
}) => AccountsCompanion(
  name: Value(nombre),
  kind: Value(tipo),
  currency: Value(moneda),
  openingBalanceMinor: Value(saldo),
);

DateTime dia(String clave) => deClave(clave)!;

/// Una base en memoria el 20 de noviembre de 2026 a las 9:00, con 100.000 pesos en efectivo.
Future<AppDatabase> baseConPerfil() async {
  fijarHora(DateTime(2026, 11, 20, 9));
  final AppDatabase db = AppDatabase(NativeDatabase.memory());
  addTearDown(() async {
    fijarHora(null);
    await db.close();
  });
  await db.completarBienvenida(
    nombre: 'Nate',
    moneda: 'COP',
    pais: 'CO',
    dias: <int>[30, 15],
    cuentas: <AccountsCompanion>[cuentaNueva('Efectivo', saldo: 10000000)],
    idioma: 'es',
  );
  return db;
}

TransactionsCompanion movimientoNuevo(
  int monto, {
  int cuenta = 1,
  String tipo = 'expense',
  String fecha = '2026-11-20',
  int? categoria,
  int? bolsillo,
  int? hacia,
  bool pendiente = false,
}) => TransactionsCompanion(
  accountId: Value(cuenta),
  kind: Value(tipo),
  amountMinor: Value(monto),
  occurredOn: Value(fecha),
  description: const Value('Prueba'),
  categoryId: Value(categoria),
  pocketId: Value(bolsillo),
  counterAccountId: Value(hacia),
  pending: Value(pendiente),
);

Future<int> gastar(
  AppDatabase db,
  int monto, {
  String fecha = '2026-11-20',
  bool pendiente = false,
}) => db.guardarMovimiento(movimientoNuevo(monto, fecha: fecha, pendiente: pendiente));

/// Una suscripción mensual que se cobra el 1 de diciembre de 2026.
Future<int> suscribir(AppDatabase db, {String? finPrueba}) => db.guardarSuscripcion(
  nombre: 'Música',
  monto: 1690000,
  moneda: 'COP',
  ciclo: 'monthly',
  proximoCobro: '2026-12-01',
  avisarDiasAntes: 3,
  finPrueba: finPrueba,
);

/// Un préstamo del Cuaderno de 1.000 pesos en dos cuotas, con 500 ya abonados.
Future<int> prestar(AppDatabase db) async {
  final int cliente = await db.guardarCliente('Laura');
  final int acuerdo = await db.crearAcuerdo(
    cliente: cliente,
    tipo: 'loan',
    descripcion: 'Préstamo',
    total: 100000,
    moneda: 'COP',
    interesBp: 0,
    cuotas: 2,
    cadaDias: 15,
    inicio: '2026-11-20',
  );
  await db.abonar(acuerdo, 50000, '2026-11-20');
  return cliente;
}

Matcher falla(CodigoError codigo) =>
    throwsA(isA<ErrorCapital>().having((ErrorCapital e) => e.codigo, 'codigo', codigo));

Future<int> saldo(AppDatabase db, [int cuenta = 1]) async =>
    (await db.cuentas()).firstWhere((CuentaConSaldo c) => c.fila.id == cuenta).saldo;
