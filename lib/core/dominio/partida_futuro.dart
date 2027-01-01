import 'dart:math' as math;

import 'package:drift/drift.dart';

import '../database/app_database.dart';
import 'base.dart';
import 'cuaderno.dart';
import 'cuentas.dart';
import 'deudas.dart';
import 'dinero.dart';
import 'error.dart';
import 'fechas.dart';
import 'futuro.dart';
import 'perfil.dart';
import 'productos.dart';
import 'suscripciones.dart';
import 'tasas.dart';

/// El punto de partida de «Tu futuro», sacado de lo que la persona ya tiene registrado.
/// Las mismas reglas de `futuro.rs` en el escritorio.
const int _dias = 60;
const int _mesesNormales = 6;
const int _mesesDeHistoria = 12;
const List<String> _aMano = <String>['cash', 'bank', 'savings', 'digital_wallet'];

/// De desviación media a desviación típica, si los meses varían de forma normal.
const double _mediaATipica = 1.2533;
const int tasaMaximaBp = 10000;
const int decisionesPorPlan = 12;
const List<String> tiposDeDecision = <String>[
  'purchase',
  'job',
  'pause',
  'expense',
  'cut',
  'prepay',
];

/// Convierte a la moneda del perfil y apunta las que no tienen tasa: esas suman cero.
class ABase {
  ABase(List<Tasa> tasas, this.base) : _cambio = Cambio(tasas);

  static Future<ABase> de(AppDatabase db) async => ABase(await db.tasas(), await db.moneda());

  final Cambio _cambio;
  final String base;
  final Set<String> _faltan = <String>{};

  int call(int monto, String moneda) {
    final int? r = _cambio.convertir(monto, moneda, base);
    if (r == null) _faltan.add(moneda);
    return r ?? 0;
  }

  List<String> get sinTasa => _faltan.toList()..sort();
}

/// Una decisión guardada, con su mes en el calendario: al pasar el tiempo se acerca, no se
/// corre. Qué campos usa cada tipo lo dice [validarDecision].
class DecisionFutura {
  const DecisionFutura({
    required this.tipo,
    required this.empieza,
    this.id,
    this.plan = 1,
    this.plantilla = 'other',
    this.titulo,
    this.meses = 0,
    this.precio = 0,
    this.inicial = 0,
    this.tasaBp = 0,
    this.mensual = 0,
    this.unico = 0,
    this.ingreso = 0,
    this.parteBp = 0,
    this.deuda,
    this.activa = true,
  });

  final int? id;

  /// Cuál de los dos futuros que se comparan: 1 o 2.
  final int plan;
  final String tipo;

  /// De qué trata, para su icono y su nombre de fábrica: carro, casa, hijo…
  final String plantilla;
  final String? titulo;

  /// El mes en que empieza, `AAAA-MM`.
  final String empieza;

  /// Cuánto dura, o el plazo si es una compra; 0, para siempre.
  final int meses;
  final int precio;
  final int inicial;
  final int tasaBp;
  final int mensual;
  final int unico;
  final int ingreso;

  /// Qué parte del ingreso se sigue recibiendo en una pausa.
  final int parteBp;
  final int? deuda;
  final bool activa;

  /// [id] y [titulo] se quitan con `() => null`.
  DecisionFutura con({
    int? Function()? id,
    int? plan,
    String? Function()? titulo,
    String? empieza,
    int? meses,
    int? precio,
    int? inicial,
    int? tasaBp,
    int? mensual,
    int? unico,
    int? ingreso,
    int? parteBp,
    int? deuda,
    bool? activa,
  }) => DecisionFutura(
    id: id == null ? this.id : id(),
    plan: plan ?? this.plan,
    tipo: tipo,
    plantilla: plantilla,
    titulo: titulo == null ? this.titulo : titulo(),
    empieza: empieza ?? this.empieza,
    meses: meses ?? this.meses,
    precio: precio ?? this.precio,
    inicial: inicial ?? this.inicial,
    tasaBp: tasaBp ?? this.tasaBp,
    mensual: mensual ?? this.mensual,
    unico: unico ?? this.unico,
    ingreso: ingreso ?? this.ingreso,
    parteBp: parteBp ?? this.parteBp,
    deuda: deuda ?? this.deuda,
    activa: activa ?? this.activa,
  );

