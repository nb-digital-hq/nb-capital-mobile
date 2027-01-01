import 'dart:math' as math;

import 'package:drift/drift.dart';

import '../database/app_database.dart';
import 'activos.dart';
import 'agenda.dart';
import 'base.dart';
import 'bolsillos.dart';
import 'cierre.dart';
import 'cuaderno.dart';
import 'cuentas.dart';
import 'deudas.dart';
import 'fechas.dart';
import 'inversiones.dart';
import 'perfil.dart';
import 'productos.dart';
import 'suscripciones.dart';
import 'tasas.dart';

class GastoPorCategoria {
  const GastoPorCategoria(this.categoria, this.nombre, this.icono, this.monto);

  final int? categoria;
  final String nombre;
  final String icono;
  final int monto;
}

class Mes {
  const Mes(this.mes, this.ingresos, this.gastos);

  /// `AAAA-MM`.
  final String mes;
  final int ingresos;
  final int gastos;
}

sealed class Hallazgo {
  const Hallazgo();
}

/// Gastos pequeños y frecuentes del mismo comercio que suman mucho al año.
class Fuga extends Hallazgo {
  const Fuga(this.comercio, this.veces, this.anual, this.moneda);

  final String comercio;
  final int veces;
  final int anual;
  final String moneda;
}

/// Dos cargos iguales del mismo comercio en pocos días.
class Duplicado extends Hallazgo {
  const Duplicado(this.movimientos, this.comercio, this.monto, this.moneda, this.fecha);

  final List<int> movimientos;
  final String comercio;
  final int monto;
  final String moneda;
  final String fecha;
}

/// Una categoría cuyo gasto mensual medio subió frente al año anterior.
class Inflacion extends Hallazgo {
  const Inflacion(this.categoria, this.variacionBp);

  final String categoria;
  final int variacionBp;
}

class ResumenPanel {
  const ResumenPanel({
    required this.moneda,
    required this.activos,
    required this.pasivos,
    required this.sinTasa,
    required this.porAsignar,
    required this.mesesDeColchon,
    required this.porCategoria,
    required this.meses,
    required this.vencimientos,
    required this.hallazgos,
    required this.mesActual,
  });

  final String moneda;
  final int activos;
  final int pasivos;

  /// Monedas que no se pudieron sumar por falta de tasa.
  final List<String> sinTasa;
  final int porAsignar;
  final double mesesDeColchon;
  final List<GastoPorCategoria> porCategoria;
  final List<Mes> meses;
  final List<Vencimiento> vencimientos;
  final List<Hallazgo> hallazgos;
  final String mesActual;

  int get patrimonio => activos - pasivos;

  Mes get esteMes =>
      meses.firstWhere((Mes m) => m.mes == mesActual, orElse: () => Mes(mesActual, 0, 0));
}

/// El resumen de un año, disponible siempre y no solo en diciembre.
class TuAno {
  const TuAno({
    required this.ano,
    required this.moneda,
    required this.ingresos,
    required this.gastos,
    required this.movimientos,
    required this.categorias,
    required this.comercios,
    required this.metasLogradas,
    required this.deudasLiquidadas,
    required this.intereses,
    required this.suscripciones,
    this.mesMasCaro,
    this.mesMasAhorrador,
    this.diaFavorito,
  });

  final int ano;
  final String moneda;
  final int ingresos;
  final int gastos;
  final int movimientos;
  final List<GastoPorCategoria> categorias;
  final List<(String, int)> comercios;
  final int metasLogradas;
  final int deudasLiquidadas;
  final int intereses;
  final int suscripciones;
  final String? mesMasCaro;
  final String? mesMasAhorrador;

  /// 0 es domingo.
  final int? diaFavorito;

  int get ahorroBp => ingresos > 0 ? (ingresos - gastos) * 10000 ~/ ingresos : 0;
}

