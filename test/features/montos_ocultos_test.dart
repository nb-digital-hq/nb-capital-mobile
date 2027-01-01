import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nb_capital/core/database/app_database.dart';
import 'package:nb_capital/core/dominio/dinero.dart';
import 'package:nb_capital/core/privacidad.dart';

import '../support/app_harness.dart';

/// Con el ojo cerrado no queda una cifra a la vista en ninguna pantalla.
void main() {
  // El catálogo enseña sus precios a quien compra, y al anotar se ve lo que se escribe.
  const Set<String> conPrecios = <String>{
    '/nuevo',
    '/mas/mostrador',
    '/mas/mostrador?vista=articulos',
  };
  final RegExp cifra = RegExp(r'[$€]\s?-?\d|\d{1,3}(?:\.\d{3}){1,}');
  tearDown(() => montosOcultos = false);

  for (final String ruta in rutasDeLaApp.where((String r) => !conPrecios.contains(r))) {
    testWidgets('sin cifras en $ruta', (WidgetTester tester) async {
      final AppDatabase db = (await tester.runAsync(
        () => baseSembrada(SeedProfile.typical, 'capital_boveda_esmeralda'),
      ))!;
      final ProviderContainer app = await pumpHarness(
        tester,
        size: const Size(420, 5200),
        db: db,
        themeKey: 'capital_boveda_esmeralda',
        route: ruta,
        textScale: 1,
      );
      await tester.runAsync(() => app.read(montosOcultosProvider.notifier).alternar());
      await settleHarness(tester);
      final List<String> vistas = <String>[
        for (final RichText t in tester.widgetList<RichText>(find.byType(RichText)))
          if (cifra.hasMatch(t.text.toPlainText())) t.text.toPlainText(),
        for (final Semantics s in tester.widgetList<Semantics>(find.byType(Semantics)))
          if (cifra.hasMatch('${s.properties.label} ${s.properties.value}'))
            '${s.properties.label} ${s.properties.value}',
      ];
      expect(vistas, isEmpty);
      await unmountHarness(tester, db);
    });
  }
}