  /// Lo que entiende el motor, o `null` si está apagada. Lo que ya tocaba cuenta desde el
  /// mes que viene.
  Decision? paraElMotor(String hoy) {
    if (!activa) return null;
    final String clave = 'n${id ?? 0}';
    final int mes = math.max(1, mesesEntre(hoy, empieza));
    return switch (tipo) {
      'purchase' => Compra(
        clave,
        mes,
        precio: precio,
        inicial: inicial,
        tasaBp: tasaBp,
        plazo: meses,
        mensual: mensual,
      ),
      'job' => Trabajo(clave, mes, ingreso: ingreso),
      'pause' => Pausa(clave, mes, meses: meses, parteBp: parteBp),
      'expense' => Gasto(clave, mes, unico: unico, mensual: mensual, meses: meses),
      'cut' => Recorte(clave, mes, mensual: mensual),
      'prepay' when deuda != null => AbonoExtra(
        clave,
        mes,
        deuda: deuda!,
        unico: unico,
        mensual: mensual,
      ),
      _ => null,
    };
  }
}

/// Los supuestos que la persona cambió. `null` es «lo que dice mi historia».
class SupuestosFuturo {
  const SupuestosFuturo({this.ingreso, this.gasto, this.variacion, this.rendimientoBp = 0});

  final int? ingreso;
  final int? gasto;
  final int? variacion;
  final int rendimientoBp;

  bool get deFabrica => ingreso == null && gasto == null && variacion == null && rendimientoBp == 0;
}

class PartidaFuturo {
  const PartidaFuturo({
    required this.moneda,
    required this.hoy,
    required this.disponible,
    required this.aMano,
    required this.ingreso,
    required this.gasto,
    required this.variacion,
    required this.mesesVistos,
    required this.diario,
    required this.deudas,
    required this.supuestos,
    required this.historia,
    required this.fechas,
    required this.eventos,
    required this.monedasSinTasa,
  });

  final String moneda;
  final String hoy;

  /// Dinero disponible, sin descontar las tarjetas.
  final int disponible;

  /// Lo disponible menos lo que se debe en tarjetas.
  final int aMano;
  final int ingreso;

  /// Lo que se gasta en un mes normal, sin las cuotas de las deudas.
  final int gasto;
  final int variacion;

  /// De cuántos meses completos salen los tres anteriores. Con menos de dos se avisa.
  final int mesesVistos;

  /// Lo que se va cada día en gastos corrientes, sin suscripciones.
  final int diario;
  final List<DeudaFutura> deudas;
  final SupuestosFuturo supuestos;

  /// Lo que había a mano al acabar cada mes, del más antiguo al último completo.
  final List<({String mes, int aMano})> historia;
  final List<String> fechas;

  /// El ingreso viene sin nombre: se lo pone la pantalla en el idioma de la persona.
  final List<EventoDia> eventos;
  final List<String> monedasSinTasa;

  /// Lo que dice la historia, con lo que la persona haya cambiado encima.
  Partida get paraElMotor => Partida(
    aMano: aMano,
    ingreso: supuestos.ingreso ?? ingreso,
    gasto: supuestos.gasto ?? gasto,
    variacion: supuestos.variacion ?? variacion,
    rendimientoBp: supuestos.rendimientoBp,
    deudas: deudas,
  );
}

/// Los meses de [desde] a [hasta], de claves `AAAA-MM` o fechas completas.
int mesesEntre(String desde, String hasta) {
  int n(String c) => int.parse(c.substring(0, 4)) * 12 + int.parse(c.substring(5, 7));
  return n(hasta) - n(desde);
}

/// `2027-03` + 5 → `2027-08`. Vale con una fecha completa.
String sumarMeses(String mes, int n) {
  final int total = int.parse(mes.substring(0, 4)) * 12 + int.parse(mes.substring(5, 7)) - 1 + n;
  return '${(total ~/ 12).toString().padLeft(4, '0')}-${(total % 12 + 1).toString().padLeft(2, '0')}';
}

bool mesValido(String mes) => mes.length == 7 && deClave('$mes-01') != null;

bool _controles(String t) => t.runes.any((int c) => c < 32 || c >= 127 && c < 160);

