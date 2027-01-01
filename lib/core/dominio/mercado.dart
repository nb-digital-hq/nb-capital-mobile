import 'package:drift/drift.dart';

import '../database/app_database.dart';
import 'base.dart';
import 'dinero.dart';
import 'error.dart';
import 'fechas.dart';

const List<String> unidadesDeProducto = <String>['g', 'ml', 'unit'];

double porUnidad(Precio p) => p.priceMinor / p.quantity;

class ProductoConPrecios {
  ProductoConPrecios(this.fila, this.historial);

  final Producto fila;

  /// Del más reciente al más antiguo.
  final List<Precio> historial;

  /// Solo se comparan precios de la misma moneda, la del más reciente.
  late final List<Precio> _comparables = historial
      .where((Precio p) => p.currency == historial.first.currency)
      .toList();

  /// El último precio de cada tienda, de la más barata a la más cara.
  late final List<Precio> porTienda = () {
    final Map<String, Precio> v = <String, Precio>{};
    for (final Precio p in _comparables) {
      v.putIfAbsent(p.store.toLowerCase(), () => p);
    }
    return v.values.toList()..sort((Precio a, Precio b) => porUnidad(a).compareTo(porUnidad(b)));
  }();

  Precio? get mejor => porTienda.firstOrNull;

  /// Cuánto cambió el precio por unidad entre la primera y la última vez, en puntos básicos.
  int? get variacionBp {
    if (_comparables.length < 2) return null;
    final double antes = porUnidad(_comparables.last), ahora = porUnidad(_comparables.first);
    return antes <= 0 ? null : ((ahora - antes) / antes * 10000).round();
  }
}

extension Mercado on AppDatabase {
  Future<List<ProductoConPrecios>> productos({String texto = ''}) async {
    final Map<int, List<Precio>> historial = <int, List<Precio>>{};
    for (final QueryRow r in await consulta(
      'SELECT * FROM price_observations ORDER BY observed_on DESC, id DESC',
    )) {
      final Precio p = await priceObservations.mapFromRow(r);
      (historial[p.productId] ??= <Precio>[]).add(p);
    }
    return <ProductoConPrecios>[
      for (final QueryRow r in await consulta(
        '''SELECT * FROM products WHERE name LIKE ?1 OR coalesce(brand, '') LIKE ?1
           ORDER BY name COLLATE NOCASE, id LIMIT 300''',
        <Object?>['%${texto.trim().replaceAll(RegExp('[%_]'), '')}%'],
      ))
        () {
          final Producto p = products.map(r.data);
          return ProductoConPrecios(p, historial[p.id] ?? const <Precio>[]);
        }(),
    ];
  }

  /// Anota un precio. Sin [producto], busca uno igual o lo crea.
  Future<int> registrarPrecio({
    int? producto,
    String nombre = '',
    String? marca,
    String unidad = 'g',
    String? codigo,
    required String tienda,
    required int precio,
    required String moneda,
    required double cantidad,
    required String fecha,
  }) {
    exigirNombre(Value<String>(tienda), 60);
    exigirMonto(precio);
    exigir(monedaValida(moneda) && cantidad.isFinite && cantidad > 0 && deClave(fecha) != null);
    if (producto == null) {
      exigirNombre(Value<String>(nombre), 80);
      exigir(unidadesDeProducto.contains(unidad));
    }
    return escribir(() async {
      final int id =
          producto ??
          (await una(
            '''SELECT id FROM products WHERE lower(name) = lower(?1)
                 AND coalesce(lower(brand), '') = coalesce(lower(?2), '') AND unit = ?3''',
            <Object?>[nombre.trim(), limpio(marca), unidad],
          ))?.read<int>('id') ??
          await into(products).insert(
            ProductsCompanion.insert(
              name: nombre.trim(),
              brand: Value(limpio(marca)),
              unit: unidad,
              barcode: Value(limpio(codigo)),
            ),
          );
      await into(priceObservations).insert(
        PriceObservationsCompanion.insert(
          productId: id,
          store: tienda.trim(),
          priceMinor: precio,
          currency: moneda,
          quantity: cantidad,
          observedOn: fecha,
        ),
      );
      return id;
    });
  }

  Future<void> borrarPrecio(int id) => borrarDe(priceObservations, id);
  Future<void> borrarProducto(int id) => borrarDe(products, id);
}
