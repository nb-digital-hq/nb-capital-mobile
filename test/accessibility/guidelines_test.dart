import 'package:flutter_test/flutter_test.dart';
import 'package:nb_capital/core/database/app_database.dart';

import '../support/app_harness.dart';

void main() {
  for (final String ruta in rutasDeLaApp) {
    testWidgets('$ruta cumple las pautas de accesibilidad de Android', (WidgetTester tester) async {
      const String tema = 'capital_boveda_esmeralda';
      final SemanticsHandle semantics = tester.ensureSemantics();
      final AppDatabase db = (await tester.runAsync(
        () => baseSembrada(SeedProfile.typical, tema),
      ))!;
      await pumpHarness(tester, db: db, themeKey: tema, route: ruta);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      semantics.dispose();
      await unmountHarness(tester, db);
    });
  }
}