void validarDecision(DecisionFutura d) {
  bool texto(String t, int n) => t.runes.length <= n && !_controles(t);
  exigir(
    (d.plan == 1 || d.plan == 2) &&
        tiposDeDecision.contains(d.tipo) &&
        texto(d.plantilla, 20) &&
        (d.titulo == null || texto(d.titulo!, 60)) &&
        mesValido(d.empieza) &&
        d.meses >= 0 &&
        d.meses <= mesesMaximos &&
        d.tasaBp >= 0 &&
        d.tasaBp <= tasaMaximaBp &&
        d.parteBp >= 0 &&
        d.parteBp <= 10000 &&
        <int>[d.precio, d.inicial, d.mensual, d.unico, d.ingreso].every(montoValido),
  );
  exigir(switch (d.tipo) {
    'purchase' => d.precio > 0 && d.inicial <= d.precio && (d.meses > 0 || d.inicial == d.precio),
    'pause' => d.meses > 0,
    'expense' => d.mensual + d.unico > 0,
    'cut' => d.mensual > 0,
    'prepay' => d.deuda != null && d.mensual + d.unico > 0,
    _ => true,
  });
}

/// El valor del medio, o la media de los dos del medio.
int mediana(List<int> valores) {
  if (valores.isEmpty) return 0;
  final List<int> v = <int>[...valores]..sort();
  final int m = v.length ~/ 2;
  return v.length.isOdd ? v[m] : (v[m - 1] + v[m]) ~/ 2;
}

/// Cuánto se aparta un mes cualquiera del normal, como desviación típica.
int variacionDe(List<int> valores) {
  if (valores.length < 2) return 0;
  final int centro = mediana(valores);
  final double suma = valores.fold(0, (double s, int v) => s + (v - centro).abs());
  return (suma / valores.length * _mediaATipica).round();
}

DateTime _mesesAntes(DateTime d, int n) => DateTime(d.year, d.month - n);
String _mesDe(DateTime d) => clave(d).substring(0, 7);

/// Las veces que cae el día [dia] del mes entre dos fechas, incluidas.
Iterable<DateTime> _diasDelMes(DateTime desde, DateTime hasta, int dia) sync* {
  DateTime d = proximoDiaDelMes(desde, dia);
  while (!d.isAfter(hasta)) {
    yield d;
    d = proximoDiaDelMes(masDias(d, 1), dia);
  }
}

extension Futuros on AppDatabase {
  /// Las decisiones de los dos futuros, en la moneda del perfil.
  Future<List<DecisionFutura>> decisionesFuturas() async {
    final ABase c = await ABase.de(this);
    return <DecisionFutura>[
      for (final QueryRow r in await consulta(
        'SELECT * FROM future_decisions ORDER BY starts_on, id',
      ))
        () {
          int monto(String columna) => c(r.read<int>(columna), r.read<String>('currency'));
          return DecisionFutura(
            id: r.read<int>('id'),
            plan: r.read<int>('plan'),
            tipo: r.read<String>('kind'),
            plantilla: r.read<String>('template'),
            titulo: r.read<String?>('title'),
            empieza: r.read<String>('starts_on').substring(0, 7),
            meses: r.read<int>('months'),
            precio: monto('price_minor'),
            inicial: monto('down_minor'),
            tasaBp: r.read<int>('annual_rate_bp'),
            mensual: monto('monthly_minor'),
            unico: monto('once_minor'),
            ingreso: monto('income_minor'),
            parteBp: r.read<int>('share_bp'),
            deuda: r.read<int?>('debt_id'),
            activa: r.read<bool>('enabled'),
          );
        }(),
    ];
  }

