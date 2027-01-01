import 'dart:io' show Platform;

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nb_capital/app.dart';
import 'package:nb_capital/app/router/app_router.dart';
import 'package:nb_capital/core/clock/clock.dart';
import 'package:nb_capital/core/database/app_database.dart';
import 'package:nb_capital/core/dominio/cuaderno.dart';
import 'package:nb_capital/core/dominio/cuentas.dart';
import 'package:nb_capital/core/dominio/fechas.dart';
import 'package:nb_capital/core/dominio/movimientos.dart';
import 'package:nb_capital/core/dominio/perfil.dart';
import 'package:nb_capital/core/l10n/idioma.dart';
import 'package:nb_capital/features/profile_goals/application/demo_seeder.dart';
import 'package:nb_capital/shared/theme/theme_controller.dart';
import 'package:sqlite3/sqlite3.dart';

/// Arnés de la app completa (enrutador, tema y base sembrada) para las pruebas de interfaz.
/// Fija, para que las pruebas digan siempre lo mismo. Las fotos pueden pedir otra con `NB_FECHA`.
final DateTime harnessNow =
    DateTime.tryParse(Platform.environment['NB_FECHA'] ?? '') ?? DateTime(2026, 10, 26, 13, 30);

/// Todas las pantallas a las que se puede llegar.
const List<String> rutasDeLaApp = <String>[
  '/hoy',
  '/movimientos',
  '/cuaderno',
  '/mas',
  '/nuevo',
  '/mas/cuentas',
  '/mas/cuentas?vista=tarjetas',
  '/mas/cuentas?vista=cdts',
  '/mas/bolsillos',
  '/mas/metas',
  '/mas/deudas',
  '/mas/inversiones',
  '/mas/grupos',
  '/mas/suscripciones',
  '/mas/laboratorio',
  '/mas/ano',
  '/mas/futuro',
  '/mas/futuro?vista=cerca',
  '/mas/rio',
  '/mas/cierre',
  '/mas/mostrador',
  '/mas/mostrador?vista=articulos',
  '/mas/mostrador?vista=ventas',
  '/mas/mostrador?vista=caja',
  '/importar',
  '/factura',
  '/perfil',
  '/ajustes',
  '/ajustes/temas',
  '/ajustes/icono',
  '/ajustes/hub',
  '/ajustes/acerca',
  '/privacidad',
];

enum SeedProfile {
  /// Recién terminada la bienvenida: dos cuentas en cero y nada más.
  fresh,

  /// Seis meses de uso normal.
  typical,

  /// Cifras enormes y textos larguísimos.
  extreme,
}

final Map<String, Database> _sembradas = <String, Database>{};

/// Una base ya sembrada. La siembra pasa por todas las reglas de la app y tarda; se hace una
/// vez por archivo de pruebas y las demás parten de una copia.
Future<AppDatabase> baseSembrada(SeedProfile seed, String themeKey, {String idioma = 'es'}) async {
  fijarHora(harnessNow);
  final String cual = '${seed.name}-$idioma';
  Database? modelo = _sembradas[cual];
  if (modelo == null) {
    modelo = sqlite3.openInMemory();
    final AppDatabase db = AppDatabase(
      NativeDatabase.opened(modelo, closeUnderlyingOnClose: false),
    );
    await _sembrar(db, seed, idioma);
    await db.close();
    // Solo cuando la siembra terminó: a medias, las demás pruebas pasarían sin sus datos.
    _sembradas[cual] = modelo;
  }
  final Database copia = sqlite3.openInMemory();
  await modelo.backup(copia, nPage: -1).drain<void>();
  final AppDatabase db = AppDatabase(NativeDatabase.opened(copia));
  await db.elegirTema(themeKey);
  return db;
}

Future<void> _sembrar(AppDatabase db, SeedProfile seed, String idioma) async {
  if (seed == SeedProfile.fresh) {
    await db.completarBienvenida(
      nombre: 'Ana',
      moneda: 'COP',
      pais: 'CO',
      dias: const <int>[30],
      idioma: idioma,
      cuentas: <AccountsCompanion>[
        for (final (String n, String k) in const <(String, String)>[
          ('Banco', 'bank'),
          ('Efectivo', 'cash'),
        ])
          AccountsCompanion(
            name: Value(n),
            kind: Value(k),
            currency: const Value('COP'),
            openingBalanceMinor: const Value(0),
          ),
      ],
    );
  } else {
    await sembrarDemo(db, ahora: harnessNow, idioma: idioma);
  }
  if (seed != SeedProfile.extreme) return;
  await db.cambiarPerfil(nombre: 'María de los Ángeles Fernández-Villavicencio');
  const String largo = 'Cuenta de ahorros programados para la educación de los hijos';
  final int cuenta = await db.guardarCuenta(
    const AccountsCompanion(
      name: Value(largo),
      kind: Value('savings'),
      institution: Value('Cooperativa Financiera de Trabajadores del Suroccidente'),
      currency: Value('COP'),
      openingBalanceMinor: Value(98765432109800),
    ),
  );
  for (int i = 0; i < 120; i++) {
    await db.guardarMovimiento(
      TransactionsCompanion(
        accountId: Value(cuenta),
        kind: Value(i.isEven ? 'expense' : 'income'),
        amountMinor: Value(1234567890100 + i * 100),
        occurredOn: Value(clave(masDias(harnessNow, -(i ~/ 4)))),
        description: const Value(
          'Compra de materiales de construcción para la remodelación completa de la cocina',
        ),
        merchant: const Value('Distribuidora Internacional de Materiales y Acabados del Norte'),
      ),
    );
  }
  final int cliente = await db.guardarCliente(
    'Asociación de Comerciantes Independientes del Mercado',
  );
  await db.crearAcuerdo(
    cliente: cliente,
    tipo: 'loan',
    descripcion: 'Préstamo para renovar todos los puestos del mercado antes de diciembre',
    total: 98765432109800,
    moneda: 'COP',
    interesBp: 1250,
    cuotas: 48,
    cadaDias: 30,
    inicio: '2026-01-15',
  );
}

/// Monta la app completa en [route] y deja que carguen los datos.
Future<ProviderContainer> pumpHarness(
  WidgetTester tester, {
  required AppDatabase db,
  required String themeKey,
  required String route,
  Size size = const Size(393, 873),
  double textScale = 1,
  String? idioma,
}) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(Clock.fixed(harnessNow)),
        if (idioma != null) localeActivoProvider.overrideWithValue(Locale(idioma)),
      ],
      child: const NbCapitalApp(),
    ),
  );
  await tester.pump(const Duration(milliseconds: 500));
  final ProviderContainer container = ProviderScope.containerOf(
    tester.element(find.byType(NbCapitalApp)),
  );
  await tester.runAsync(
    () => container.read(themeControllerProvider.notifier).selectTheme(themeKey),
  );
  container.read(appRouterProvider).go(route);
  await settleHarness(tester);
  return container;
}

/// Bombea fotogramas dejando correr el bucle real (consultas de Drift).
Future<void> settleHarness(WidgetTester tester, {int rounds = 6}) async {
  for (int i = 0; i < rounds; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
    await tester.pump(const Duration(milliseconds: 250));
  }
}

Future<void> unmountHarness(WidgetTester tester, AppDatabase db) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 1));
  await tester.runAsync(db.close);
}

AppDatabase harnessDatabase() => AppDatabase(NativeDatabase.memory());
