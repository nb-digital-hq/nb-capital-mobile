import 'package:drift/drift.dart';

import '../database/app_database.dart';
import 'base.dart';
import 'error.dart';
import 'partida_futuro.dart';

/// El río del dinero: lo que entra y cómo se reparte, mes a mes durante un año. Las mismas
/// reglas de `rio.rs` en el escritorio.

/// La rama de las cuotas y abonos de deudas, que no son una categoría de gasto.
const String ramaDeudas = 'deudas';
const int _lugares = 12;

/// Una fuente que entra o una rama por la que sale.
class Corriente {
  const Corriente(this.clave, this.nombre, this.icono, this.monto);

  /// `deudas` o el número de la categoría; `0` es «sin categoría».
  final String clave;

  /// Vacío en `deudas` y en `0`: su nombre lo pone la pantalla.
  final String nombre;
  final String icono;
  final int monto;
}

class MesDeRio {
  const MesDeRio(this.mes, this.entradas, this.ramas);

  /// `AAAA-MM`.
  final String mes;
  final List<Corriente> entradas;
  final List<Corriente> ramas;

  int get entra => entradas.fold(0, (int s, Corriente c) => s + c.monto);
  int get sale => ramas.fold(0, (int s, Corriente c) => s + c.monto);
}

class Rio {
  const Rio({
    required this.moneda,
    required this.meses,
    required this.anos,
    required this.monedasSinTasa,
  });

  final String moneda;

  /// Solo los meses con movimientos, en orden.
  final List<MesDeRio> meses;

  /// Los años que tienen algo, del más nuevo al más viejo.
  final List<int> anos;
  final List<String> monedasSinTasa;
}

typedef LugarDeRama = ({String nombre, int veces, int monto});

List<Corriente> ordenarCorrientes(Iterable<Corriente> c) =>
    c.where((Corriente x) => x.monto > 0).toList()..sort(
      (Corriente a, Corriente b) =>
          a.monto != b.monto ? b.monto.compareTo(a.monto) : a.clave.compareTo(b.clave),
    );

/// Junta las corrientes de varios meses en una sola lista.
List<Corriente> juntarCorrientes(Iterable<Corriente> todas) {
  final Map<String, Corriente> v = <String, Corriente>{};
  for (final Corriente c in todas) {
    v[c.clave] = Corriente(c.clave, c.nombre, c.icono, (v[c.clave]?.monto ?? 0) + c.monto);
  }
  return ordenarCorrientes(v.values);
}

extension Rios on AppDatabase {
  Future<Rio> rio(int ano) async {
    final ABase c = await ABase.de(this);
    final Map<String, ({List<Corriente> entradas, List<Corriente> ramas})> meses =
        <String, ({List<Corriente> entradas, List<Corriente> ramas})>{};
    final String a = ano.toString().padLeft(4, '0');
    for (final QueryRow r in await consulta(
      '''SELECT substr(t.occurred_on, 1, 7) AS mes, t.kind, t.currency,
            coalesce(t.category_id, 0) AS categoria, coalesce(c.name, '') AS nombre,
            coalesce(c.icon, 'otros') AS icono,
            t.id IN (SELECT transaction_id FROM debt_payments WHERE transaction_id IS NOT NULL)
                AS de_deuda, sum(t.amount_minor) AS suma
         FROM transactions t LEFT JOIN categories c ON c.id = t.category_id
         WHERE t.pending = 0 AND t.kind IN ('income', 'expense')
           AND t.occurred_on BETWEEN ? AND ?
         GROUP BY 1, 2, 3, 4, 7 ORDER BY 1''',
      <Object?>['$a-01-01', '$a-12-31'],
    )) {
      final ({List<Corriente> entradas, List<Corriente> ramas}) mes = meses.putIfAbsent(
        r.read<String>('mes'),
        () => (entradas: <Corriente>[], ramas: <Corriente>[]),
      );
      final int monto = c(r.read<int>('suma'), r.read<String>('currency'));
      final bool entra = r.read<String>('kind') == 'income';
      final Corriente x = !entra && r.read<bool>('de_deuda')
          ? Corriente(ramaDeudas, '', 'deuda', monto)
          : Corriente(
              '${r.read<int>('categoria')}',
              r.read<String>('nombre'),
              r.read<String>('icono'),
              monto,
            );
      (entra ? mes.entradas : mes.ramas).add(x);
    }
    return Rio(
      moneda: c.base,
      meses: <MesDeRio>[
        for (final MapEntry<String, ({List<Corriente> entradas, List<Corriente> ramas})> m
            in meses.entries)
          MesDeRio(m.key, juntarCorrientes(m.value.entradas), juntarCorrientes(m.value.ramas)),
      ],
      anos: <int>[
        for (final QueryRow r in await consulta(
          '''SELECT DISTINCT CAST(substr(occurred_on, 1, 4) AS INTEGER) AS ano FROM transactions
             WHERE pending = 0 AND kind IN ('income', 'expense') ORDER BY 1 DESC LIMIT 60''',
        ))
          r.read<int>('ano'),
      ],
      monedasSinTasa: c.sinTasa,
    );
  }

  /// En qué se fue una rama entre dos fechas: los lugares, o lo escrito si no hay lugar.
  Future<List<LugarDeRama>> lugaresDeRama(String rama, String desde, String hasta) async {
    final bool deDeudas = rama == ramaDeudas;
    final int? categoria = deDeudas ? 0 : int.tryParse(rama);
    exigir(categoria != null);
    final ABase c = await ABase.de(this);
    final Map<String, LugarDeRama> v = <String, LugarDeRama>{};
    for (final QueryRow r in await consulta(
      '''SELECT coalesce(nullif(trim(merchant), ''), trim(description)) AS nombre, currency,
            count(*) AS veces, sum(amount_minor) AS suma
         FROM transactions
         WHERE pending = 0 AND kind IN ('income', 'expense') AND occurred_on BETWEEN ?1 AND ?2
           AND CASE WHEN ?3 THEN kind = 'expense' ELSE coalesce(category_id, 0) = ?4 END
           AND (kind = 'income' OR ?3 = (id IN (SELECT transaction_id FROM debt_payments
                                                WHERE transaction_id IS NOT NULL)))
         GROUP BY 1 COLLATE NOCASE, 2''',
      <Object?>[desde, hasta, deDeudas, categoria],
    )) {
      final String nombre = r.read<String>('nombre');
      final LugarDeRama? antes = v[nombre.toLowerCase()];
      v[nombre.toLowerCase()] = (
        nombre: antes?.nombre ?? nombre,
        veces: (antes?.veces ?? 0) + r.read<int>('veces'),
        monto: (antes?.monto ?? 0) + c(r.read<int>('suma'), r.read<String>('currency')),
      );
    }
    final List<LugarDeRama> orden = v.values.toList()
      ..sort(
        (LugarDeRama a, LugarDeRama b) =>
            a.monto != b.monto ? b.monto.compareTo(a.monto) : a.nombre.compareTo(b.nombre),
      );
    return orden.take(_lugares).toList();
  }
}
