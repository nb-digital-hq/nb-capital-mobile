import 'dart:math' as math;

/// El motor de «Tu futuro», igual que el del escritorio (`src/lib/core/futuro.ts`). Puro y
/// en enteros de unidades menores. Los dos se comprueban con `test/contratos/futuro.json`:
/// con los mismos datos, el teléfono y el PC enseñan el mismo futuro.
class DeudaFutura {
  const DeudaFutura({
    required this.id,
    required this.nombre,
    required this.saldo,
    required this.tasaBp,
    required this.cuota,
  });
  final int id;
  final String nombre;
  final int saldo;

  /// Tasa efectiva anual, en puntos básicos.
  final int tasaBp;
  final int cuota;
}

/// El punto de partida, en unidades menores de la moneda del perfil.
class Partida {
  const Partida({
    required this.aMano,
    required this.ingreso,
    required this.gasto,
    required this.variacion,
    required this.rendimientoBp,
    required this.deudas,
  });

  /// Dinero disponible menos lo que se debe en tarjetas.
  final int aMano;
  final int ingreso;

  /// Lo que se gasta en un mes normal, sin las cuotas de las deudas.
  final int gasto;

  /// Cuánto se aparta un mes cualquiera del mes normal.
  final int variacion;
  final int rendimientoBp;
  final List<DeudaFutura> deudas;
}

/// Una decisión sobre la línea. [mes] cuenta desde hoy: 1 es el mes que viene.
sealed class Decision {
  const Decision(this.id, this.mes);
  final String id;
  final int mes;
}

final class Compra extends Decision {
  const Compra(
    super.id,
    super.mes, {
    required this.precio,
    required this.inicial,
    required this.tasaBp,
    required this.plazo,
    required this.mensual,
  });
  final int precio;
  final int inicial;
  final int tasaBp;
  final int plazo;

  /// Lo que cuesta mantenerlo cada mes: seguro, gasolina, administración.
  final int mensual;
}

final class Trabajo extends Decision {
  const Trabajo(super.id, super.mes, {required this.ingreso});
  final int ingreso;
}

final class Pausa extends Decision {
  const Pausa(super.id, super.mes, {required this.meses, required this.parteBp});
  final int meses;
  final int parteBp;
}

final class Gasto extends Decision {
  const Gasto(
    super.id,
    super.mes, {
    required this.unico,
    required this.mensual,
    required this.meses,
  });
  final int unico;
  final int mensual;

  /// Cuántos meses dura; 0, para siempre.
  final int meses;
}

final class Recorte extends Decision {
  const Recorte(super.id, super.mes, {required this.mensual});
  final int mensual;
}

final class AbonoExtra extends Decision {
  const AbonoExtra(
    super.id,
    super.mes, {
    required this.deuda,
    required this.unico,
    required this.mensual,
  });
  final int deuda;
  final int unico;
  final int mensual;
}

class PuntoFuturo {
  const PuntoFuturo({
    required this.mes,
    required this.aMano,
    required this.deuda,
    required this.bajo,
    required this.alto,
    required this.entra,
    required this.sale,
  });
  final int mes;
  final int aMano;
  final int deuda;
  final int bajo;
  final int alto;
  final int entra;
  final int sale;
}

enum TipoHito { deudaPagada, sinDeudas, faltaDinero, seRecupera }

class HitoFuturo {
  const HitoFuturo(this.tipo, this.mes, [this.nombre]);
  final TipoHito tipo;
  final int mes;
  final String? nombre;
}

class Futuro {
  const Futuro({
    required this.puntos,
    required this.hitos,
    required this.minimo,
    required this.intereses,
    required this.noBajan,
  });

  /// El primero, el mes 0, es hoy.
  final List<PuntoFuturo> puntos;
  final List<HitoFuturo> hitos;
  final PuntoFuturo minimo;
  final int intereses;

  /// Deudas cuya cuota no alcanza ni para el interés.
  final List<String> noBajan;
}

const int mesesMaximos = 360;

/// Ocho de cada diez veces, si los meses varían como hasta ahora.
const double _ochoDeDiez = 1.2816;

/// La tasa de un mes equivalente a una efectiva anual en puntos básicos.
double tasaMensual(int bp) => math.pow(1 + bp / 10000, 1 / 12).toDouble() - 1;

/// Al entero más cercano, con la mitad hacia fuera del cero: `round` de Dart ya lo hace.
int _entero(double x) => x.round();

/// La cuota fija que paga [monto] en [plazo] meses.
int cuotaFija(int monto, int tasaBp, int plazo) {
  if (monto <= 0 || plazo <= 0) return 0;
  final double i = tasaMensual(tasaBp);
  if (i == 0) return (monto / plazo).ceil();
  return ((monto * i) / (1 - math.pow(1 + i, -plazo))).ceil();
}

class _Viva {
  _Viva(this.clave, this.nombre, this.tasa, this.cuota, this.saldo);
  final String clave;
  final String nombre;
  final double tasa;
  final int cuota;
  int saldo;
}

