import 'dart:convert';
import 'dart:io';

import 'package:intl/date_symbol_data_local.dart';
import 'package:nb_capital/core/dominio/mostrador.dart';
import 'package:nb_capital/core/l10n/l10n.dart';
import 'package:nb_capital/features/mostrador/recibo_venta.dart';

import '../dominio/base_de_prueba.dart';

void main() {
  final TestWidgetsFlutterBinding prueba = TestWidgetsFlutterBinding.ensureInitialized();

  // Un punto en WebP: el formato en que muchas páginas guardan un logo.
  const String webp = 'UklGRhoAAABXRUJQVlA4TA0AAAAvAAAAEAcQERGIiP4HAA==';

  Venta venta() => const Venta(
    id: 1,
    cuando: '2026-10-26T13:30:00.000 -05:00',
    moneda: 'COP',
    total: 4200000,
    descuento: 200000,
    metodo: 'credit',
    cliente: 'Marta Ríos',
    nota: null,
    anulada: false,
    lineas: <LineaDeVenta>[
      (articulo: 1, nombre: 'Brownie', cantidad: 4, precio: 650000),
      (articulo: 2, nombre: 'Torta de zanahoria', cantidad: 1, precio: 1800000),
    ],
  );

  for (final String idioma in <String>['es', 'en', 'pt']) {
    testWidgets('el recibo de una venta dice todo lo que importa ($idioma)', (_) async {
      await prueba.runAsync(() async {
        await initializeDateFormatting(idioma);
        final String logo = Platform.environment['NB_LOGO'] ?? webp;
        final TextosDeRecibo r = TextosDeRecibo(
          venta(),
          Negocio(
            nombre: 'Dulce Nube',
            contacto: '300 555 0147',
            logo: 'data:image/webp;base64,$logo',
          ),
          experienciasDe(idioma).mostrador,
          idioma,
        );
        for (final String dato in <String>['Dulce Nube', '300 555 0147', 'Marta Ríos', '42.000']) {
          expect(r.texto, contains(dato));
        }
        expect(r.texto, contains('13:30'), reason: 'la hora de quien vendió');
        expect(r.texto, contains(experienciasDe(idioma).mostrador.reciboPie));
        final List<int> pdf = await reciboDeVentaEnPdf(r);
        expect(latin1.decode(pdf), contains('/Subtype/Image'), reason: 'el logo va dentro');
        final String? salida = Platform.environment['NB_RECIBO'];
        if (salida != null) File('$salida/$idioma.pdf').writeAsBytesSync(pdf);
      });
    });
  }
}
