import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nb_capital/core/database/app_database.dart';
import 'package:nb_capital/core/dominio/perfil.dart';
import 'package:nb_capital/features/profile_goals/presentation/onboarding_screen.dart';

import '../support/app_harness.dart';

void main() {
  testWidgets('sin perfil se abre la bienvenida, con sus tres caminos', (
    WidgetTester tester,
  ) async {
    final AppDatabase db = harnessDatabase();
    await pumpHarness(tester, db: db, themeKey: 'capital_boveda_esmeralda', route: '/hoy');
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text('Bienvenido a NB Capital'), findsOneWidget);
    expect(find.text('Empezar'), findsOneWidget);
    expect(find.text('Traer mis datos del PC'), findsOneWidget);
    expect(find.text('Restaurar una copia'), findsOneWidget);
    await unmountHarness(tester, db);
  });

  testWidgets('completar los tres pasos guarda el perfil y las cuentas, y abre Hoy', (
    WidgetTester tester,
  ) async {
    final AppDatabase db = harnessDatabase();
    await pumpHarness(tester, db: db, themeKey: 'capital_boveda_esmeralda', route: '/hoy');
    Future<void> tocar(String texto) async {
      await tester.ensureVisible(find.text(texto).last);
      await tester.tap(find.text(texto).last);
      await settleHarness(tester);
    }

    await tocar('Empezar');
    // Sin nombre no se avanza.
    await tocar('Siguiente');
    expect(find.text('Sobre ti'), findsOneWidget);
    await tester.enterText(find.byType(EditableText).first, 'Nate');
    await tester.pump();
    await tocar('Siguiente');
    expect(find.text('Cuándo te pagan'), findsOneWidget);
    await tocar('Siguiente');
    expect(find.text('Tus cuentas'), findsOneWidget);
    await tocar('Empezar a usar NB Capital');
    await settleHarness(tester, rounds: 12);

    expect(find.byType(OnboardingScreen), findsNothing);
    final UserProfile p = (await tester.runAsync(() async => (await db.perfil())!))!;
    expect(p.name, 'Nate');
    final List<Cuenta> cuentas = (await tester.runAsync(() => db.select(db.accounts).get()))!;
    expect(cuentas.map((Cuenta c) => c.kind), <String>['bank', 'cash']);
    expect(cuentas.every((Cuenta c) => c.currency == p.baseCurrency), isTrue);
    await unmountHarness(tester, db);
  });
}
