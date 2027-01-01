import 'package:drift/drift.dart';

import '../database/app_database.dart';
import 'base.dart';
import 'dinero.dart';
import 'error.dart';
import 'fechas.dart';

const List<String> tiposDeActivo = <String>['property', 'vehicle', 'equipment', 'other'];
const List<String> tiposDeRegistro = <String>[
  'income',
  'maintenance',
  'tax',
  'insurance',
  'fee',
  'other',
];

class ActivoConRenta {
  const ActivoConRenta(this.fila, this.registros, {required this.ingresos, required this.egresos});

  final Activo fila;
  final List<RegistroActivo> registros;

  /// De los últimos doce meses.
  final int ingresos;
  final int egresos;

  /// Rentabilidad neta anual sobre el valor, en puntos básicos.
  int? get rentabilidadBp =>
      fila.valueMinor > 0 ? (ingresos - egresos) * 10000 ~/ fila.valueMinor : null;
}

extension Activos on AppDatabase {
  Future<List<ActivoConRenta>> activos() async {
    final String desde = clave(masDias(hoy(), -365));
    final Map<int, List<RegistroActivo>> registros = <int, List<RegistroActivo>>{};
    for (final QueryRow r in await consulta(
      'SELECT * FROM asset_entries ORDER BY occurred_on DESC, id DESC',
    )) {
      final RegistroActivo x = await assetEntries.mapFromRow(r);
      (registros[x.assetId] ??= <RegistroActivo>[]).add(x);
    }
    int suma(int id, bool ingresos) => (registros[id] ?? const <RegistroActivo>[])
        .where(
          (RegistroActivo r) =>
              (r.kind == 'income') == ingresos && r.occurredOn.compareTo(desde) >= 0,
        )
        .fold(0, (int s, RegistroActivo r) => s + r.amountMinor);
    return <ActivoConRenta>[
      for (final QueryRow r in await consulta(
        'SELECT * FROM assets WHERE archived = 0 ORDER BY value_minor DESC, id',
      ))
        () {
          final Activo a = assets.map(r.data);
          return ActivoConRenta(
            a,
            registros[a.id] ?? const <RegistroActivo>[],
            ingresos: suma(a.id, true),
            egresos: suma(a.id, false),
          );
        }(),
    ];
  }

  Future<int> guardarActivo({
    required String nombre,
    required String tipo,
    required int valor,
    required String moneda,
    required bool enArriendo,
    String? adquirido,
    String? notas,
    int? id,
  }) {
    exigirNombre(Value<String>(nombre), 80);
    exigirMonto(valor, cero: true);
    exigir(
      tiposDeActivo.contains(tipo) &&
          monedaValida(moneda) &&
          (adquirido == null || deClave(adquirido) != null),
    );
    return guardar(
      assets,
      AssetsCompanion(
        name: Value(nombre.trim()),
        kind: Value(tipo),
        valueMinor: Value(valor),
        currency: Value(moneda),
        acquiredOn: Value(adquirido),
        notes: Value(limpio(notas)),
        rented: Value(enArriendo),
      ),
      id,
    );
  }

  Future<void> borrarActivo(int id) => borrarDe(assets, id);

  Future<int> registrarEnActivo(int activo, String tipo, int monto, String fecha, {String? nota}) {
    exigirMonto(monto);
    exigir(tiposDeRegistro.contains(tipo) && deClave(fecha) != null);
    return guardar(
      assetEntries,
      AssetEntriesCompanion.insert(
        assetId: activo,
        kind: tipo,
        amountMinor: monto,
        occurredOn: fecha,
        note: Value(limpio(nota)),
      ),
      null,
    );
  }

  Future<void> borrarRegistroActivo(int id) => borrarDe(assetEntries, id);
}