extension Panel on AppDatabase {
  Future<ResumenPanel> panel() async {
    final UserProfile p = await exigirPerfil();
    final String base = p.baseCurrency;
    final DateTime h = hoy();
    final String mes = clave(h).substring(0, 7);
    final Cambio cambio = Cambio(await tasas());
    final Set<String> sinTasa = <String>{};
    int activos = 0, pasivos = 0;
    int enBase(int monto, String moneda) {
      final int? x = cambio.convertir(monto, moneda, base);
      if (x == null) sinTasa.add(moneda);
      return x ?? 0;
    }

    final List<CuentaConSaldo> todas = await cuentas(conArchivadas: true);
    for (final CuentaConSaldo c in todas) {
      if (c.fila.archived || !c.fila.includeInNetWorth) continue;
      final int x = enBase(c.saldo, c.fila.currency);
      x >= 0 ? activos += x : pasivos -= x;
    }
    // Una deuda solo se salta si ya la cuenta el saldo de su tarjeta. Ligada a otra cuenta, la
    // de nómina desde la que se paga, sigue siendo dinero que se debe.
    final Set<int> tarjetas = <int>{
      for (final CuentaConSaldo c in todas)
        if (c.fila.kind == 'credit_card') c.fila.id,
    };
    for (final DeudaConAvance d in await deudas()) {
      if (d.cerrada || tarjetas.contains(d.fila.accountId)) continue;
      pasivos += enBase(d.fila.balanceMinor, d.fila.currency);
    }
    for (final CdtConRendimiento c in await cdts()) {
      if (c.fila.closedAt == null) activos += enBase(c.fila.principalMinor, c.fila.currency);
    }
    for (final ActivoConRenta a in await this.activos()) {
      activos += enBase(a.fila.valueMinor, a.fila.currency);
    }
    for (final InversionConPosicion i in await inversiones()) {
      activos += enBase(i.valor, i.fila.currency);
    }
    for (final AcuerdoConAbonos a in await acuerdos()) {
      if (!a.cerrado) activos += enBase(a.saldo, a.fila.currency);
    }

    final List<Mes> meses = await _porMes(
      base,
      '${clave(DateTime(h.year, h.month - 11)).substring(0, 7)}-01',
      '$mes-31',
    );
    final List<Mes> previos = meses.where((Mes m) => m.mes != mes).toList();
    final List<Mes> tres = previos.sublist(math.max(0, previos.length - 3));
    final int gastoMedio = tres.isEmpty
        ? 0
        : tres.fold(0, (int s, Mes m) => s + m.gastos) ~/ tres.length;
    return ResumenPanel(
      moneda: base,
      activos: activos,
      pasivos: pasivos,
      sinTasa: sinTasa.toList(),
      porAsignar: await porAsignar(),
      mesesDeColchon: gastoMedio > 0 ? await enBolsillos('emergency') / gastoMedio : 0,
      porCategoria: await gastosPorCategoria(base, '$mes-01', '$mes-31'),
      meses: meses,
      vencimientos: await proximosVencimientos(h, 14),
      hallazgos: await hallazgos(),
      mesActual: mes,
    );
  }

  /// Sin lo pendiente, como el saldo de las cuentas: las partes tienen que sumar el todo.
  Future<List<GastoPorCategoria>> gastosPorCategoria(
    String moneda,
    String desde,
    String hasta,
  ) async => <GastoPorCategoria>[
    for (final QueryRow r in await consulta(
      '''SELECT t.category_id AS id, coalesce(c.name, '') AS nombre,
            coalesce(c.icon, 'otros') AS icono, sum(t.amount_minor) AS monto
         FROM transactions t LEFT JOIN categories c ON c.id = t.category_id
         WHERE t.kind = 'expense' AND t.currency = ? AND t.occurred_on BETWEEN ? AND ?
           AND t.pending = 0
         GROUP BY t.category_id ORDER BY monto DESC''',
      <Object?>[moneda, desde, hasta],
    ))
      GastoPorCategoria(
        r.read<int?>('id'),
        r.read<String>('nombre'),
        r.read<String>('icono'),
        r.read<int>('monto'),
      ),
  ];