  Future<int> guardarDecision(DecisionFutura d) {
    validarDecision(d);
    return escribir(() async {
      if (d.deuda != null &&
          await una('SELECT 1 FROM debts WHERE id = ?', <Object?>[d.deuda]) == null) {
        throw const ErrorCapital(CodigoError.noExiste);
      }
      final List<Object?> valores = <Object?>[
        d.plan,
        d.tipo,
        d.plantilla,
        limpio(d.titulo),
        '${d.empieza}-01',
        d.meses,
        d.precio,
        d.inicial,
        d.tasaBp,
        d.mensual,
        d.unico,
        d.ingreso,
        d.parteBp,
        d.deuda,
        if (d.activa) 1 else 0,
        await moneda(),
      ];
      if (d.id case final int id) {
        await _exigirFila('future_decisions', id);
        await cambiar(
          '''UPDATE future_decisions SET plan = ?, kind = ?, template = ?, title = ?, starts_on = ?,
                months = ?, price_minor = ?, down_minor = ?, annual_rate_bp = ?, monthly_minor = ?,
                once_minor = ?, income_minor = ?, share_bp = ?, debt_id = ?, enabled = ?, currency = ?
             WHERE id = ?''',
          <Object?>[...valores, id],
        );
        return id;
      }
      exigir(
        await entero('SELECT count(*) FROM future_decisions WHERE plan = ?', <Object?>[d.plan]) <
            decisionesPorPlan,
      );
      await cambiar(
        '''INSERT INTO future_decisions (plan, kind, template, title, starts_on, months, price_minor,
              down_minor, annual_rate_bp, monthly_minor, once_minor, income_minor, share_bp, debt_id,
              enabled, currency) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)''',
        valores,
      );
      return entero('SELECT last_insert_rowid()');
    });
  }

  Future<void> borrarDecision(int id) =>
      escribir(() => cambiar('DELETE FROM future_decisions WHERE id = ?', <Object?>[id]));

  Future<void> _exigirFila(String tabla, int id) async {
    if (await una('SELECT 1 FROM $tabla WHERE id = ?', <Object?>[id]) == null) {
      throw const ErrorCapital(CodigoError.noExiste);
    }
  }

  Future<SupuestosFuturo> _supuestos(ABase c) async {
    final QueryRow? r = await una('SELECT * FROM future_assumptions ORDER BY id LIMIT 1');
    if (r == null) return const SupuestosFuturo();
    int? monto(String columna) {
      final int? m = r.read<int?>(columna);
      return m == null ? null : c(m, r.read<String>('currency'));
    }

    return SupuestosFuturo(
      ingreso: monto('income_minor'),
      gasto: monto('expense_minor'),
      variacion: monto('variation_minor'),
      rendimientoBp: r.read<int>('yield_bp'),
    );
  }

  Future<void> guardarSupuestos(SupuestosFuturo s) {
    exigir(
      <int?>[s.ingreso, s.gasto, s.variacion].nonNulls.every(montoValido) &&
          s.rendimientoBp >= 0 &&
          s.rendimientoBp <= tasaMaximaBp,
    );
    return escribir(() async {
      final List<Object?> valores = <Object?>[
        await moneda(),
        s.ingreso,
        s.gasto,
        s.variacion,
        s.rendimientoBp,
      ];
      final bool hay = await una('SELECT 1 FROM future_assumptions LIMIT 1') != null;
      await cambiar(
        hay
            ? '''UPDATE future_assumptions SET currency = ?, income_minor = ?, expense_minor = ?,
                   variation_minor = ?, yield_bp = ?'''
            : '''INSERT INTO future_assumptions (currency, income_minor, expense_minor,
                   variation_minor, yield_bp) VALUES (?, ?, ?, ?, ?)''',
        valores,
      );
    });
  }

  /// Lo que entró y lo que se gastó en cada mes completo reciente, sin las cuotas de las
  /// deudas. Lo anterior al primer movimiento no cuenta; un mes vacío en medio, sí.
  Future<List<({int entra, int sale})>> _mesesNormalesDe(DateTime h, ABase c) async {
    final Map<String, ({int entra, int sale})> porMes = <String, ({int entra, int sale})>{};
    for (final QueryRow r in await consulta(
      '''SELECT substr(occurred_on, 1, 7) AS mes, currency,
            coalesce(sum(CASE kind WHEN 'income' THEN amount_minor END), 0) AS entra,
            coalesce(sum(CASE kind WHEN 'expense' THEN amount_minor END), 0) AS sale
         FROM transactions WHERE pending = 0 AND occurred_on >= ? AND occurred_on < ?
           AND id NOT IN (SELECT transaction_id FROM debt_payments WHERE transaction_id IS NOT NULL)
         GROUP BY 1, 2''',
      <Object?>[clave(_mesesAntes(h, _mesesNormales)), clave(_mesesAntes(h, 0))],
    )) {
      final String mes = r.read<String>('mes');
      final String m = r.read<String>('currency');
      final ({int entra, int sale}) antes = porMes[mes] ?? (entra: 0, sale: 0);
      porMes[mes] = (
        entra: antes.entra + c(r.read<int>('entra'), m),
        sale: antes.sale + c(r.read<int>('sale'), m),
      );
    }
    if (porMes.isEmpty) return const <({int entra, int sale})>[];
    final String primero = porMes.keys.reduce((String a, String b) => a.compareTo(b) < 0 ? a : b);
    return <({int entra, int sale})>[
      for (int n = 1; n <= _mesesNormales; n++)
        if (_mesDe(_mesesAntes(h, n)).compareTo(primero) >= 0)
          porMes[_mesDe(_mesesAntes(h, n))] ?? (entra: 0, sale: 0),
    ];
  }

