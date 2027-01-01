// Recorrido de proceso con el servidor real del escritorio, lanzado por su prueba
// `dos_telefonos_reales_sincronizan_a_traves_del_escritorio`. Datos sintéticos, nunca un teléfono.
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nb_capital/core/database/app_database.dart';
import 'package:nb_capital/core/database/sincronizacion/motor.dart';
import 'package:nb_capital/core/dominio/cuaderno.dart';
import 'package:nb_capital/core/dominio/movimientos.dart';
import 'package:nb_capital/core/network/sincronizacion/credenciales.dart';
import 'package:nb_capital/core/network/sincronizacion/sincronizador.dart';

class Almacen implements AlmacenSeguroDeEnlace {
  Almacen(this.valor);
  String? valor;
  @override
  Future<String?> leer() async => valor;
  @override
  Future<void> escribir(String valor) async => this.valor = valor;
}

Future<int> entero(AppDatabase db, String sql) async =>
    (await db.customSelect(sql).getSingle()).data.values.single as int;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final ruta = Platform.environment['NB_CAPITAL_QA_ENLACE'];
  test('dos teléfonos sincronizan a través del escritorio', () async {
    final enlace = jsonDecode(File(ruta!).readAsStringSync()) as Map<String, Object?>;
    final telefonos = (enlace['telefonos']! as List).cast<Map<String, Object?>>();
    Future<(AppDatabase, SincronizadorConPc)> telefono(Map<String, Object?> t) async {
      final db = AppDatabase(NativeDatabase.memory());
      final almacen = Almacen(
        jsonEncode({
          'version': 1,
          'nodo': t['nodo'],
          'pc': {
            'host': enlace['host'],
            'puerto': enlace['puerto'],
            'huella': enlace['huella'],
            'nodo': t['pc'],
            'credencial': t['credencial'],
          },
        }),
      );
      return (
        db,
        SincronizadorConPc(
          motor: MotorDeSincronizacion(db),
          credenciales: CredencialesDelEnlace(almacen),
          autorizado: () => true,
          ahora: DateTime.now,
        ),
      );
    }

    final (a, syncA) = await telefono(telefonos[0]);
    final (b, syncB) = await telefono(telefonos[1]);
    // La cuenta la creó el escritorio: llega con la primera sincronización.
    await syncA.sincronizar();
    final cuenta = await entero(a, 'SELECT id FROM accounts');
    await a.guardarMovimiento(
      TransactionsCompanion(
        accountId: Value(cuenta),
        kind: const Value('expense'),
        amountMinor: const Value(500),
        occurredOn: const Value('2026-11-20'),
        description: const Value('Café'),
      ),
    );
    await a.guardarCliente('Marta Ríos');
    final primero = await syncA.sincronizar();
    expect(primero.enviados, greaterThanOrEqualTo(2));

    await syncB.sincronizar();
    const total = 'SELECT sum(amount_minor) FROM transactions';
    expect(await entero(b, total), 500);
    expect(await entero(b, 'SELECT count(*) FROM notebook_clients'), 1);
    expect(await entero(b, "SELECT count(*) FROM accounts WHERE name = 'Efectivo'"), 1);

    await a.customStatement('UPDATE transactions SET amount_minor = 600');
    await syncA.sincronizar();
    await syncB.sincronizar();
    expect(await entero(b, total), 600);
    expect((await MotorDeSincronizacion(a).resumen()).pendientes, 0);

    // Edición simultánea: B queda en revisión, elige la versión del escritorio y se lo avisa.
    await b.customStatement('UPDATE transactions SET amount_minor = 700');
    await a.customStatement('UPDATE transactions SET amount_minor = 800');
    await syncA.sincronizar();
    final enConflicto = await syncB.sincronizar();
    expect(enConflicto.enRevision, 1);
    final motorB = MotorDeSincronizacion(b);
    final registro = (await motorB.enRevision()).single.registro;
    await motorB.usarLaDelEquipo(registro);
    await syncB.sincronizar();
    expect(await motorB.resolucionesPendientes(), isEmpty);
    expect((await motorB.resumen()).enRevision, 0);
    expect(await entero(b, total), 800);
    await a.close();
    await b.close();
  }, skip: ruta == null ? 'lo lanza la prueba de proceso del escritorio' : false);
}