  Future<List<Mes>> _porMes(String moneda, String desde, String hasta) async => <Mes>[
    for (final QueryRow r in await consulta(
      '''SELECT substr(occurred_on, 1, 7) AS mes,
            coalesce(sum(CASE kind WHEN 'income' THEN amount_minor END), 0) AS entra,
            coalesce(sum(CASE kind WHEN 'expense' THEN amount_minor END), 0) AS sale
         FROM transactions
         WHERE currency = ? AND occurred_on BETWEEN ? AND ? AND pending = 0
         GROUP BY 1 ORDER BY 1''',
      <Object?>[moneda, desde, hasta],
    ))
      Mes(r.read<String>('mes'), r.read<int>('entra'), r.read<int>('sale')),
  ];

  /// Fugas, cobros duplicados y categorías que subieron.
  Future<List<Hallazgo>> hallazgos() async {
    final DateTime h = hoy();
    final String hace90 = clave(masDias(h, -90));
    // Los que la persona ya dio por buenos en el cierre del mes no vuelven a salir.
    final Set<String> vistos = await avisosRevisados();
    final List<Duplicado> repetidos = <Duplicado>[
      for (final QueryRow r in await consulta(
        '''SELECT a.id AS uno, b.id AS otro, coalesce(a.merchant, a.description) AS comercio,
              a.amount_minor AS monto, a.currency AS moneda, b.occurred_on AS fecha,
              a.occurred_on AS fecha_uno, coalesce(b.merchant, b.description) AS nombre_dos
           FROM transactions a JOIN transactions b
             ON b.id > a.id AND b.account_id = a.account_id AND b.amount_minor = a.amount_minor
            AND b.kind = 'expense' AND a.kind = 'expense'
            AND lower(coalesce(b.merchant, b.description)) = lower(coalesce(a.merchant, a.description))
            AND julianday(b.occurred_on) - julianday(a.occurred_on) BETWEEN 0 AND 3
           WHERE a.occurred_on >= ? ORDER BY b.occurred_on DESC LIMIT 200''',
        <Object?>[hace90],
      ))
        if (!vistos.contains(
          huellaDeRepetido(
            r.read<String>('fecha_uno'),
            r.read<String>('fecha'),
            r.read<int>('monto'),
            r.read<String>('moneda'),
            r.read<String>('nombre_dos'),
          ),
        ))
          Duplicado(
            <int>[r.read<int>('uno'), r.read<int>('otro')],
            r.read<String>('comercio'),
            r.read<int>('monto'),
            r.read<String>('moneda'),
            r.read<String>('fecha'),
          ),
    ];
    return <Hallazgo>[
      // Seis veces o más en 90 días, cada una por debajo de 1/50 del gasto medio mensual en
      // esa misma moneda (150 = 3 meses × 50).
      for (final QueryRow r in await consulta(
        '''WITH total AS (SELECT currency, max(sum(amount_minor) / 150, 1) AS umbral
               FROM transactions WHERE kind = 'expense' AND occurred_on >= ?1 GROUP BY currency)
           SELECT max(coalesce(t.merchant, t.description)) AS comercio, count(*) AS veces,
               sum(t.amount_minor) AS suma, t.currency AS moneda
           FROM transactions t JOIN total ON total.currency = t.currency
           WHERE t.kind = 'expense' AND t.occurred_on >= ?1 AND t.amount_minor <= total.umbral
             AND lower(trim(coalesce(t.merchant, t.description))) <> ''
           GROUP BY lower(trim(coalesce(t.merchant, t.description))), t.currency
           HAVING veces >= 6 ORDER BY suma DESC LIMIT 5''',
        <Object?>[hace90],
      ))
        Fuga(
          r.read<String>('comercio'),
          r.read<int>('veces'),
          r.read<int>('suma') * 365 ~/ 90,
          r.read<String>('moneda'),
        ),
      ...repetidos.take(10),
      ...await _inflacion(h),
    ];
  }

