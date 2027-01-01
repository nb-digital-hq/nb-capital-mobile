import 'package:drift/native.dart';
import 'package:nb_capital/features/profile_goals/application/demo_seeder.dart';

import '../dominio/base_de_prueba.dart';

/// Lo que se lee en la demostración, tabla por tabla.
const Map<String, String> _textos = <String, String>{
  'accounts': 'name',
  'pockets': 'name',
  'goals': 'title',
  'transactions': 'description',
};

void main() {
  test('la demostración cuenta lo mismo en los tres idiomas y no mezcla el español', () async {
    final Map<String, Map<String, List<String>>> leido = <String, Map<String, List<String>>>{};
    for (final String idioma in <String>['es', 'en', 'pt']) {
      final AppDatabase db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await sembrarDemo(db, ahora: DateTime(2026, 10, 26, 13, 30), idioma: idioma);
      leido[idioma] = <String, List<String>>{
        for (final MapEntry<String, String> e in _textos.entries)
          e.key: <String>[
            for (final QueryRow r
                in await db.customSelect('SELECT ${e.value} AS x FROM ${e.key} ORDER BY id').get())
              r.data['x'] as String? ?? '',
          ],
      };
    }
    for (final String tabla in _textos.keys) {
      final List<String> es = leido['es']![tabla]!;
      expect(es, isNotEmpty, reason: tabla);
      expect(leido['en']![tabla], hasLength(es.length), reason: tabla);
      expect(leido['pt']![tabla], hasLength(es.length), reason: tabla);
      final Iterable<String> sinTraducir = leido['en']![tabla]!.where(
        (String t) => RegExp('[áéíóúñ]').hasMatch(t),
      );
      expect(sinTraducir, isEmpty, reason: tabla);
    }
  });
}
