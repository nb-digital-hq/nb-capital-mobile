import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nb_capital/core/database/app_database.dart';
import 'package:nb_capital/core/database/sincronizacion/motor.dart';
import 'package:nb_capital/core/network/sincronizacion/credenciales.dart';
import 'package:nb_capital/core/network/sincronizacion/sincronizador.dart';

import '../../../support/escritorio_sintetico.dart';

/// Un teléfono 1.1.0 con escritorios de la 1.0.0 (nivel 1) y de la 1.1.0 (nivel 2).
void main() {
  final pc = 'b' * 32;
  late AppDatabase db;
  late MotorDeSincronizacion motor;
  late AlmacenEmparejado almacen;
  late EscritorioSintetico escritorio;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    motor = MotorDeSincronizacion(db);
    almacen = AlmacenEmparejado(nodoPc: pc);
    escritorio = EscritorioSintetico(epoca: '1' * 32)..nivelPropio = 1;
    await db.customSelect('SELECT 1').get();
  });
  tearDown(() => db.close());

  Future<ResumenDeSincronizacion> sincronizar() => SincronizadorConPc(
    motor: motor,
    credenciales: CredencialesDelEnlace(almacen),
    autorizado: () => true,
    ahora: () => DateTime.utc(2026, 12, 31),
    crearCanal: (_) => escritorio,
  ).sincronizar();

  Future<void> meta(String titulo, {String? escena}) => db.customStatement(
    'INSERT INTO goals (title, target_minor, currency, scene) VALUES (?, 100, ?, ?)',
    <Object?>[titulo, 'COP', escena],
  );
  Future<Map<String, Object?>> laMeta() async =>
      (await db.customSelect('SELECT title, scene FROM goals').getSingle()).data;
  String registro() => escritorio.filas.keys.single;
  void enElPc(Map<String, Object?> cambios) {
    final FilaDelEscritorio f = escritorio.filas.values.single;
    escritorio.poner(registro(), 'meta', {...f.datos!, ...cambios});
  }

  /// Lo que hace la migración: columnas nuevas y vacías, sin tocar la revisión.
  void actualizarElPc([Map<String, Object?> nuevas = const {'scene': null, 'photo': null}]) {
    escritorio.nivelPropio = 2;
    final FilaDelEscritorio f = escritorio.filas.values.single;
    escritorio.poner(
      registro(),
      'meta',
      {...f.datos!, ...nuevas},
      origen: f.origen,
      revision: f.revision,
    );
  }

  test('con un escritorio de la 1.0.0 no viaja nada que él no conozca', () async {
    await meta('Viaje', escena: 'travel');
    await db.customStatement("INSERT INTO month_closes (month, steps) VALUES ('2026-11', 'next')");
    final r = await sincronizar();
    expect(r.enviados, 1);
    expect(r.enRevision, 0);
    expect(escritorio.filas.values.single.datos!.containsKey('scene'), isFalse);
    // Lo nuevo espera sin repetir envíos ni dar la meta por cambiada.
    escritorio.lotes.clear();
    await sincronizar();
    expect(escritorio.lotes, isEmpty);
  });

  test('una edición de la 1.0.0 no borra aquí la ilustración', () async {
    await meta('Viaje', escena: 'travel');
    await sincronizar();
    enElPc({'title': 'Viaje largo'});
    await sincronizar();
    expect(await laMeta(), {'title': 'Viaje largo', 'scene': 'travel'});
  });

  test('al actualizarse el escritorio llega lo que esperaba, y se conserva lo de aquí', () async {
    await meta('Viaje', escena: 'travel');
    await db.customStatement("INSERT INTO month_closes (month, steps) VALUES ('2026-11', 'next')");
    await sincronizar();
    actualizarElPc();
    await sincronizar();
    expect(escritorio.de('cierre_mes'), hasLength(1));
    expect(escritorio.de('meta').single.datos!['scene'], 'travel');
    expect((await laMeta())['scene'], 'travel');
    expect((await motor.resumen()).enRevision, 0);
    escritorio.lotes.clear();
    await sincronizar();
    expect(escritorio.lotes, isEmpty);
  });

  test('una edición pendiente al actualizar no borra la ilustración puesta en el PC', () async {
    await meta('Viaje');
    await sincronizar();
    // El escritorio ya es 1.1.0 y le puso ilustración; la última edición fue del teléfono.
    actualizarElPc({'scene': 'home', 'photo': null});
    await db.customStatement("UPDATE goals SET title = 'Viaje corto'");
    await sincronizar();
    expect(escritorio.de('meta').single.datos!['scene'], 'home');
    expect(escritorio.de('meta').single.datos!['title'], 'Viaje corto');
    expect(await laMeta(), {'title': 'Viaje corto', 'scene': 'home'});
    expect(escritorio.conflictos, isEmpty);
  });

  test('un corte al subir de nivel no deja nada sin recibir', () async {
    await meta('Viaje');
    await sincronizar();
    escritorio = _paginado(escritorio)..nivelPropio = 2;
    for (final m in ['2026-08', '2026-09', '2026-10']) {
      escritorio.poner(m.hashCode.toRadixString(16).padLeft(32, '0'), 'cierre_mes', {
        'month': m,
        'steps': '',
        'closed_at': null,
      });
    }
    escritorio.cortarEnPeticion = 3;
    await expectLater(sincronizar(), throwsA(anything));
    await sincronizar();
    expect(
      (await db.customSelect('SELECT count(*) AS n FROM month_closes').getSingle()).read<int>('n'),
      3,
    );
    expect(await motor.nivelCon(pc), (nivel: 2, subiendo: false));
  });

  test('un teléfono recién vinculado empieza en el nivel común, sin leer dos veces', () async {
    escritorio.nivelPropio = 2;
    await meta('Viaje', escena: 'travel');
    await sincronizar();
    expect(escritorio.de('meta').single.datos!['scene'], 'travel');
    expect(await motor.nivelCon(pc), (nivel: 2, subiendo: false));
  });
}

/// El mismo escritorio, de registro en registro.
EscritorioSintetico _paginado(EscritorioSintetico e) {
  final EscritorioSintetico otro = EscritorioSintetico(epoca: e.epoca, limite: 1);
  e.filas.forEach(
    (String r, FilaDelEscritorio f) =>
        otro.poner(r, f.entidad, f.datos, origen: f.origen, revision: f.revision),
  );
  return otro;
}
