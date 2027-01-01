import 'dart:math' as math;

import 'package:drift/drift.dart';

import '../database/app_database.dart';
import 'agenda.dart';
import 'base.dart';
import 'bolsillos.dart';
import 'dinero.dart';
import 'error.dart';
import 'fechas.dart';
import 'perfil.dart';
import 'tasas.dart';

enum Luz {
  verde,
  amarillo,
  rojo,

  /// El precio está en otra moneda y no hay tasa: no se puede comparar.
  sinTasa,
}

class DeseoConLuz {
  const DeseoConLuz(this.fila, this.precioBase, {this.luz = Luz.rojo, this.meses});

  final Deseo fila;

  /// El precio en la moneda principal, que es con lo que se compara.
  final int? precioBase;
  final Luz luz;

  /// Meses de ahorro habitual para poder comprarlo si hoy está en rojo.
  final int? meses;
}

/// Con qué se evalúan los deseos.
class ContextoDeseos {
  const ContextoDeseos({
    required this.libre,
    required this.compromisos,
    required this.ahorroMensual,
  });

  /// Disponible hoy, ya descontado el colchón.
  final int libre;

  /// Lo que vence antes del próximo pago.
  final int compromisos;
  final int ahorroMensual;
}

/// Evalúa los deseos por prioridad, gastando el disponible: necesidades antes que gustos.
List<DeseoConLuz> semaforo(List<DeseoConLuz> deseos, ContextoDeseos c) {
  int orden(DeseoConLuz a, DeseoConLuz b) {
    int bit(bool x) => x ? 1 : 0;
    for (final int x in <int>[
      bit(a.fila.boughtAt != null) - bit(b.fila.boughtAt != null),
      bit(a.fila.needLevel != 'need') - bit(b.fila.needLevel != 'need'),
      a.fila.priority - b.fila.priority,
      (a.precioBase ?? montoMaximo * 10).compareTo(b.precioBase ?? montoMaximo * 10),
    ]) {
      if (x != 0) return x;
    }
    return a.fila.id - b.fila.id;
  }

  int libre = c.libre - c.compromisos;
  return <DeseoConLuz>[
    for (final DeseoConLuz d in deseos.toList()..sort(orden))
      () {
        final int? precio = d.precioBase;
        if (d.fila.boughtAt != null) return d;
        if (precio == null) return DeseoConLuz(d.fila, null, luz: Luz.sinTasa);
        final int margen = libre - precio;
        if (margen < 0) {
          final int falta = precio - math.max(0, libre);
          return DeseoConLuz(
            d.fila,
            precio,
            meses: c.ahorroMensual > 0 ? (falta + c.ahorroMensual - 1) ~/ c.ahorroMensual : null,
          );
        }
        final Luz luz = margen >= libre ~/ 4 ? Luz.verde : Luz.amarillo;
        libre = margen;
        return DeseoConLuz(d.fila, precio, luz: luz);
      }(),
  ];
}

extension Deseos on AppDatabase {
  Future<ContextoDeseos> contextoDeseos() async {
    final UserProfile p = await exigirPerfil();
    final DateTime h = hoy();
    final QueryRow flujo = (await una(
      '''SELECT coalesce(sum(CASE kind WHEN 'income' THEN amount_minor END), 0) AS entra,
                coalesce(sum(CASE kind WHEN 'expense' THEN amount_minor END), 0) AS sale
         FROM transactions WHERE occurred_on >= ? AND currency = ?''',
      <Object?>[clave(masDias(h, -90)), p.baseCurrency],
    ))!;
    final int entra = flujo.read<int>('entra'), sale = flujo.read<int>('sale');
    final List<DateTime> pagos = <DateTime>[
      for (final int d in diasDePago(p)) proximoDiaDelMes(h, d),
    ]..sort();
    final int dias = diasEntre(h, pagos.isEmpty ? masDias(h, 30) : pagos.first);
    // Solo lo que va a salir: un cobro del Cuaderno o un CDT que vence es dinero que entra, y
    // el fin de una prueba gratis es el mismo cobro que ya trae su suscripción.
    final Cambio cambio = Cambio(await tasas());
    int compromisos = 0;
    for (final Vencimiento v in await proximosVencimientos(h, dias)) {
      if (v.tipo != TipoVencimiento.suscripcion && v.tipo != TipoVencimiento.cuotaDeuda) continue;
      compromisos +=
          cambio.convertir(v.monto ?? 0, v.moneda ?? p.baseCurrency, p.baseCurrency) ?? 0;
    }
    // El colchón vive en los bolsillos de emergencia; si no alcanza, se reserva del libre.
    final int colchon = sale ~/ 3 * p.emergencyMonthsGoal;
    final int reserva = math.max(0, colchon - await enBolsillos('emergency'));
    return ContextoDeseos(
      libre: await porAsignar() + await enBolsillos('spending') - reserva,
      compromisos: compromisos,
      ahorroMensual: (entra - sale) ~/ 3,
    );
  }

  Future<List<DeseoConLuz>> deseos() async {
    final String base = await moneda();
    final Cambio cambio = Cambio(await tasas());
    return semaforo(<DeseoConLuz>[
      for (final QueryRow r in await consulta('SELECT * FROM wishes WHERE discarded_at IS NULL'))
        () {
          final Deseo d = wishes.map(r.data);
          return DeseoConLuz(d, cambio.convertir(d.priceMinor, d.currency, base));
        }(),
    ], await contextoDeseos());
  }

  Future<int> guardarDeseo({
    required String titulo,
    required int precio,
    required String moneda,
    required int prioridad,
    required String nivel,
    int? bolsillo,
    String? paraCuando,
    int? id,
  }) {
    exigirNombre(Value<String>(titulo), 80);
    exigirMonto(precio);
    exigir(
      monedaValida(moneda) &&
          prioridad >= 1 &&
          prioridad <= 3 &&
          (nivel == 'need' || nivel == 'want') &&
          (paraCuando == null || deClave(paraCuando) != null),
    );
    return guardar(
      wishes,
      WishesCompanion(
        title: Value(titulo.trim()),
        priceMinor: Value(precio),
        currency: Value(moneda),
        priority: Value(prioridad),
        needLevel: Value(nivel),
        pocketId: Value(bolsillo),
        wantedBy: Value(paraCuando),
      ),
      id,
    );
  }

  /// Marca un deseo como comprado o descartado; con ninguno de los dos, lo reabre.
  Future<void> cerrarDeseo(int id, {bool comprado = false, bool descartado = false}) {
    final String h = textoHora(ahora());
    return escribir(
      () => editar(
        wishes,
        WishesCompanion(
          boughtAt: Value(comprado ? h : null),
          discardedAt: Value(descartado ? h : null),
        ),
        id,
      ),
    );
  }

  Future<void> borrarDeseo(int id) => borrarDe(wishes, id);
}
