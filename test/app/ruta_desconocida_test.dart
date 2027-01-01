import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:nb_capital/app/router/app_router.dart';
import 'package:nb_capital/core/database/app_database.dart';
import 'package:nb_capital/features/hoy/hoy_screen.dart';

import '../support/app_harness.dart';

void main() {
  testWidgets('una ruta que no existe abre Hoy, nunca un error', (WidgetTester tester) async {
    final AppDatabase db = (await tester.runAsync(
      () => baseSembrada(SeedProfile.typical, 'capital_boveda_esmeralda'),
    ))!;
    final app = await pumpHarness(
      tester,
      size: const Size(393, 873),
      db: db,
      themeKey: 'capital_boveda_esmeralda',
      route: '/una-ruta-vieja',
    );
    expect(find.byType(HoyScreen), findsOneWidget);
    expect(app.read(appRouterProvider).state.uri.path, '/hoy');
    await unmountHarness(tester, db);
  });
}