  /// El saldo de hoy, deshaciendo lo que pasó después de cada mes.
  Future<List<({String mes, int aMano})>> _historia(DateTime h, int aMano, ABase c) async {
    final Map<String, int> cambios = <String, int>{};
    for (final QueryRow r in await consulta(
      '''SELECT m.mes, a.currency, sum(m.monto) AS monto FROM (
            SELECT account_id AS cuenta, substr(occurred_on, 1, 7) AS mes,
                CASE WHEN kind IN ('income', 'adjustment') THEN amount_minor
                     ELSE -amount_minor END AS monto
            FROM transactions WHERE pending = 0
            UNION ALL
            SELECT counter_account_id, substr(occurred_on, 1, 7), amount_minor
            FROM transactions
            WHERE pending = 0 AND kind = 'transfer' AND counter_account_id IS NOT NULL
         ) m JOIN accounts a ON a.id = m.cuenta
         WHERE a.archived = 0 AND a.include_in_net_worth = 1
           AND a.kind IN ('cash', 'bank', 'savings', 'digital_wallet', 'credit_card')
         GROUP BY 1, 2''',
    )) {
      final String mes = r.read<String>('mes');
      cambios[mes] = (cambios[mes] ?? 0) + c(r.read<int>('monto'), r.read<String>('currency'));
    }
    if (cambios.isEmpty) return const <({String mes, int aMano})>[];
    final String actual = _mesDe(h);
    final String primero = cambios.keys.reduce((String a, String b) => a.compareTo(b) < 0 ? a : b);
    // Lo de este mes, y lo que tenga fecha futura, todavía no había pasado.
    int saldo = aMano;
    cambios.forEach((String mes, int monto) {
      if (mes.compareTo(actual) >= 0) saldo -= monto;
    });
    final List<({String mes, int aMano})> v = <({String mes, int aMano})>[];
    for (int n = 1; n <= _mesesDeHistoria; n++) {
      final String mes = _mesDe(_mesesAntes(h, n));
      if (mes.compareTo(primero) < 0) break;
      v.add((mes: mes, aMano: saldo));
      saldo -= cambios[mes] ?? 0;
    }
    return v.reversed.toList();
  }

