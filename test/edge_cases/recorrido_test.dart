import 'package:flutter_test/flutter_test.dart';
import 'package:nb_capital/app/widgets/bottom_nav.dart';
import 'package:nb_capital/core/database/app_database.dart';

import '../support/app_harness.dart';
import '../support/layout_probe.dart';

/// Cada pantalla se abre con datos de verdad, sin errores ni desbordes.
void main() {
  for (final String ruta in <String>['/onboarding', ...rutasDeLaApp]) {
    testWidgets('abre $ruta', (WidgetTester tester) async {
      const String tema = 'capital_boveda_esmeralda';
      final AppDatabase db = ruta == '/onboarding'
          ? harnessDatabase()
          : (await tester.runAsync(() => baseSembrada(SeedProfile.typical, tema)))!;
      await pumpHarness(tester, db: db, themeKey: tema, route: ruta);
      final String desbordes = describeOverflows(tester);
      expect(tester.takeException(), isNull, reason: '$ruta\n$desbordes');
      // La barra deja sitio al contenido.
      if (find.byType(BottomNav).evaluate().isNotEmpty) {
        expect(tester.getSize(find.byType(BottomNav)).height, lessThan(90));
      }
      expect(find.text('No se pudieron leer tus datos.'), findsNothing);
      await unmountHarness(tester, db);
    });
  }
}
