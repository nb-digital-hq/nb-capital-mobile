import 'package:drift/drift.dart' show QueryRow;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nb_capital/core/database/app_database.dart';

import '../support/app_harness.dart';

/// Las experiencias, usadas como las usaría una persona: tocando lo que se ve.
void main() {
  Future<AppDatabase> abrir(
    WidgetTester tester,
    String ruta, {
    String tema = 'capital_boveda_esmeralda',
  }) async {
    final AppDatabase db = (await tester.runAsync(() => baseSembrada(SeedProfile.typical, tema)))!;
    await pumpHarness(
      tester,
      size: const Size(420, 1600),
      db: db,
      themeKey: tema,
      route: ruta,
      textScale: 1,
    );
    return db;
  }

  Future<void> tocar(WidgetTester tester, Finder que) async {
    await tester.ensureVisible(que.last);
    await settleHarness(tester, rounds: 2);
    await tester.tap(que.last);
    await settleHarness(tester);
  }

  Future<int> cuenta(WidgetTester tester, AppDatabase db, String tabla) async =>
      (await tester.runAsync(() async {
        final QueryRow r = await db.customSelect('SELECT COUNT(*) AS n FROM $tabla').getSingle();
        return r.read<int>('n');
      }))!;

  testWidgets('cerrar el mes lo dice, y no salta al siguiente', (WidgetTester tester) async {
    final AppDatabase db = await abrir(tester, '/mas/cierre');
    for (int i = 0; i < 5; i++) {
      await tocar(tester, find.text('Siguiente'));
    }
    await tocar(tester, find.text('Cerrar el mes'));
    expect(find.text('Septiembre de 2026, cerrado'), findsOneWidget);
    expect(await cuenta(tester, db, 'month_closes'), 1);

    await tocar(tester, find.text('Volver a abrirlo'));
    expect(find.text('Septiembre de 2026, cerrado'), findsNothing);
    expect(find.textContaining('Septiembre de 2026'), findsOneWidget);
    await unmountHarness(tester, db);
  });

  // Con el tema de papel no hay animaciones, que es donde antes fallaba.
  for (final String tema in <String>['capital_boveda_esmeralda', 'personal_eink_alto_claro']) {
    testWidgets('vender en efectivo ($tema)', (WidgetTester tester) async {
      final AppDatabase db = await abrir(tester, '/mas/mostrador', tema: tema);
      final int ventas = await cuenta(tester, db, 'shop_sales');
      final int movimientos = await cuenta(tester, db, 'transactions');
      await tocar(tester, find.text('Brownie'));
      await tocar(tester, find.text('Café'));
      await tocar(tester, find.textContaining('Cobrar'));
      await tocar(tester, find.text('Efectivo'));
      await tocar(tester, find.widgetWithText(FilledButton, 'Cobrar \$\u00a010.500'));
      expect(find.text('Vendido'), findsOneWidget);
      expect(await cuenta(tester, db, 'shop_sales'), ventas + 1);
      expect(await cuenta(tester, db, 'transactions'), movimientos + 1);
      await unmountHarness(tester, db);
    });
  }

  testWidgets('el río recorre solo los meses con movimientos y vuelve al año', (
    WidgetTester tester,
  ) async {
    final AppDatabase db = await abrir(tester, '/mas/rio');
    expect(find.text('Ene'), findsNothing);
    await tester.tap(find.text('Ver el año mes a mes'));
    for (int i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 1700));
      expect(find.textContaining('Ese mes no entró ni salió nada'), findsNothing);
      if (find.text('Ver el año mes a mes').evaluate().isNotEmpty) break;
    }
    await settleHarness(tester, rounds: 3);
    expect(find.text('Ver el año mes a mes'), findsOneWidget);
    expect(find.textContaining('En 2026 entraron'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await unmountHarness(tester, db);
  });

  testWidgets('fiar lo deja en El Cuaderno y no como ingreso', (WidgetTester tester) async {
    final AppDatabase db = await abrir(tester, '/mas/mostrador');
    final int acuerdos = await cuenta(tester, db, 'notebook_deals');
    final int movimientos = await cuenta(tester, db, 'transactions');
    await tocar(tester, find.text('Brownie'));
    await tocar(tester, find.textContaining('Cobrar'));
    await tocar(tester, find.text('Fiado'));
    await tester.enterText(find.widgetWithText(TextField, 'Nombre'), 'Vecina');
    await settleHarness(tester);
    await tocar(tester, find.textContaining('Fiar'));
    expect(find.text('Anotado en El Cuaderno'), findsOneWidget);
    expect(await cuenta(tester, db, 'notebook_deals'), acuerdos + 1);
    expect(await cuenta(tester, db, 'transactions'), movimientos);
    await unmountHarness(tester, db);
  });

  testWidgets('desde el + se llega a vender en un toque', (WidgetTester tester) async {
    final AppDatabase db = await abrir(tester, '/nuevo');
    await tocar(tester, find.byTooltip('Vender'));
    expect(find.text('Dulce Nube'), findsOneWidget);
    expect(find.text('Brownie'), findsOneWidget);
    await unmountHarness(tester, db);
  });
}
