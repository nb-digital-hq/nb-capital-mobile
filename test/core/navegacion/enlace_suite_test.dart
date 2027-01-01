import 'package:flutter_test/flutter_test.dart';
import 'package:nb_capital/core/navegacion/enlace_suite.dart';

void main() {
  String? ruta(String enlace) => rutaDesdeEnlaceSuite(Uri.parse(enlace));

  group('enlaces nb-capital:// de la suite', () {
    test('las rutas de NB Spotlight del escritorio abren su pantalla del teléfono', () {
      expect(ruta('nb-capital://movimientos?id=12'), '/movimientos');
      expect(ruta('nb-capital://cuaderno'), '/cuaderno');
      expect(ruta('nb-capital://metas/4'), '/mas/metas');
      expect(ruta('nb-capital://wrapped'), '/mas/ano');
      expect(ruta('nb-capital://nuevo'), '/nuevo');
      expect(ruta('nb-capital:/deudas'), '/mas/deudas');
    });

    test('una sección desconocida abre Hoy y nunca una ruta arbitraria', () {
      expect(ruta('nb-capital://'), '/hoy');
      expect(ruta('nb-capital://onboarding'), '/hoy');
      expect(ruta('nb-capital://ajustes/../privacidad'), '/ajustes');
    });

    test('otros esquemas no son enlaces de la suite', () {
      expect(ruta('/cuentas'), isNull);
      expect(ruta('https://nbdigitallabs.lat/hoy'), isNull);
      expect(ruta('nb-books://libro/1'), isNull);
    });
  });
}
