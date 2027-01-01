import 'dart:math' as math;

import 'package:drift/drift.dart';

import '../database/app_database.dart';
import 'base.dart';
import 'dinero.dart';
import 'error.dart';
import 'fechas.dart';
import 'tasas.dart';

const List<String> tiposDeInversion = <String>['stock', 'etf', 'crypto', 'fund', 'other'];

/// Lo que se tiene de una inversión. Montos en centésimas; cantidades y precios en `*_e8`.
class Posicion {
  const Posicion({
    required this.cantidad,
    required this.costo,
    required this.realizada,
    required this.dividendos,
    required this.comisiones,
  });

  final int cantidad;
  final int costo;
  final int realizada;
  final int dividendos;
  final int comisiones;

  /// Costo promedio por unidad, en e8: centésimas × 10^14 / unidades.
  int get costoPromedio => cantidad <= 0
      ? 0
      : redondear(BigInt.from(costo) * BigInt.from(100000000000000), BigInt.from(cantidad));
}

/// Costo promedio ponderado: la venta saca del costo la parte proporcional, sin pasar por un
/// promedio redondeado, así que vender todo lo deja en cero exacto.
Posicion posicion(Iterable<OperacionInversion> operaciones) {
  int cantidad = 0, costo = 0, realizada = 0, dividendos = 0, comisiones = 0;
  for (final OperacionInversion o in operaciones) {
    comisiones += o.feeMinor;
    switch (o.side) {
      case 'buy':
        costo += productoE8AMinor(o.quantityE8, o.priceE8) + o.feeMinor;
        cantidad += o.quantityE8;
      case 'sell':
        final int q = math.min(o.quantityE8, cantidad);
        final int sale = q == cantidad
            ? costo
            : redondear(BigInt.from(costo) * BigInt.from(q), BigInt.from(cantidad));
        realizada += productoE8AMinor(q, o.priceE8) - sale - o.feeMinor;
        costo -= sale;
        cantidad -= q;
      case 'dividend':
        dividendos += e8AMinor(o.priceE8);
      default:
        realizada -= e8AMinor(o.priceE8);
    }
  }
  return Posicion(
    cantidad: cantidad,
    costo: costo,
    realizada: realizada,
    dividendos: dividendos,
    comisiones: comisiones,
  );
}

class InversionConPosicion {
  const InversionConPosicion(this.fila, this.posicion, this.operaciones, {this.pesoBp = 0});

  final Inversion fila;
  final Posicion posicion;
  final List<OperacionInversion> operaciones;

  /// Peso en el portafolio, en puntos básicos.
  final int pesoBp;

  int? get valorActual =>
      fila.lastPriceE8 == null ? null : productoE8AMinor(posicion.cantidad, fila.lastPriceE8!);
  int? get noRealizada => valorActual == null ? null : valorActual! - posicion.costo;

  /// Con lo que cuenta: el valor de mercado y, si no hay precio, lo que costó.
  int get valor => valorActual ?? posicion.costo;
}

extension Inversiones on AppDatabase {
  Future<List<InversionConPosicion>> inversiones() async {
    final Map<int, List<OperacionInversion>> ops = <int, List<OperacionInversion>>{};
    for (final QueryRow r in await consulta(
      'SELECT * FROM investment_trades ORDER BY occurred_on, id',
    )) {
      final OperacionInversion o = await investmentTrades.mapFromRow(r);
      (ops[o.investmentId] ??= <OperacionInversion>[]).add(o);
    }
    final List<InversionConPosicion> v = <InversionConPosicion>[
      for (final QueryRow r in await consulta(
        'SELECT * FROM investments WHERE archived = 0 ORDER BY kind, symbol, id',
      ))
        () {
          final Inversion i = investments.map(r.data);
          final List<OperacionInversion> suyas = ops[i.id] ?? const <OperacionInversion>[];
          return InversionConPosicion(i, posicion(suyas), suyas);
        }(),
    ];
    // Si a alguna moneda le falta tasa, sumarlas sería inventar un cambio: entonces el peso
    // se calcula dentro de cada moneda, que sigue siendo cierto.
    final String base = await moneda();
    final Cambio cambio = Cambio(await tasas());
    final List<int?> enBase = <int?>[
      for (final InversionConPosicion i in v) cambio.convertir(i.valor, i.fila.currency, base),
    ];
    final bool juntas = !enBase.contains(null);
    final Map<String, int> totales = <String, int>{};
    for (int k = 0; k < v.length; k++) {
      final String grupo = juntas ? base : v[k].fila.currency;
      totales[grupo] = (totales[grupo] ?? 0) + (juntas ? enBase[k]! : v[k].valor);
    }
    return <InversionConPosicion>[
      for (int k = 0; k < v.length; k++)
        () {
          final int total = totales[juntas ? base : v[k].fila.currency]!;
          final int valor = juntas ? enBase[k]! : v[k].valor;
          return InversionConPosicion(
            v[k].fila,
            v[k].posicion,
            v[k].operaciones,
            pesoBp: total <= 0
                ? 0
                : redondear(
                    BigInt.from(valor) * BigInt.from(10000),
                    BigInt.from(total),
                  ).clamp(0, 10000),
          );
        }(),
    ];
  }

  Future<int> guardarInversion({
    required String simbolo,
    required String nombre,
    required String tipo,
    required String moneda,
    required bool enLinea,
    int? id,
  }) {
    exigirNombre(Value<String>(nombre), 80);
    exigir(
      RegExp(r'^[A-Za-z0-9._-]{1,20}$').hasMatch(simbolo) &&
          tiposDeInversion.contains(tipo) &&
          monedaValida(moneda),
    );
    return guardar(
      investments,
      InvestmentsCompanion(
        symbol: Value(simbolo.toUpperCase()),
        name: Value(nombre.trim()),
        kind: Value(tipo),
        currency: Value(moneda),
        quoteOnline: Value(enLinea),
      ),
      id,
    );
  }

  Future<void> borrarInversion(int id) => borrarDe(investments, id);

  /// [lado] es `buy`, `sell`, `dividend` o `fee`; en los dos últimos [precio] es el monto.
  Future<int> operarInversion({
    required int inversion,
    required String lado,
    required String cantidad,
    required String precio,
    required int comision,
    required String fecha,
    String? nota,
  }) {
    final int? q = aE8(cantidad), p = aE8(precio);
    exigir(
      q != null &&
          p != null &&
          const <String>{'buy', 'sell', 'dividend', 'fee'}.contains(lado) &&
          comision >= 0 &&
          comision <= montoMaximo * 10 &&
          (lado != 'buy' && lado != 'sell' || q > 0) &&
          deClave(fecha) != null,
    );
    return guardar(
      investmentTrades,
      InvestmentTradesCompanion.insert(
        investmentId: inversion,
        side: lado,
        quantityE8: Value(q!),
        priceE8: Value(p!),
        feeMinor: Value(comision),
        occurredOn: fecha,
        note: Value(limpio(nota)),
      ),
      null,
    );
  }

  Future<void> borrarOperacion(int id) => borrarDe(investmentTrades, id);

  Future<void> fijarPrecio(int id, int precioE8) {
    exigir(precioE8 >= 0);
    return escribir(
      () => editar(
        investments,
        InvestmentsCompanion(lastPriceE8: Value(precioE8), lastPriceAt: Value(textoHora(ahora()))),
        id,
      ),
    );
  }
}