int _ingresoDe(Partida p, List<Decision> decisiones, int k) {
  int ingreso = p.ingreso;
  for (final Trabajo d in decisiones.whereType<Trabajo>()) {
    if (k >= d.mes) ingreso = d.ingreso;
  }
  for (final Pausa d in decisiones.whereType<Pausa>()) {
    if (k >= d.mes && k < d.mes + d.meses) ingreso = _entero(ingreso * d.parteBp / 10000);
  }
  return ingreso;
}

/// Lo que una decisión ya empezada suma al gasto de cada mes y lo que cuesta una sola vez.
({int mensual, int unico}) _pesoDe(Decision d, int k) {
  final bool estrena = k == d.mes;
  return switch (d) {
    Recorte() => (mensual: -d.mensual, unico: 0),
    Compra() => (mensual: d.mensual, unico: estrena ? d.inicial : 0),
    Gasto() => (
      mensual: d.meses == 0 || k < d.mes + d.meses ? d.mensual : 0,
      unico: estrena ? d.unico : 0,
    ),
    _ => (mensual: 0, unico: 0),
  };
}

int _gastoDe(Partida p, List<Decision> decisiones, int k) {
  int mensual = p.gasto;
  int unico = 0;
  for (final Decision d in decisiones) {
    if (k < d.mes) continue;
    final ({int mensual, int unico}) peso = _pesoDe(d, k);
    mensual += peso.mensual;
    unico += peso.unico;
  }
  return math.max(0, mensual) + unico;
}

/// Paga las deudas del mes. Devuelve lo que salió y cuánto fue interés.
({int salio, int interes}) _pagar(List<_Viva> vivas, List<Decision> decisiones, int k) {
  int salio = 0;
  int interes = 0;
  for (final _Viva v in vivas) {
    if (v.saldo <= 0) continue;
    final int i = _entero(v.saldo * v.tasa);
    int pago = v.cuota;
    for (final AbonoExtra d in decisiones.whereType<AbonoExtra>()) {
      if ('d${d.deuda}' != v.clave || k < d.mes) continue;
      pago += d.mensual + (k == d.mes ? d.unico : 0);
    }
    pago = math.min(pago, v.saldo + i);
    v.saldo += i - pago;
    salio += pago;
    interes += i;
  }
  return (salio: salio, interes: interes);
}

int _debe(List<_Viva> vivas) => vivas.fold(0, (int s, _Viva v) => s + v.saldo);

/// Las deudas que nacen este mes, por lo que se compra a plazos.
Iterable<_Viva> _nacen(List<Decision> decisiones, int k) sync* {
  for (final Compra d in decisiones.whereType<Compra>()) {
    if (d.mes != k || d.precio <= d.inicial) continue;
    final int saldo = d.precio - d.inicial;
    yield _Viva(d.id, '', tasaMensual(d.tasaBp), cuotaFija(saldo, d.tasaBp, d.plazo), saldo);
  }
}

/// Lo que merece una marca en la línea al pasar del mes `k - 1` al `k`.
Iterable<HitoFuturo> _marcas(int k, List<_Viva> abiertas, int antes, int ahora) sync* {
  int pagadas = 0;
  for (final _Viva v in abiertas) {
    if (v.saldo > 0) continue;
    pagadas++;
    if (v.nombre.isNotEmpty) yield HitoFuturo(TipoHito.deudaPagada, k, v.nombre);
  }
  if (abiertas.isNotEmpty && pagadas == abiertas.length) {
    yield HitoFuturo(TipoHito.sinDeudas, k);
  }
  if (antes >= 0 && ahora < 0) yield HitoFuturo(TipoHito.faltaDinero, k);
  if (antes < 0 && ahora >= 0) yield HitoFuturo(TipoHito.seRecupera, k);
}

