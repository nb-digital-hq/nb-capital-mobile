import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nb_capital/shared/capital/graficos.dart';

void main() {
  testWidgets('la barra partida ocupa todo su alto y reparte su ancho', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const Center(
        child: SizedBox(
          width: 203,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: BarraPartida(parte: 0.75, a: Colors.green, b: Colors.red),
          ),
        ),
      ),
    );
    final List<Size> partes = tester
        .widgetList<DecoratedBox>(find.byType(DecoratedBox))
        .indexed
        .map(((int, DecoratedBox) x) => tester.getSize(find.byType(DecoratedBox).at(x.$1)))
        .toList();
    expect(partes, const <Size>[Size(150, 8), Size(50, 8)]);
  });
}
