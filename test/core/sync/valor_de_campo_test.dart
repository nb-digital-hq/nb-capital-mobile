import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:nb_capital/core/sync/campos_sincronizacion.dart';

void main() {
  setUpAll(() async {
    for (final String idioma in <String>['es', 'en', 'pt']) {
      await initializeDateFormatting(idioma);
    }
  });

  test('la revisión de cambios no enseña códigos ni fechas crudas', () {
    for (final String idioma in <String>['es', 'en', 'pt']) {
      expect(valorDeCampo('kind', 'expense', idioma), isNot('expense'), reason: idioma);
      expect(valorDeCampo('need_level', 'want', idioma), isNot('want'), reason: idioma);
      expect(valorDeCampo('cycle', 'monthly', idioma), isNot('monthly'), reason: idioma);
      final String dia = valorDeCampo('occurred_on', '2026-01-08', idioma);
      expect(dia, isNot('2026-01-08'), reason: idioma);
      expect(dia, contains('2026'), reason: idioma);
    }
  });

  test('el dinero, las tasas y las cantidades se leen como cifras de verdad', () {
    expect(valorDeCampo('amount_minor', 1250050, 'es'), contains('12.500,5'));
    expect(valorDeCampo('quantity_e8', 150000000, 'es'), '1,5');
    // Ni un teléfono ni los últimos dígitos de una tarjeta son una cantidad.
    expect(valorDeCampo('phone', '3015550202', 'es'), '3015550202');
    expect(valorDeCampo('last_four', '9034', 'en'), '9034');
  });

  test('la hora es la de quien lo anotó, no la universal', () {
    expect(valorDeCampo('closed_at', '2026-10-26T13:30:00.000 -05:00', 'es'), contains('13:30'));
  });
}
