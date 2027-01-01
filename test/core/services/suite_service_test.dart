import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nb_capital/core/database/app_database.dart';
import 'package:nb_capital/core/dominio/perfil.dart';
import 'package:nb_capital/core/services/suite_service.dart';

import '../../support/app_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late Directory dir;
  DateTime ahora = DateTime.utc(2026, 12, 22, 10);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    dir = Directory.systemTemp.createTempSync('suite_');
  });
  tearDown(() async {
    await db.close();
    dir.deleteSync(recursive: true);
  });

  SuiteService servicio() => SuiteService(db, documentos: () async => dir, reloj: () => ahora);

  test('el nombre de la copia sigue el patrón que espera NB Hub Mobile', () {
    final String n = SuiteService.nombre(DateTime.utc(2026, 1, 2, 3, 4, 5));
    expect(n, 'nb.capital-20260102T030405Z.nbexport');
    expect(SuiteService.patronCopia.hasMatch(n), isTrue);
  });

  test('una copia al día como mucho y se conservan cinco', () async {
    final SuiteService s = servicio();
    expect(await s.copiaSiToca(), isTrue);
    expect(await s.copiaSiToca(), isFalse);
    for (int i = 1; i <= 6; i++) {
      ahora = ahora.add(const Duration(days: 1));
      expect(await s.copiaSiToca(), isTrue);
    }
    final List<String> copias = await s.existentes();
    expect(copias, hasLength(SuiteService.conservar));
    expect(copias.last, SuiteService.nombre(ahora));
    expect(File('${dir.path}/copias/${copias.last}').lengthSync(), greaterThan(0));
  });

  test('sin montos, lo compartido no lleva ninguna cifra de dinero', () async {
    db = await baseSembrada(SeedProfile.typical, 'capital_boveda_esmeralda');
    final Map<String, Object?> con = await servicio().datos(montos: true);
    final Map<String, Object?> sin = await servicio().datos(montos: false);
    expect(con['saldoTotal'], isA<double>());
    expect(con['agenda']! as List<Object?>, isNotEmpty);
    expect(con['montosOcultos'], isFalse);
    expect(sin['montosOcultos'], isTrue);
    expect(sin.containsKey('saldoTotal'), isFalse);
    expect(sin['cuentas'].toString(), isNot(contains('saldo')));
    for (final Object? e in sin['agenda']! as List<Object?>) {
      expect((e! as Map<String, Object?>)['descripcion'], isEmpty);
    }
    // Del mes solo viaja la proporción.
    expect((sin['presupuestoMes']! as Map<String, Object?>)['limite'], 100);
  });

  test('no se comparte nada hasta que la persona lo elige, y el modo discreto manda', () async {
    db = await baseSembrada(SeedProfile.fresh, 'capital_boveda_esmeralda');
    final SuiteService s = servicio();
    expect(await s.eleccion(), (publicar: false, montos: true));
    await db.cambiarPerfil(avisosDiscretos: true);
    await s.elegir(publicar: true, montos: true);
    expect(await s.eleccion(), (publicar: true, montos: false));
  });
}
