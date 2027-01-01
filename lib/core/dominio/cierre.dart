import 'package:drift/drift.dart';

import '../database/app_database.dart';
import 'base.dart';
import 'bolsillos.dart';
import 'error.dart';
import 'fechas.dart';
import 'futuro.dart';
import 'partida_futuro.dart';

/// El cierre del mes: lo que quedó suelto, junto y con su arreglo al lado. Las mismas
/// reglas de `cierre.rs` en el escritorio. No califica ni lleva rachas.

/// Los pasos, en orden. El nombre se guarda: no se cambia una vez publicado.
const List<String> pasosDelCierre = <String>[
  'summary',
  'categories',
  'duplicates',
  'subscriptions',
  'pockets',
  'next',
];
const int _mesesAtras = 6;

/// Movimientos sin categoría del mismo lugar, para resolverlos de una vez.
class SinCategoria {
  SinCategoria({
    required this.movimientos,
    required this.nombre,
    required this.tipo,
    required this.monto,
    required this.moneda,
    required this.fecha,
    this.sugerida,
  });

  final List<int> movimientos;
  final String nombre;

  /// `income` o `expense`.
  final String tipo;
  final int monto;
  final String moneda;
  final String fecha;

  /// La que más se ha usado antes con ese mismo lugar.
  final int? sugerida;
}

/// Cómo se recuerda que dos cargos iguales están bien. Sale de lo que son, no de sus números
/// de fila: así vale en los dos equipos.
String huellaDeRepetido(String primera, String segunda, int monto, String moneda, String nombre) =>
    'dup:$primera:$segunda:$monto:$moneda:${nombre.trim().toLowerCase()}';

/// Dos cargos iguales del mismo lugar en pocos días.
class Repetido {
  const Repetido({
    required this.primero,
    required this.segundo,
    required this.nombre,
    required this.monto,
    required this.moneda,
    required this.fechaPrimero,
    required this.fechaSegundo,
  });

  final int primero;
  final int segundo;
  final String nombre;
  final int monto;
  final String moneda;
  final String fechaPrimero;
  final String fechaSegundo;

  String get huella => huellaDeRepetido(fechaPrimero, fechaSegundo, monto, moneda, nombre);
}

/// Una suscripción que este mes cobró algo distinto de lo que hay anotado.
class SuscripcionDistinta {
  const SuscripcionDistinta({
    required this.id,
    required this.nombre,
    required this.anotado,
    required this.cobrado,
    required this.moneda,
    required this.fecha,
  });

  final int id;
  final String nombre;
  final int anotado;
  final int cobrado;
  final String moneda;
  final String fecha;

  String get huella => 'sub:$fecha:$cobrado:${nombre.trim().toLowerCase()}';
}

typedef BolsilloDelMes = ({int id, String nombre, String icono, int meta, int gastado, int saldo});

class Cierre {
  const Cierre({
    required this.mes,
    required this.moneda,
    required this.meses,
    required this.pasosHechos,
    required this.cerrado,
    required this.ingresos,
    required this.gastos,
    required this.gastosAntes,
    required this.sinCategoria,
    required this.repetidos,
    required this.suscripciones,
    required this.bolsillos,
    required this.porAsignar,
    required this.ingresoNormal,
    required this.loQueViene,
    required this.monedasSinTasa,
  });

  /// `AAAA-MM`.
  final String mes;
  final String moneda;

  /// Los meses que se pueden cerrar, del más nuevo al más viejo.
  final List<String> meses;
  final Set<String> pasosHechos;
  final bool cerrado;
  final int ingresos;
  final int gastos;

  /// Los del mes anterior; `null` si no hubo movimientos.
  final int? gastosAntes;
  final List<SinCategoria> sinCategoria;
  final List<Repetido> repetidos;
  final List<SuscripcionDistinta> suscripciones;
  final List<BolsilloDelMes> bolsillos;
  final int porAsignar;
  final int ingresoNormal;