  /// Todo lo que «Tu futuro» necesita para empezar.
  Future<PartidaFuturo> partidaDelFuturo() async {
    final DateTime h = hoy();
    final DateTime hasta = masDias(h, _dias);
    final ABase c = await ABase.de(this);
    final List<EventoDia> eventos = <EventoDia>[];
    void anotar(DateTime dia, String nombre, String tipo, int monto) {
      if (dia.isAfter(hasta) || monto == 0) return;
      eventos.add(EventoDia(fecha: clave(dia), nombre: nombre, tipo: tipo, monto: monto));
    }

    final List<CuentaConSaldo> todas = await cuentas(conArchivadas: true);
    final Set<int> tarjetas = <int>{
      for (final CuentaConSaldo x in todas)
        if (x.fila.kind == 'credit_card') x.fila.id,
    };
    int disponible = 0;
    int enTarjetas = 0;
    for (final CuentaConSaldo x in todas) {
      if (!x.fila.includeInNetWorth || x.fila.archived) continue;
      final int saldo = c(x.saldo, x.fila.currency);
      if (_aMano.contains(x.fila.kind)) disponible += saldo;
      if (x.fila.kind != 'credit_card') continue;
      enTarjetas += saldo;
      if (saldo < 0) {
        final int? dia = x.fila.dueDay;
        anotar(dia == null ? h : proximoDiaDelMes(h, dia), x.fila.name, 'tarjeta', saldo);
      }
    }
    final int aMano = disponible + enTarjetas;

    final List<({int entra, int sale})> meses = await _mesesNormalesDe(h, c);
    final int ingreso = mediana(<int>[for (final m in meses) m.entra]);
    final int gasto = mediana(<int>[for (final m in meses) m.sale]);

    // El sueldo, a partes iguales entre los días de pago. Lo de hoy se da por recibido.
    final UserProfile? perfil = await (select(userProfiles)..limit(1)).getSingleOrNull();
    final List<int> pago = perfil == null ? const <int>[] : diasDePago(perfil);
    final List<int> diasPago = pago.isEmpty ? const <int>[31] : pago;
    for (final int dia in diasPago) {
      for (final DateTime d in _diasDelMes(masDias(h, 1), hasta, dia)) {
        anotar(d, '', 'ingreso', ingreso ~/ diasPago.length);
      }
    }

    int enSuscripciones = 0;
    for (final SuscripcionConCosto s in await suscripciones()) {
      if (s.cancelada) continue;
      final int monto = c(s.fila.amountMinor, s.fila.currency);
      enSuscripciones += monto * cobrosAlAno(s.fila.cycle) ~/ 12;
      DateTime? d = deClave(s.fila.nextChargeOn);
      if (d == null) continue;
      final int dia = d.day;
      while (!d!.isAfter(hasta)) {
        anotar(d, s.fila.name, 'suscripcion', -monto);
        d = siguienteCobro(d, s.fila.cycle, dia);
      }
    }

    final List<DeudaFutura> lista = <DeudaFutura>[];
    for (final DeudaConAvance x in await deudas()) {
      final Deuda d = x.fila;
      if (x.cerrada || tarjetas.contains(d.accountId)) continue;
      final int saldo = c(d.balanceMinor, d.currency);
      final int cuota = c(d.minPaymentMinor, d.currency);
      int resta = saldo;
      for (final DateTime dia in _diasDelMes(h, hasta, d.dueDay ?? 31)) {
        if (dia == h && x.ultimoPago == clave(h)) continue;
        anotar(dia, d.name, 'deuda', -math.min(cuota, resta));
        resta = math.max(0, resta - cuota);
      }
      lista.add(
        DeudaFutura(id: d.id, nombre: d.name, saldo: saldo, tasaBp: d.annualRateBp, cuota: cuota),
      );
    }

    // Un cobro atrasado no se cuenta: no se sabe cuándo llega.
    final String claveHoy = clave(h);
    for (final AcuerdoConAbonos a in await acuerdos()) {
      if (a.cerrado) continue;
      for (final Cuota q in a.cuotas) {
        if (q.fecha.compareTo(claveHoy) < 0) continue;
        anotar(deClave(q.fecha)!, a.cliente, 'cobro', math.max(0, c(q.falta, a.fila.currency)));
      }
    }
    for (final CdtConRendimiento t in await cdts()) {
      if (t.fila.closedAt != null || t.fila.autoRenew || t.vence.isBefore(h)) continue;
      anotar(
        t.vence,
        t.fila.institution,
        'cdt',
        c(t.fila.principalMinor + t.rendimiento.neto, t.fila.currency),
      );
    }
    eventos.sort(
      (EventoDia a, EventoDia b) =>
          a.fecha != b.fecha ? a.fecha.compareTo(b.fecha) : a.nombre.compareTo(b.nombre),
    );

    return PartidaFuturo(
      moneda: c.base,
      hoy: claveHoy,
      disponible: disponible,
      aMano: aMano,
      ingreso: ingreso,
      gasto: gasto,
      variacion: variacionDe(<int>[for (final m in meses) m.entra - m.sale]),
      mesesVistos: meses.length,
      diario: math.max(0, gasto - enSuscripciones) * 12 ~/ 365,
      deudas: lista,
      supuestos: await _supuestos(c),
      historia: await _historia(h, aMano, c),
      fechas: <String>[for (int n = 0; n <= _dias; n++) clave(masDias(h, n))],
      eventos: eventos,
      monedasSinTasa: c.sinTasa,
    );
  }
}
