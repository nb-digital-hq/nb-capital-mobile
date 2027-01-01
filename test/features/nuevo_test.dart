import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nb_capital/core/database/app_database.dart';
import 'package:nb_capital/features/bolsillos/bolsillos_screen.dart';
import 'package:nb_capital/features/movimientos/nuevo_screen.dart';

import '../support/app_harness.dart';

void main() {
  const String tema = 'capital_boveda_esmeralda';

  Future<int> cuantos(WidgetTester tester, AppDatabase db) async => (await tester.runAsync(
    () async => (await db.customSelect('SELECT COUNT(*) AS n FROM transactions').getSingle())
        .read<int>('n'),
  ))!;

  Future<void> anotar(WidgetTester tester) async {
    await tester.tap(find.text('5'));
    await tester.tap(find.text('000'));
    await tester.pump();
    await tester.tap(find.text('Guardar'));
    await settleHarness(tester);
  }

  testWidgets('llegando por enlace guarda, vuelve a Hoy y «Deshacer» lo quita', (
    WidgetTester tester,
  ) async {
    final AppDatabase db = (await tester.runAsync(() => baseSembrada(SeedProfile.typical, tema)))!;
    await pumpHarness(tester, db: db, themeKey: tema, route: '/nuevo');
    final int antes = await cuantos(tester, db);

    await anotar(tester);
    expect(find.byType(NuevoScreen), findsNothing);
    expect(await cuantos(tester, db), antes + 1);

    // Al abrir otro, el aviso del anterior se retira y no tapa «Guardar».
    unawaited(GoRouter.of(tester.element(find.byType(Scaffold).first)).push('/nuevo'));
    await settleHarness(tester);
    expect(find.byType(SnackBar), findsNothing);
    await anotar(tester);
    expect(await cuantos(tester, db), antes + 2);

    await tester.tap(find.text('Deshacer'));
    await settleHarness(tester);
    expect(await cuantos(tester, db), antes + 1);

    await unmountHarness(tester, db);
  });

  testWidgets('un enlace cierra la hoja abierta antes de cambiar de pantalla', (
    WidgetTester tester,
  ) async {
    final AppDatabase db = (await tester.runAsync(() => baseSembrada(SeedProfile.typical, tema)))!;
    await pumpHarness(tester, db: db, themeKey: tema, route: '/mas/metas');
    await tester.tap(find.text('Viaje a la playa').first);
    await settleHarness(tester);
    expect(find.byType(BottomSheet), findsOneWidget);

    GoRouter.of(tester.element(find.byType(Scaffold).first)).go('nb-capital://bolsillos');
    await settleHarness(tester);
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.byType(BolsillosScreen), findsOneWidget);

    await unmountHarness(tester, db);
  });
}