  /// Lo que ya tiene fecha en el mes siguiente.
  final List<EventoDia> loQueViene;
  final List<String> monedasSinTasa;
}

extension Cierres on AppDatabase {
  Future<Set<String>> avisosRevisados() async => <String>{
    for (final QueryRow r in await consulta('SELECT fingerprint FROM finding_reviews'))
      r.read<String>('fingerprint'),
  };

  Future<({int entra, int sale})?> _totales(String mes, ABase c) async {
    ({int entra, int sale})? total;
    for (final QueryRow r in await consulta(
      '''SELECT currency, coalesce(sum(CASE kind WHEN 'income' THEN amount_minor END), 0) AS entra,
            coalesce(sum(CASE kind WHEN 'expense' THEN amount_minor END), 0) AS sale
         FROM transactions
         WHERE pending = 0 AND kind IN ('income', 'expense') AND substr(occurred_on, 1, 7) = ?
         GROUP BY currency''',
      <Object?>[mes],
    )) {
      final String m = r.read<String>('currency');
      total = (
        entra: (total?.entra ?? 0) + c(r.read<int>('entra'), m),
        sale: (total?.sale ?? 0) + c(r.read<int>('sale'), m),
      );
    }
    return total;
  }

  Future<List<SinCategoria>> _sinCategoria(String mes) async {
    final Map<Object, List<QueryRow>> grupos = <Object, List<QueryRow>>{};
    for (final QueryRow r in await consulta(
      '''SELECT id, coalesce(nullif(trim(merchant), ''), trim(description)) AS nombre, kind,
            amount_minor, currency, occurred_on
         FROM transactions
         WHERE category_id IS NULL AND kind IN ('income', 'expense')
           AND substr(occurred_on, 1, 7) = ?
         ORDER BY occurred_on DESC, id DESC''',
      <Object?>[mes],
    )) {
      final String nombre = r.read<String>('nombre').toLowerCase();
      // Sin nombre no se sabe si son lo mismo: cada uno por su lado.
      final Object clave = nombre.isEmpty
          ? r.read<int>('id')
          : (nombre, r.read<String>('kind'), r.read<String>('currency'));
      (grupos[clave] ??= <QueryRow>[]).add(r);
    }
    return <SinCategoria>[
      for (final List<QueryRow> g in grupos.values)
        SinCategoria(
          movimientos: <int>[for (final QueryRow r in g) r.read<int>('id')],
          nombre: g.first.read<String>('nombre'),
          tipo: g.first.read<String>('kind'),
          monto: g.fold(0, (int s, QueryRow r) => s + r.read<int>('amount_minor')),
          moneda: g.first.read<String>('currency'),
          fecha: g.first.read<String>('occurred_on'),
          sugerida: await _categoriaDeAntes(
            g.first.read<String>('nombre'),
            g.first.read<String>('kind'),
          ),
        ),
    ];
  }

  Future<int?> _categoriaDeAntes(String nombre, String tipo) async => nombre.isEmpty
      ? null
      : (await una(
          '''SELECT t.category_id AS c FROM transactions t JOIN categories c ON c.id = t.category_id
             WHERE t.kind = ?2 AND c.archived = 0
               AND lower(coalesce(nullif(trim(t.merchant), ''), trim(t.description))) = lower(?1)
             GROUP BY t.category_id ORDER BY count(*) DESC, max(t.occurred_on) DESC LIMIT 1''',
          <Object?>[nombre, tipo],
        ))?.read<int>('c');

