import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nb_capital/core/database/app_database.dart';
import 'package:nb_capital/core/database/sincronizacion/motor.dart';
import 'package:nb_capital/core/network/sincronizacion/cliente.dart';
import 'package:nb_capital/core/network/sincronizacion/credenciales.dart';
import 'package:nb_capital/core/network/sincronizacion/sincronizador.dart';
import 'package:nb_capital/core/sync/contrato.dart';

import '../../../support/escritorio_sintetico.dart';

Future<int> entero(AppDatabase db, String sql) async =>
    (await db.customSelect(sql).getSingle()).data.values.single as int;

Future<void> perfil(AppDatabase db, String nombre, {int colchon = 3}) => db
    .into(db.userProfiles)
    .insert(UserProfilesCompanion.insert(name: nombre, emergencyMonthsGoal: Value(colchon)));

Future<void> deseo(AppDatabase db, int n, int precio) => db.customStatement(
  "INSERT INTO wishes (title, price_minor, currency) VALUES ('Deseo $n', $precio, 'COP')",
);

/// Una tasa por moneda y día: su clave es única en la base.
Future<void> tasa(AppDatabase db, String dia, int valor) => db.customStatement(
  'INSERT INTO exchange_rates (currency, base, rate, as_of) '
  "VALUES ('USD', 'COP', $valor, '$dia')",
);