  /// Los últimos tres meses frente a los mismos del año anterior. Solo si entonces ya se
  /// llevaba la cuenta: contra un periodo a medias, cualquier gasto parece dispararse.
  Future<List<Inflacion>> _inflacion(DateTime h) async {
    String r(int dias) => clave(masDias(h, dias));
    final String? primero = (await una('SELECT min(occurred_on) AS f FROM transactions'))
        ?.read<String?>('f');
    if (primero == null || primero.compareTo(r(-440)) > 0) return const <Inflacion>[];
    final List<Inflacion> v = <Inflacion>[];
    for (final QueryRow f in await consulta(
      '''SELECT c.name AS nombre,
            coalesce(sum(CASE WHEN t.occurred_on >= ?1 THEN t.amount_minor END), 0) AS ahora,
            coalesce(sum(CASE WHEN t.occurred_on BETWEEN ?2 AND ?3 THEN t.amount_minor END), 0)
                AS antes
         FROM transactions t JOIN categories c ON c.id = t.category_id
         WHERE t.kind = 'expense' AND t.occurred_on >= ?2 AND t.currency = ?4 GROUP BY c.id''',
      <Object?>[r(-90), r(-455), r(-365), await moneda()],
    )) {
      final int ahora = f.read<int>('ahora'), antes = f.read<int>('antes');
      if (antes <= 0 || ahora <= 0) continue;
      final int bp = (ahora - antes) * 10000 ~/ antes;
      if (bp >= 1000) v.add(Inflacion(f.read<String>('nombre'), bp));
    }
    return v..sort((Inflacion a, Inflacion b) => b.variacionBp.compareTo(a.variacionBp));
  }

  Future<TuAno> tuAno(int ano) async {
    final String base = await moneda();
    final String desde = '$ano-01-01', hasta = '$ano-12-31';
    final List<Object?> periodo = <Object?>[desde, hasta];
    final List<Mes> meses = await _porMes(base, desde, hasta);
    Mes? mayor(int Function(Mes) valor) =>
        meses.isEmpty ? null : meses.reduce((Mes a, Mes b) => valor(b) > valor(a) ? b : a);
    return TuAno(
      ano: ano,
      moneda: base,
      ingresos: meses.fold(0, (int s, Mes m) => s + m.ingresos),
      gastos: meses.fold(0, (int s, Mes m) => s + m.gastos),
      movimientos: await entero(
        '''SELECT count(*) FROM transactions
           WHERE occurred_on BETWEEN ? AND ? AND currency = ? AND pending = 0''',
        <Object?>[...periodo, base],
      ),
      categorias: (await gastosPorCategoria(base, desde, hasta)).take(5).toList(),
      comercios: <(String, int)>[
        for (final QueryRow r in await consulta(
          '''SELECT max(merchant) AS comercio, count(*) AS veces FROM transactions
             WHERE kind = 'expense' AND merchant IS NOT NULL AND occurred_on BETWEEN ? AND ?
             GROUP BY lower(merchant) ORDER BY veces DESC LIMIT 5''',
          periodo,
        ))
          (r.read<String>('comercio'), r.read<int>('veces')),
      ],
      mesMasCaro: mayor((Mes m) => m.gastos)?.mes,
      mesMasAhorrador: mayor((Mes m) => m.ingresos - m.gastos)?.mes,
      metasLogradas: await entero(
        'SELECT count(*) FROM goals WHERE substr(achieved_at, 1, 10) BETWEEN ? AND ?',
        periodo,
      ),
      deudasLiquidadas: await entero(
        'SELECT count(*) FROM debts WHERE substr(closed_at, 1, 10) BETWEEN ? AND ?',
        periodo,
      ),
      intereses: await entero(
        '''SELECT coalesce(sum(p.interest_minor), 0) FROM debt_payments p
           JOIN debts d ON d.id = p.debt_id WHERE p.paid_on BETWEEN ? AND ? AND d.currency = ?''',
        <Object?>[...periodo, base],
      ),
      suscripciones: (await suscripciones())
          .where((SuscripcionConCosto s) => !s.cancelada)
          .fold(0, (int t, SuscripcionConCosto s) => t + (s.anualBase ?? 0)),
      diaFavorito: (await una(
        '''SELECT CAST(strftime('%w', occurred_on) AS INTEGER) AS dia FROM transactions
           WHERE kind = 'expense' AND occurred_on BETWEEN ? AND ? AND currency = ?
           GROUP BY 1 ORDER BY sum(amount_minor) DESC LIMIT 1''',
        <Object?>[...periodo, base],
      ))?.read<int?>('dia'),
    );
  }
}
