import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nb_capital/core/database/app_database.dart';
import 'package:nb_capital/core/database/sincronizacion/motor.dart';
import 'package:nb_capital/core/sync/contrato.dart';
import 'package:nb_capital/core/sync/esquema_compartido.dart';
import 'package:sqlite3/sqlite3.dart' show sqlite3;

Future<int> entero(AppDatabase db, String sql) async =>
    (await db.customSelect(sql).getSingle()).data.values.single as int;

CambioSincronizado deseo(String registro, int base, int precio, {String id = 'c'}) =>
    CambioSincronizado.desdeJson({
      'id': id * 32,
      'registro': registro,
      'entidad': 'deseo',
      'base': base,
      'operacion': 'guardar',
      'datos': <String, Object?>{
        'title': 'Audífonos',
        'price_minor': precio,
        'currency': 'COP',
        'priority': 2,
        'need_level': 'want',
        'pocket_id': null,
        'wanted_by': null,
        'bought_at': null,
        'discarded_at': null,
      },
    });

Future<void> gasto(AppDatabase db, int monto, {String? huella}) async {
  await db.customStatement(
    'INSERT INTO accounts (name, kind, currency) '
    "SELECT 'Billetera', 'cash', 'COP' WHERE NOT EXISTS (SELECT 1 FROM accounts)",
  );
  await db.customStatement(
    'INSERT INTO transactions (account_id, kind, amount_minor, currency, occurred_on, fingerprint) '
    "SELECT id, 'expense', $monto, 'COP', '2026-12-01', ? FROM accounts",
    [huella],
  );
}