/// Pasa al escritorio lo que tendría una instalación propia, con identidades distintas.
Future<void> llenar(EscritorioSintetico pc, Future<void> Function(AppDatabase) datos) async {
  final db = AppDatabase(NativeDatabase.memory());
  await datos(db);
  for (final c in await MotorDeSincronizacion(db).pendientes()) {
    pc.poner(c.registro, c.entidad.codigo, c.datos);
  }
  await db.close();
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final viejo = 'b' * 32;
  final nuevo = 'd' * 32;
  late AppDatabase db;
  late MotorDeSincronizacion motor;
  late AlmacenEmparejado almacen;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    motor = MotorDeSincronizacion(db);
    almacen = AlmacenEmparejado(nodoPc: viejo);
    await db.customSelect('SELECT 1').get();
  });
  tearDown(() => db.close());

  Future<ResumenDeSincronizacion> sincronizar(EscritorioSintetico pc) => SincronizadorConPc(
    motor: motor,
    credenciales: CredencialesDelEnlace(almacen),
    autorizado: () => true,
    ahora: () => DateTime.utc(2026, 12, 12),
    crearCanal: (_) => pc,
  ).sincronizar();

  test('un PC nuevo recibe el historial completo, también lo que vino del anterior', () async {
    await perfil(db, 'Persona de prueba');
    await deseo(db, 9, 250);
    await deseo(db, 12, 300);
    final pc1 = EscritorioSintetico(epoca: '1' * 32);
    await llenar(pc1, (otra) => deseo(otra, 20, 500));
    await sincronizar(pc1);
    expect(await entero(db, 'SELECT sum(price_minor) FROM wishes'), 1050);

    almacen.emparejar(nuevo);
    final pc2 = EscritorioSintetico(epoca: '2' * 32);
    await llenar(pc2, (otra) async {
      await perfil(otra, 'Persona de prueba');
      await deseo(otra, 22, 100);
    });
    await sincronizar(pc2);
    expect(await entero(db, 'SELECT sum(price_minor) FROM wishes'), 1150);
    final enPc2 = pc2.de('deseo').map((f) => f.datos!['price_minor']).toList()..sort();
    expect(enPc2, [100, 250, 300, 500]);
    // Repetir el ciclo no vuelve a enviar nada.
    pc2.lotes.clear();
    await sincronizar(pc2);
    expect(pc2.lotes, isEmpty);
    expect((await motor.resumen()).pendientes, 0);
  });

  test('un PC nuevo no añade una segunda persona al teléfono', () async {
    await perfil(db, 'Persona de prueba', colchon: 4);
    await sincronizar(EscritorioSintetico(epoca: '1' * 32));

    almacen.emparejar(nuevo);
    final pc2 = EscritorioSintetico(epoca: '2' * 32);
    await llenar(pc2, (otra) => perfil(otra, 'Persona de prueba', colchon: 6));
    final resumen = await sincronizar(pc2);
    expect(await entero(db, 'SELECT count(*) FROM user_profiles'), 1);
    expect(pc2.de('perfil'), hasLength(1));
    // Las dos versiones se conservan hasta que la persona elija.
    expect(await entero(db, 'SELECT emergency_months_goal FROM user_profiles'), 4);
    expect(resumen.enRevision, 1);
  });

  test('la misma tasa con otra identidad no detiene la sincronización para siempre', () async {
    await tasa(db, '2026-11-20', 9000);
    await sincronizar(EscritorioSintetico(epoca: '1' * 32));

    almacen.emparejar(nuevo);
    final pc2 = EscritorioSintetico(epoca: '2' * 32);
    await llenar(pc2, (otra) async {
      await tasa(otra, '2026-11-20', 4000);
      await deseo(otra, 22, 100);
    });
    await sincronizar(pc2);
    expect(await entero(db, 'SELECT CAST(rate AS INTEGER) FROM exchange_rates'), 9000);
    expect(await entero(db, 'SELECT count(*) FROM wishes'), 1);
  });

  test('un corte durante la primera lectura no deja el historial sin ofrecer', () async {
    await deseo(db, 9, 250);
    await sincronizar(EscritorioSintetico(epoca: '1' * 32));
    almacen.emparejar(nuevo);
    final pc2 = EscritorioSintetico(epoca: '2' * 32, limite: 1)..cortarEnPeticion = 2;
    await llenar(pc2, (otra) async {
      await deseo(otra, 20, 100);
      await deseo(otra, 21, 100);
      await deseo(otra, 22, 100);
    });
    await expectLater(sincronizar(pc2), throwsA(isA<FalloDeEnlace>()));
    await sincronizar(pc2);
    expect(pc2.de('deseo').map((f) => f.datos!['price_minor']), contains(250));
    expect(await entero(db, 'SELECT count(*) FROM wishes'), 4);
  });

  test('con el historial restaurado en el PC nuevo no aparecen conflictos', () async {
    await deseo(db, 9, 250);
    await deseo(db, 12, 300);
    final pc1 = EscritorioSintetico(epoca: '1' * 32);
    await sincronizar(pc1);
    almacen.emparejar(nuevo);
    // La copia del PC anterior trae las mismas identidades y revisiones.
    final pc2 = EscritorioSintetico(epoca: '2' * 32);
    pc1.filas.forEach((r, f) => pc2.poner(r, f.entidad, f.datos, revision: f.revision));
    final resumen = await sincronizar(pc2);
    expect(resumen.enRevision, 0);
    expect(pc2.conflictos, isEmpty);
    expect(await entero(db, 'SELECT count(*) FROM wishes'), 2);
  });

  test('al restaurar una copia antigua en el PC vuelve lo registrado después', () async {
    final pc = EscritorioSintetico(epoca: '1' * 32);
    await deseo(db, 9, 250);
    await sincronizar(pc);
    final registroViejo = pc.filas.keys.single;
    await deseo(db, 12, 300);
    await db.customStatement('UPDATE wishes SET price_minor = 275 WHERE price_minor = 250');
    await sincronizar(pc);
    expect(pc.de('deseo'), hasLength(2));

    // Copia anterior: solo el primer registro, en su primera versión.
    pc
      ..epoca = '3' * 32
      ..filas.removeWhere((r, _) => r != registroViejo);
    final previo = pc.filas[registroViejo]!;
    pc.poner(registroViejo, previo.entidad, {...previo.datos!, 'price_minor': 250}, revision: 1);
    await sincronizar(pc);
    final ml = pc.de('deseo').map((f) => f.datos!['price_minor']).toList()..sort();
    expect(ml, [275, 300]);
    expect(pc.conflictos, isEmpty);
    expect(await entero(db, 'SELECT sum(price_minor) FROM wishes'), 575);
  });

  test('con más de un lote pendiente, lo del teléfono no se sustituye en silencio', () async {
    for (var i = 0; i < 230; i++) {
      await db.customStatement(
        "INSERT INTO wishes (title, price_minor, currency) VALUES ('Deseo $i', 200, 'COP')",
      );
    }
    await tasa(db, '2026-11-20', 9000);
    await perfil(db, 'Persona de prueba', colchon: 4);
    final pc = EscritorioSintetico(epoca: '1' * 32);
    await llenar(pc, (otra) async {
      await tasa(otra, '2026-11-20', 4000);
      await perfil(otra, 'Persona de prueba', colchon: 6);
    });
    final resumen = await sincronizar(pc);
    expect(await entero(db, 'SELECT CAST(rate AS INTEGER) FROM exchange_rates'), 9000);
    expect(await entero(db, 'SELECT emergency_months_goal FROM user_profiles'), 4);
    expect(await entero(db, 'SELECT count(*) FROM user_profiles'), 1);
    expect(resumen.enRevision, 2);
    expect(pc.de('deseo'), hasLength(230));
  });

  test('un lote nunca pasa del máximo ni deja fuera lo que necesita', () async {
    for (var i = 0; i < 199; i++) {
      await db.customStatement(
        "INSERT INTO wishes (title, price_minor, currency) VALUES ('Deseo $i', 200, 'COP')",
      );
    }
    // El hito cae en el segundo lote y nunca viaja antes que su meta.
    await db.customStatement(
      "INSERT INTO goals (title, target_minor, currency) VALUES ('Viaje', 900000, 'COP')",
    );
    await db.customStatement(
      'INSERT INTO goal_milestones (goal_id, title, amount_minor) '
      "SELECT id, 'Pasajes', 300000 FROM goals",
    );
    final pc = EscritorioSintetico(epoca: '1' * 32);
    await sincronizar(pc);
    expect(pc.lotes.map((l) => l.length), everyElement(lessThanOrEqualTo(maxCambiosPorLote)));
    final aqui = <Object?>{};
    for (final lote in pc.lotes) {
      aqui.addAll(lote.map((c) => c['registro']));
      for (final c in lote.where((c) => c['entidad'] == 'hito')) {
        expect(aqui, contains((c['datos']! as Map)['goal_id']));
      }
    }
    expect(pc.de('hito'), hasLength(1));
  });

  test('en la primera unión se puede elegir la versión del PC', () async {
    // El teléfono propone su perfil sin haberlo compartido nunca y el escritorio lo
    // reconoce como el mismo, con otro contenido.
    await perfil(db, 'Persona de prueba', colchon: 4);
    final propio = (await motor.pendientes()).single;
    final pc = EscritorioSintetico(epoca: '1' * 32)
      ..poner(propio.registro, 'perfil', {...propio.datos!, 'emergency_months_goal': 6});
    expect((await sincronizar(pc)).enRevision, 1);
    await motor.usarLaDelEquipo(propio.registro);
    await sincronizar(pc);
    expect((await motor.resumen()).enRevision, 0);
    expect((await motor.resumen()).pendientes, 0);
    expect(await entero(db, 'SELECT emergency_months_goal FROM user_profiles'), 6);
  });

  test('una página del escritorio 1.0 algo mayor que el máximo se admite', () async {
    final pc = EscritorioSintetico(epoca: '1' * 32, limite: maxCambiosPorLote + 2);
    await llenar(pc, (otra) async {
      for (var i = 0; i < 202; i++) {
        await otra.customStatement(
          "INSERT INTO wishes (title, price_minor, currency) VALUES ('Deseo $i', 200, 'COP')",
        );
      }
    });
    // `pendientes` entrega 200; se completan a mano hasta pasar del máximo.
    for (var i = 0; pc.filas.length < 202; i++) {
      pc.poner('$i'.padLeft(32, 'f'), 'deseo', {
        ...pc.de('deseo').first.datos!,
        'title': 'Extra $i',
      });
    }
    await sincronizar(pc);
    expect(await entero(db, 'SELECT count(*) FROM wishes'), 202);
  });

  test('un registro que llega antes que su referencia se escribe cuando esta aparece', () async {
    final pc = EscritorioSintetico(epoca: '1' * 32, limite: 1);
    final meta = '7' * 32;
    await llenar(pc, (otra) async {
      await otra.customStatement(
        "INSERT INTO goals (title, target_minor, currency) VALUES ('Viaje', 900000, 'COP')",
      );
    });
    final datosDeMeta = pc.de('meta').single.datos!;
    pc.filas.clear();
    pc
      ..poner('8' * 32, 'hito', {
        'goal_id': meta,
        'title': 'Pasajes',
        'amount_minor': 300000,
        'due_on': null,
        'done_at': null,
      })
      ..poner(meta, 'meta', datosDeMeta);
    await sincronizar(pc);
    expect(await entero(db, 'SELECT count(*) FROM goal_milestones'), 1);
  });

  test('el saldo de un bolsillo se calcula aquí con los movimientos que llegan', () async {
    final pc = EscritorioSintetico(epoca: '1' * 32);
    await llenar(pc, (otra) async {
      await otra.customStatement("INSERT INTO pockets (name) VALUES ('Mercado')");
      for (final monto in [50000, -12000]) {
        await otra.customStatement(
          'INSERT INTO pocket_movements (pocket_id, amount_minor, occurred_on, reason) '
          "SELECT id, $monto, '2026-12-01', 'manual' FROM pockets",
        );
      }
    });
    await sincronizar(pc);
    expect(await entero(db, 'SELECT balance_minor FROM pockets'), 38000);
  });
}