/// Lleva la cuenta de [meses] meses. Las decisiones pueden venir en cualquier orden.
Futuro proyectar(Partida p, List<Decision> sueltas, int meses) {
  final int n = meses.clamp(1, mesesMaximos);
  final List<Decision> decisiones = <Decision>[...sueltas]
    ..sort((Decision a, Decision b) => a.mes != b.mes ? a.mes - b.mes : a.id.compareTo(b.id));
  final List<_Viva> vivas = <_Viva>[
    for (final DeudaFutura d in p.deudas)
      _Viva('d${d.id}', d.nombre, tasaMensual(d.tasaBp), d.cuota, d.saldo),
  ];
  final List<String> noBajan = <String>[
    for (final _Viva v in vivas)
      if (v.saldo > 0 && v.cuota <= _entero(v.saldo * v.tasa)) v.nombre,
  ];
  final double rinde = tasaMensual(p.rendimientoBp);
  final List<HitoFuturo> hitos = <HitoFuturo>[];
  int aMano = p.aMano;
  int intereses = 0;
  PuntoFuturo minimo = PuntoFuturo(
    mes: 0,
    aMano: aMano,
    deuda: _debe(vivas),
    bajo: aMano,
    alto: aMano,
    entra: 0,
    sale: 0,
  );
  final List<PuntoFuturo> puntos = <PuntoFuturo>[minimo];
  for (int k = 1; k <= n; k++) {
    vivas.addAll(_nacen(decisiones, k).toList());
    final int antes = aMano;
    final List<_Viva> abiertas = vivas.where((_Viva v) => v.saldo > 0).toList();
    final ({int salio, int interes}) pagado = _pagar(vivas, decisiones, k);
    final int entra = _ingresoDe(p, decisiones, k) + (aMano > 0 ? _entero(aMano * rinde) : 0);
    final int sale = _gastoDe(p, decisiones, k) + pagado.salio;
    aMano += entra - sale;
    intereses += pagado.interes;
    hitos.addAll(_marcas(k, abiertas, antes, aMano));
    final int margen = _entero(p.variacion * _ochoDeDiez * math.sqrt(k));
    final PuntoFuturo punto = PuntoFuturo(
      mes: k,
      aMano: aMano,
      deuda: _debe(vivas),
      bajo: aMano - margen,
      alto: aMano + margen,
      entra: entra,
      sale: sale,
    );
    puntos.add(punto);
    if (aMano < minimo.aMano) minimo = punto;
  }
  return Futuro(
    puntos: puntos,
    hitos: hitos,
    minimo: minimo,
    intereses: intereses,
    noBajan: noBajan,
  );
}

/// Algo que entra o sale un día concreto.
class EventoDia {
  const EventoDia({
    required this.fecha,
    required this.nombre,
    required this.tipo,
    required this.monto,
  });

  /// `AAAA-MM-DD`.
  final String fecha;
  final String nombre;

  /// `ingreso`, `suscripcion`, `deuda`, `tarjeta`, `cobro` o `cdt`.
  final String tipo;

  /// Positivo si entra.
  final int monto;
}

class DiaFuturo {
  const DiaFuturo(this.fecha, this.saldo, this.eventos);
  final String fecha;
  final int saldo;
  final List<EventoDia> eventos;
}

class Cerca {
  const Cerca({
    required this.dias,
    required this.corto,
    required this.causas,
    required this.minimo,
  });
  final List<DiaFuturo> dias;

  /// El primer día en que no alcanza, y en [causas] lo que más pesó desde el último ingreso.
  final DiaFuturo? corto;
  final List<EventoDia> causas;
  final DiaFuturo minimo;
}

/// Día a día desde `fechas.first`, que es hoy. [diario] es lo que se va cada día en gastos
/// corrientes; hoy no se descuenta, porque lo de hoy ya está en el saldo.
Cerca cerca(int saldoHoy, int diario, List<String> fechas, List<EventoDia> eventos) {
  final String hoy = fechas.isEmpty ? '' : fechas.first;
  final Map<String, List<EventoDia>> porDia = <String, List<EventoDia>>{};
  final List<EventoDia> orden = <EventoDia>[...eventos]
    ..sort(
      (EventoDia a, EventoDia b) =>
          a.monto != b.monto ? b.monto.compareTo(a.monto) : a.nombre.compareTo(b.nombre),
    );
  for (final EventoDia e in orden) {
    // Lo atrasado sigue pendiente: cuenta hoy.
    final String dia = e.fecha.compareTo(hoy) > 0 ? e.fecha : hoy;
    (porDia[dia] ??= <EventoDia>[]).add(e);
  }
  final List<DiaFuturo> dias = <DiaFuturo>[];
  int saldo = saldoHoy;
  DiaFuturo? corto;
  List<EventoDia> causas = const <EventoDia>[];
  List<EventoDia> desdeIngreso = <EventoDia>[];
  for (final (int i, String fecha) in fechas.indexed) {
    final List<EventoDia> suyos = porDia[fecha] ?? const <EventoDia>[];
    if (i > 0) saldo -= diario;
    for (final EventoDia e in suyos) {
      saldo += e.monto;
      desdeIngreso = e.monto > 0 ? <EventoDia>[] : <EventoDia>[...desdeIngreso, e];
    }
    final DiaFuturo dia = DiaFuturo(fecha, saldo, suyos);
    dias.add(dia);
    if (saldo < 0 && corto == null) {
      corto = dia;
      // Orden estable, como en el escritorio: a igual monto, el que ocurrió antes.
      final List<(int, EventoDia)> ordenadas = desdeIngreso.indexed.toList()
        ..sort(
          ((int, EventoDia) a, (int, EventoDia) b) =>
              a.$2.monto != b.$2.monto ? a.$2.monto.compareTo(b.$2.monto) : a.$1.compareTo(b.$1),
        );
      causas = <EventoDia>[for (final (_, EventoDia e) in ordenadas.take(3)) e];
    }
  }
  DiaFuturo minimo = dias.isEmpty ? DiaFuturo('', saldoHoy, const <EventoDia>[]) : dias.first;
  for (final DiaFuturo d in dias) {
    if (d.saldo < minimo.saldo) minimo = d;
  }
  return Cerca(dias: dias, corto: corto, causas: causas, minimo: minimo);
}