  Future<List<Repetido>> _repetidos(String mes, Set<String> vistos) async {
    final List<Repetido> v = <Repetido>[];
    for (final QueryRow r in await consulta(
      '''SELECT a.id AS primero, b.id AS segundo, coalesce(b.merchant, b.description) AS nombre,
            b.amount_minor AS monto, b.currency AS moneda, a.occurred_on AS uno, b.occurred_on AS dos
         FROM transactions a JOIN transactions b
           ON b.id > a.id AND b.account_id = a.account_id AND b.amount_minor = a.amount_minor
          AND b.kind = 'expense' AND a.kind = 'expense'
          AND lower(coalesce(b.merchant, b.description)) = lower(coalesce(a.merchant, a.description))
          AND abs(julianday(b.occurred_on) - julianday(a.occurred_on)) <= 3
         WHERE substr(b.occurred_on, 1, 7) = ? ORDER BY b.occurred_on, a.id, b.id LIMIT 100''',
      <Object?>[mes],
    )) {
      final Repetido x = Repetido(
        primero: r.read<int>('primero'),
        segundo: r.read<int>('segundo'),
        nombre: r.read<String>('nombre'),
        monto: r.read<int>('monto'),
        moneda: r.read<String>('moneda'),
        fechaPrimero: r.read<String>('uno'),
        fechaSegundo: r.read<String>('dos'),
      );
      // De tres iguales salen tres parejas: basta con enseñar cada cargo una vez.
      if (!vistos.contains(x.huella) && !v.any((Repetido o) => o.segundo == x.segundo)) v.add(x);
    }
    return v;
  }

  Future<List<SuscripcionDistinta>> _distintas(String mes, Set<String> vistos) async =>
      <SuscripcionDistinta>[
        for (final QueryRow r in await consulta(
          '''SELECT s.id, s.name AS nombre, s.amount_minor AS anotado, t.amount_minor AS cobrado,
                s.currency AS moneda, max(t.occurred_on) AS fecha
             FROM subscriptions s JOIN transactions t
               ON lower(trim(coalesce(t.merchant, t.description))) = lower(trim(s.name))
              AND t.currency = s.currency AND t.kind = 'expense'
             WHERE s.cancelled_on IS NULL AND substr(t.occurred_on, 1, 7) = ?
             GROUP BY s.id HAVING abs(t.amount_minor - s.amount_minor) * 100 > s.amount_minor
             ORDER BY s.name COLLATE NOCASE LIMIT 50''',
          <Object?>[mes],
        ))
          SuscripcionDistinta(
            id: r.read<int>('id'),
            nombre: r.read<String>('nombre'),
            anotado: r.read<int>('anotado'),
            cobrado: r.read<int>('cobrado'),
            moneda: r.read<String>('moneda'),
            fecha: r.read<String>('fecha'),
          ),
      ].where((SuscripcionDistinta s) => !vistos.contains(s.huella)).toList();

  Future<({Set<String> pasos, bool cerrado})> _guardado(String mes) async {
    final QueryRow? r = await una(
      'SELECT steps, closed_at IS NOT NULL AS cerrado FROM month_closes WHERE month = ?',
      <Object?>[mes],
    );
    return (
      pasos: <String>{...?r?.read<String>('steps').split(',').where(pasosDelCierre.contains)},
      cerrado: r?.read<bool>('cerrado') ?? false,
    );
  }

