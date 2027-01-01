import 'dart:io';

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

  test('todo lo que se sincroniza tiene un nombre que se entiende', () {
    final String esquema = File('lib/core/sync/esquema_compartido.dart').readAsStringSync();
    Set<String> de(String clave) => <String>{
      for (final RegExpMatch m in RegExp('"$clave": "(\\w+)"').allMatches(esquema)) m.group(1)!,
    };
    final String otro = rotuloDeCampo('no_existe', 'es');
    expect(de('entidad').length, greaterThan(30));
    for (final String e in de('entidad')) {
      expect(rotuloDeEntidad(e, 'es'), isNot(otro), reason: e);
    }
    for (final String c in de('nombre').where((String c) => !esCampoTecnico(c))) {
      expect(rotuloDeCampo(c, 'es'), isNot(otro), reason: c);
    }
  });

  test('las experiencias se leen con palabras: decisiones, ventas, meses y fotos', () {
    expect(valorDeCampo('kind', 'purchase', 'es'), isNot('purchase'));
    expect(valorDeCampo('template', 'car', 'en'), isNot('car'));
    expect(valorDeCampo('method', 'credit', 'es'), 'Fiado');
    expect(valorDeCampo('starts_on', '2027-04', 'es'), contains('2027'));
    expect(valorDeCampo('starts_on', '2027-04', 'es'), contains('abril'));
    expect(valorDeCampo('steps', 'summary,next', 'es'), isNot(contains('summary')));
    expect(valorDeCampo('photo', 'data:image/png;base64,AAAA', 'es'), 'Sí');
    expect(valorDeCampo('sold_at', '2026-10-26T13:30:00.000 -05:00', 'es'), contains('13:30'));
    expect(valorDeCampo('enabled', 1, 'es'), 'Sí');
  });
}