void main() {
  late AppDatabase db;
  late MotorDeSincronizacion motor;
  final pc = 'e' * 32;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    motor = MotorDeSincronizacion(db);
    await db.customSelect('SELECT 1').get();
  });
  tearDown(() => db.close());

  test('la base nueva instala identidades, diario y disparadores', () async {
    expect(db.schemaVersion, AppDatabase.versionDelEsquema);
    await db.customStatement(
      "INSERT INTO wishes (title, price_minor, currency) VALUES ('Audífonos', 250, 'COP')",
    );
    expect(await entero(db, "SELECT count(*) FROM sc_sync_identidades WHERE tabla = 'wishes'"), 1);
    expect(await entero(db, 'SELECT count(*) FROM sc_sync_diario'), greaterThan(0));
    final pendientes = await motor.pendientes();
    final propio = pendientes.where((c) => c.entidad == EntidadSincronizada.deseo).single;
    expect(propio.base, 0);
    expect(propio.datos!['price_minor'], 250);
    expect(propio.datos!.containsKey('created_at'), isFalse);
  });

  test(
    'confirmar deja el registro compartido y una edición nueva vuelve a estar pendiente',
    () async {
      await db.customStatement(
        "INSERT INTO wishes (title, price_minor, currency) VALUES ('Audífonos', 250, 'COP')",
      );
      final lote = await motor.pendientes();
      final propio = lote.where((c) => c.entidad == EntidadSincronizada.deseo).toList();
      await motor.confirmar(propio, [ResultadoDelPc(propio.single.id, 'aplicado', 1)]);
      expect(
        (await motor.pendientes()).where((c) => c.entidad == EntidadSincronizada.deseo),
        isEmpty,
      );
      await db.customStatement('UPDATE wishes SET price_minor = 300');
      final otra = (await motor.pendientes())
          .where((c) => c.entidad == EntidadSincronizada.deseo)
          .single;
      expect(otra.base, 1);
    },
  );

  test('lo recibido del escritorio se aplica una vez, sin eco', () async {
    final registro = 'a' * 32;
    expect(await motor.aplicar(pc, [deseo(registro, 0, 500)]), 1);
    expect(await motor.aplicar(pc, [deseo(registro, 0, 500)]), 0);
    expect(await entero(db, 'SELECT sum(price_minor) FROM wishes'), 500);
    // Lo que llegó del escritorio no se le devuelve.
    expect((await motor.pendientes()).where((c) => c.registro == registro), isEmpty);
    await motor.aplicar(pc, [
      CambioSincronizado.desdeJson({
        'id': 'd' * 32,
        'registro': registro,
        'entidad': 'deseo',
        'base': 1,
        'operacion': 'eliminar',
      }),
    ]);
    expect(await entero(db, 'SELECT count(*) FROM wishes'), 0);
  });

  test(
    'una edición local sin enviar no se pisa; una decisión posterior del escritorio sí',
    () async {
      final registro = 'a' * 32;
      await motor.aplicar(pc, [deseo(registro, 0, 500)]);
      await db.customStatement('UPDATE wishes SET price_minor = 600');
      await motor.aplicar(pc, [deseo(registro, 1, 700, id: 'f')]);
      expect(await entero(db, 'SELECT price_minor FROM wishes'), 600);
      final enviado = (await motor.pendientes()).where((c) => c.registro == registro).toList();
      await motor.confirmar(enviado, [ResultadoDelPc(enviado.single.id, 'conflicto', 2)]);
      expect((await motor.resumen()).enRevision, 1);
      // La resolución del escritorio llega con una revisión posterior.
      await motor.aplicar(pc, [deseo(registro, 3, 650, id: '9')]);
      expect(await entero(db, 'SELECT price_minor FROM wishes'), 650);
      expect((await motor.resumen()).enRevision, 0);
    },
  );

  test('en revisión se ve lo local y «usar la del PC» trae la versión del escritorio', () async {
    final registro = 'a' * 32;
    await motor.aplicar(pc, [deseo(registro, 0, 500)]);
    await db.customStatement('UPDATE wishes SET price_minor = 600');
    await motor.aplicar(pc, [deseo(registro, 1, 700, id: 'f')]);
    final enviado = (await motor.pendientes()).where((c) => c.registro == registro).toList();
    await motor.confirmar(enviado, [ResultadoDelPc(enviado.single.id, 'conflicto', 2)]);
    await motor.guardarCursor(pc, 'b' * 32, 7, '2026-11-20T10:00:00.000');
    final revision = await motor.enRevision();
    expect(revision.single.entidad, 'deseo');
    expect(revision.single.datos!['price_minor'], 600);
    await motor.usarLaDelEquipo(registro);
    expect((await motor.resumen()).enRevision, 0);
    expect((await motor.pendientes()).where((c) => c.registro == registro), isEmpty);
    expect((await motor.cursor(pc)).cursor, 0);
    // Queda en cola el aviso al escritorio, sin duplicarse, hasta que lo confirme.
    await motor.usarLaDelEquipo(registro);
    expect(await motor.resolucionesPendientes(), [registro]);
    await motor.retirarResoluciones(['b' * 32]);
    expect(await motor.resolucionesPendientes(), [registro]);
    await motor.retirarResoluciones([registro]);
    expect(await motor.resolucionesPendientes(), isEmpty);
    // Al volver a pedir el diario, la versión del escritorio se aplica.
    await motor.aplicar(pc, [deseo(registro, 1, 700, id: 'f')]);
    expect(await entero(db, 'SELECT price_minor FROM wishes'), 700);
  });

  /// Lo que traería un PC con sus propios datos, antes de que el teléfono comparta.
  Future<void> recibirDe(Future<void> Function(AppDatabase) datos) async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final otra = AppDatabase(NativeDatabase.memory());
    await datos(otra);
    await motor.aplicar(pc, await MotorDeSincronizacion(otra).pendientes());
    await otra.close();
  }

  test('en la primera unión dos gastos a mano de la misma cuenta se conservan', () async {
    await gasto(db, 12000);
    await recibirDe((otra) => gasto(otra, 45000));
    expect((await motor.resumen()).enRevision, 0);
    expect(await entero(db, 'SELECT count(*) FROM accounts'), 1);
    expect(await entero(db, 'SELECT count(*) FROM transactions'), 2);
    expect(await entero(db, 'SELECT sum(amount_minor) FROM transactions'), 57000);
  });

  test('el mismo movimiento importado en los dos equipos no se duplica', () async {
    await gasto(db, 12000, huella: 'abc');
    await recibirDe((otra) => gasto(otra, 12000, huella: 'abc'));
    expect(await entero(db, 'SELECT count(*) FROM transactions'), 1);
  });

  test('los datos del escritorio se validan contra el contrato', () async {
    final malo = CambioSincronizado.desdeJson({
      'id': '1' * 32,
      'registro': '2' * 32,
      'entidad': 'deseo',
      'base': 0,
      'operacion': 'guardar',
      'datos': <String, Object?>{...deseo('2' * 32, 0, 1).datos!, 'price_minor': 'DROP'},
    });
    expect(await motor.aplicar(pc, [malo]), 0);
    expect(await entero(db, 'SELECT count(*) FROM wishes'), 0);
  });

  test(
    'una copia del esquema 1 conserva los datos y da identidad a cada registro previo',
    () async {
      final carpeta = Directory.systemTemp.createTempSync('nb-sync-v1-');
      try {
        final archivo = File('${carpeta.path}/base.sqlite');
        final v1 = sqlite3.open(archivo.path)
          ..execute(esquemaInicial)
          ..execute('PRAGMA user_version = 1')
          ..execute(
            "INSERT INTO wishes (title, price_minor, currency) VALUES ('Audífonos', 300, 'COP')",
          );
        v1.close();
        final actual = AppDatabase(NativeDatabase(archivo));
        try {
          expect(await entero(actual, 'PRAGMA user_version'), AppDatabase.versionDelEsquema);
          expect(await entero(actual, 'SELECT sum(price_minor) FROM wishes'), 300);
          final previo = (await MotorDeSincronizacion(
            actual,
          ).pendientes()).where((c) => c.entidad == EntidadSincronizada.deseo).single;
          expect(previo.base, 0);
        } finally {
          await actual.close();
        }
      } finally {
        carpeta.deleteSync(recursive: true);
      }
    },
  );

  test('actualizar desde la 1.0.0 conserva todo, con su identidad, y suma lo nuevo', () async {
    final carpeta = Directory.systemTemp.createTempSync('nb-sync-v3-');
    try {
      final archivo = File('${carpeta.path}/base.sqlite');
      final v3 = sqlite3.open(archivo.path)
        ..execute(esquemaInicial)
        ..execute(esquemaSincronizacion)
        ..execute(migracionesPosterioresSincronizacion.first)
        ..execute('PRAGMA user_version = 3')
        ..execute("INSERT INTO goals (title, target_minor, currency) VALUES ('Viaje', 900, 'COP')");
      final String antes =
          v3
                  .select("SELECT registro FROM sc_sync_identidades WHERE tabla = 'goals'")
                  .single
                  .values
                  .single!
              as String;
      v3.close();
      final actual = AppDatabase(NativeDatabase(archivo));
      try {
        expect(await entero(actual, 'PRAGMA user_version'), AppDatabase.versionDelEsquema);
        expect(
          await entero(actual, 'SELECT sum(target_minor) FROM goals WHERE scene IS NULL'),
          900,
        );
        expect(await entero(actual, 'SELECT count(*) FROM shop_products'), 0);
        expect(
          await entero(
            actual,
            "SELECT count(*) FROM sc_sync_identidades WHERE tabla = 'goals' AND registro = '$antes'",
          ),
          1,
        );
        // Lo nuevo de una meta de antes también viaja.
        await actual.customStatement("UPDATE goals SET scene = 'beach'");
        expect(
          (await MotorDeSincronizacion(
            actual,
          ).pendientes()).where((c) => c.entidad == EntidadSincronizada.meta).single.registro,
          antes,
        );
      } finally {
        await actual.close();
      }
    } finally {
      carpeta.deleteSync(recursive: true);
    }
  });
}