  /// Todo lo de un mes. Sin [mes], el que toca: el último que terminó, o el actual si ese ya
  /// está cerrado o no tiene nada.
  Future<Cierre> cierre([String? mes]) async {
    exigir(mes == null || mesValido(mes));
    final PartidaFuturo partida = await partidaDelFuturo();
    final Set<String> conAlgo = <String>{
      for (final QueryRow r in await consulta(
        '''SELECT DISTINCT substr(occurred_on, 1, 7) AS mes FROM transactions
           WHERE kind IN ('income', 'expense')''',
      ))
        r.read<String>('mes'),
    };
    final String actual = partida.hoy.substring(0, 7);
    final String anterior = sumarMeses(actual, -1);
    final String cual =
        mes ??
        (conAlgo.contains(anterior) && !(await _guardado(anterior)).cerrado ? anterior : actual);
    final ({Set<String> pasos, bool cerrado}) hecho = await _guardado(cual);
    final ABase c = await ABase.de(this);
    final ({int entra, int sale})? total = await _totales(cual, c);
    final ({int entra, int sale})? antes = await _totales(sumarMeses(cual, -1), c);
    final Set<String> vistos = await avisosRevisados();
    final String siguiente = sumarMeses(cual, 1);
    return Cierre(
      mes: cual,
      moneda: partida.moneda,
      meses: <String>[
        for (int n = 0; n <= _mesesAtras; n++)
          if (n == 0 || conAlgo.contains(sumarMeses(actual, -n))) sumarMeses(actual, -n),
      ],
      pasosHechos: hecho.pasos,
      cerrado: hecho.cerrado,
      ingresos: total?.entra ?? 0,
      gastos: total?.sale ?? 0,
      gastosAntes: antes?.sale,
      sinCategoria: await _sinCategoria(cual),
      repetidos: await _repetidos(cual, vistos),
      suscripciones: await _distintas(cual, vistos),
      bolsillos: <BolsilloDelMes>[
        for (final QueryRow r in await consulta(
          '''SELECT p.id, p.name, p.icon, p.monthly_target_minor AS meta, p.balance_minor AS saldo,
                coalesce((SELECT -sum(m.amount_minor) FROM pocket_movements m
                          WHERE m.pocket_id = p.id AND m.reason = 'spend'
                            AND substr(m.occurred_on, 1, 7) = ?), 0) AS gastado
             FROM pockets p WHERE p.archived = 0 ORDER BY p.sort_order, p.id''',
          <Object?>[cual],
        ))
          (
            id: r.read<int>('id'),
            nombre: r.read<String>('name'),
            icono: r.read<String>('icon'),
            meta: r.read<int>('meta'),
            gastado: r.read<int>('gastado'),
            saldo: r.read<int>('saldo'),
          ),
      ],
      porAsignar: await porAsignar(),
      ingresoNormal: partida.supuestos.ingreso ?? partida.ingreso,
      loQueViene: partida.eventos.where((EventoDia e) => e.fecha.startsWith(siguiente)).toList(),
      monedasSinTasa: c.sinTasa,
    );
  }

  /// Marca un paso como visto, o lo vuelve a dejar pendiente.
  Future<void> marcarPasoDelCierre(String mes, String paso, bool hecho) {
    exigir(mesValido(mes) && pasosDelCierre.contains(paso));
    return escribir(() async {
      final Set<String> ya = (await _guardado(mes)).pasos;
      if (ya.contains(paso) == hecho) return;
      // Siempre en el mismo orden: dos equipos que hicieron lo mismo guardan lo mismo.
      final String pasos = pasosDelCierre
          .where((String p) => p == paso ? hecho : ya.contains(p))
          .join(',');
      await cambiar(
        '''INSERT INTO month_closes (month, steps) VALUES (?, ?)
           ON CONFLICT (month) DO UPDATE SET steps = excluded.steps''',
        <Object?>[mes, pasos],
      );
    });
  }

  /// Da el mes por cerrado, o lo vuelve a abrir.
  Future<void> cerrarMes(String mes, bool cerrado) {
    exigir(mesValido(mes));
    return escribir(
      () => cambiar(
        '''INSERT INTO month_closes (month, closed_at) VALUES (?, ?)
           ON CONFLICT (month) DO UPDATE SET closed_at = excluded.closed_at''',
        <Object?>[mes, if (cerrado) textoHora(ahora()) else null],
      ),
    );
  }

  /// Recuerda que un aviso está bien, para no volver a enseñarlo.
  Future<void> marcarRevisado(String huella) {
    exigir((huella.startsWith('dup:') || huella.startsWith('sub:')) && huella.runes.length <= 400);
    return escribir(
      () => cambiar(
        '''INSERT INTO finding_reviews (fingerprint, reviewed_on) VALUES (?, ?)
           ON CONFLICT (fingerprint) DO NOTHING''',
        <Object?>[huella, clave(hoy())],
      ),
    );
  }
}
