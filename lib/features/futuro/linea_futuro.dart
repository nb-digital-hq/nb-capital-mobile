import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dominio/dinero.dart';
import '../../core/dominio/futuro.dart';
import '../../core/dominio/partida_futuro.dart';
import '../../core/l10n/l10n.dart';
import '../../shared/capital/fechas_texto.dart';
import '../../shared/capital/lienzo.dart';
import '../../shared/theme/sc_colors.dart';
import '../../shared/theme/sc_tokens.dart';

typedef Marcador = ({int id, int mes, IconData icono, String nombre});

/// La línea de «Tu futuro»: la historia, el punto de hoy y lo que viene, con la franja de lo
/// más probable. Las decisiones se arrastran por el tiempo; al deslizar el dedo por la línea
/// se lee cualquier mes.
class LineaFuturo extends StatefulWidget {
  const LineaFuturo({
    super.key,
    required this.historia,
    required this.hoy,
    required this.elegido,
    required this.igual,
    required this.otro,
    required this.marcadores,
    required this.moneda,
    required this.alMover,
    required this.alTocar,
    required this.alMirar,
    this.mirando,
    this.alto = 260,
  });

  final List<({String mes, int aMano})> historia;
  final String hoy;
  final Futuro elegido;

  /// Si nada cambia; `null` cuando es la misma línea.
  final Futuro? igual;
  final Futuro? otro;
  final List<Marcador> marcadores;
  final String moneda;
  final void Function(int id, int mes) alMover;
  final ValueChanged<int> alTocar;

  /// El mes que se mira, o `null` al soltar.
  final ValueChanged<int?> alMirar;
  final int? mirando;
  final double alto;

  @override
  State<LineaFuturo> createState() => LineaFuturoState();
}

class LineaFuturoState extends State<LineaFuturo> {
  static const EdgeInsets _margen = EdgeInsets.fromLTRB(4, 34, 14, 26);
  int? _arrastrando;

  int get _meses => widget.elegido.puntos.length - 1;

  /// La historia en meses desde hoy: el mes pasado acabó hace tantos días como lleva este.
  List<(double, int)> get _pasado {
    final double fraccion = int.parse(widget.hoy.substring(8, 10)) / 31;
    final double tope = -math.max(3, (_meses * 0.3).round()).toDouble();
    return <(double, int)>[
      for (final ({String mes, int aMano}) m in widget.historia)
        if (1 - mesesEntre(m.mes, widget.hoy) - fraccion >= tope)
          (1 - mesesEntre(m.mes, widget.hoy) - fraccion, m.aMano),
    ];
  }

  double get _desde => math.min(-0.5, _pasado.firstOrNull?.$1 ?? 0);

  /// Las líneas enteras, y de la franja lo que quepa sin aplastarlas.
  (double, double) _limites() {
    final List<int> y = <int>[
      0,
      for (final (double, int) p in _pasado) p.$2,
      for (final Futuro f in <Futuro?>[widget.elegido, widget.igual, widget.otro].nonNulls)
        for (final PuntoFuturo p in f.puntos) p.aMano,
    ];
    final double min = y.reduce(math.min).toDouble(), max = y.reduce(math.max).toDouble();
    final double aire = math.max(max - min, 100) * 0.3;
    final PuntoFuturo fin = widget.elegido.puntos.last;
    final double abajo = math.min(min, math.max(min - aire, fin.bajo.toDouble()));
    final double arriba = math.max(max, math.min(max + aire, fin.alto.toDouble()));
    return (abajo, arriba + (arriba - abajo) * 0.06 + 1);
  }

  double _x(double mes, double ancho) =>
      _margen.left + (mes - _desde) / (_meses - _desde) * (ancho - _margen.horizontal);

  int _acotar(double mes, {int min = 0}) => mes.round().clamp(min, _meses);

  int _mesEn(double x, {int min = 0}) {
    final double ancho = (context.findRenderObject()! as RenderBox).size.width;
    return _acotar(
      _desde + (x - _margen.left) / (ancho - _margen.horizontal) * (_meses - _desde),
      min: min,
    );
  }

  /// El mes bajo un punto de la pantalla, para soltar una decisión ahí.
  int mesBajo(Offset global) =>
      _mesEn((context.findRenderObject()! as RenderBox).globalToLocal(global).dx, min: 1);

  void _mirar(double x) {
    final int m = _mesEn(x);
    if (m != widget.mirando) widget.alMirar(m);
  }

  @override
  Widget build(BuildContext context) {
    final TextosExperienciasFuturo t = context.tx.futuro;
    final (double min, double max) = _limites();
    final List<(double, int)> pasado = _pasado;
    final int n = _meses + 1;
    final Futuro? igual = widget.igual, otro = widget.otro;
    String leer(int mes) {
      final PuntoFuturo p = widget.elegido.puntos[mes];
      return '${context.mesYAno(sumarMeses(widget.hoy, mes))}: ${dinero(aproximado(p.aMano), widget.moneda)}';
    }

    final int mira = widget.mirando ?? _meses;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints b) => Semantics(
        slider: true,
        label: t.grafica,
        value: leer(mira),
        increasedValue: leer(math.min(_meses, mira + 1)),
        decreasedValue: leer(math.max(0, mira - 1)),
        onIncrease: () => widget.alMirar(math.min(_meses, mira + 1)),
        onDecrease: () => widget.alMirar(math.max(0, mira - 1)),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (TapDownDetails d) => _mirar(d.localPosition.dx),
          onTapUp: (_) => widget.alMirar(null),
          onTapCancel: () => widget.alMirar(null),
          onHorizontalDragStart: (DragStartDetails d) => _mirar(d.localPosition.dx),
          onHorizontalDragUpdate: (DragUpdateDetails d) => _mirar(d.localPosition.dx),
          onHorizontalDragEnd: (_) => widget.alMirar(null),
          onHorizontalDragCancel: () => widget.alMirar(null),
          child: SizedBox(
            height: widget.alto,
            child: ListaAnimada(
              duration: _arrastrando == null
                  ? ScMotion.of(context, ScMotion.standard)
                  : Duration.zero,
              valores: <double>[
                min,
                max,
                for (final PuntoFuturo p in widget.elegido.puntos) p.aMano.toDouble(),
                for (final PuntoFuturo p in widget.elegido.puntos) p.bajo.toDouble(),
                for (final PuntoFuturo p in widget.elegido.puntos) p.alto.toDouble(),
                if (igual != null)
                  for (final PuntoFuturo p in igual.puntos) p.aMano.toDouble(),
                if (otro != null)
                  for (final PuntoFuturo p in otro.puntos) p.aMano.toDouble(),
              ],
              builder: (BuildContext context, List<double> v) {
                List<double> tramo(int i) => v.sublist(2 + n * i, 2 + n * (i + 1));
                final List<double> y = tramo(0);
                double aY(double monto) {
                  final double util = widget.alto - _margen.vertical;
                  return _margen.top + (1 - (monto - v[0]) / (v[1] - v[0])) * util;
                }

                return Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _Pintor(
                          colores: context.sc,
                          estilo: context.type.overline.copyWith(letterSpacing: 0),
                          escala: MediaQuery.textScalerOf(context),
                          x: (double mes) => _x(mes, b.maxWidth),
                          y: aY,
                          desde: _desde,
                          limites: (v[0], v[1]),
                          pasado: pasado,
                          elegido: y,
                          bajo: tramo(1),
                          alto: tramo(2),
                          igual: igual == null ? null : tramo(3),
                          otro: otro == null ? null : tramo(igual == null ? 3 : 4),
                          mirando: widget.mirando,
                          moneda: widget.moneda,
                          hoy: t.hoy,
                          rotulos: _rotulos(context, b.maxWidth),
                        ),
                      ),
                    ),
                    ..._puestos(context, b.maxWidth, y, aY),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// Los meses que se escriben en el eje para que quepan.
  Map<int, String> _rotulos(BuildContext context, double ancho) {
    final int caben = math.max(1, ancho ~/ MediaQuery.textScalerOf(context).scale(58));
    final int paso = <int>[
      1,
      3,
      6,
      12,
      24,
    ].firstWhere((int p) => (_meses - _desde) / p <= caben, orElse: () => 24);
    final Map<int, String> v = <int, String>{};
    for (int i = 1; i <= _meses; i++) {
      final String clave = sumarMeses(widget.hoy, i);
      final int ano = int.parse(clave.substring(0, 4)), mes = int.parse(clave.substring(5)) - 1;
      final bool toca = mes % math.min(paso, 12) == 0 && (paso < 24 || ano.isEven);
      final double x = _x(i.toDouble(), ancho);
      if (!toca || x - _x(0, ancho) < 40 || ancho - x < 18) continue;
      final String corto = context.mesCorto(clave).toLowerCase();
      v[i] = paso >= 12
          ? '$ano'
          : mes == 0 || paso == 6
          ? '$corto ${clave.substring(2, 4)}'
          : corto;
    }
    return v;
  }

  /// Los marcadores; los que caen juntos se apilan para que ninguno tape a otro.
  List<Widget> _puestos(
    BuildContext context,
    double ancho,
    List<double> y,
    double Function(double) aY,
  ) {
    final ScColors c = context.sc;
    final List<(double, double)> sitios = <(double, double)>[];
    final List<Widget> v = <Widget>[];
    for (final Marcador m in widget.marcadores.where((Marcador m) => m.mes <= _meses)) {
      final double x = _x(m.mes.toDouble(), ancho), suelo = aY(y[m.mes]);
      final int debajo = sitios.where(((double, double) s) => (s.$1 - x).abs() < 34).length;
      final int hacia = suelo - 40 * (debajo + 1) < 18 ? 1 : -1;
      final double cy = suelo + hacia * (32 + 38.0 * debajo);
      sitios.add((x, cy));
      final bool tomado = _arrastrando == m.id;
      final String donde = context.mesYAno(sumarMeses(widget.hoy, m.mes));
      v
        ..add(
          Positioned(
            left: x - 0.75,
            top: math.min(cy, suelo),
            width: 1.5,
            height: (cy - suelo).abs(),
            child: IgnorePointer(child: ColoredBox(color: c.text3)),
          ),
        )
        ..add(
          Positioned(
            left: x - 24,
            top: cy - 24,
            width: 48,
            height: 48,
            child: Semantics(
              slider: true,
              button: true,
              label: context.tx.futuro.marcador(m.nombre),
              value: donde,
              increasedValue: context.mesYAno(sumarMeses(widget.hoy, math.min(_meses, m.mes + 1))),
              decreasedValue: context.mesYAno(sumarMeses(widget.hoy, math.max(1, m.mes - 1))),
              onIncrease: () => widget.alMover(m.id, math.min(_meses, m.mes + 1)),
              onDecrease: () => widget.alMover(m.id, math.max(1, m.mes - 1)),
              onTap: () => widget.alTocar(m.id),
              excludeSemantics: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => widget.alTocar(m.id),
                onHorizontalDragStart: (_) {
                  unawaited(HapticFeedback.selectionClick());
                  setState(() => _arrastrando = m.id);
                },
                onHorizontalDragUpdate: (DragUpdateDetails d) {
                  final int mes = mesBajo(d.globalPosition);
                  if (mes == m.mes) return;
                  unawaited(HapticFeedback.selectionClick());
                  widget.alMover(m.id, mes);
                },
                onHorizontalDragEnd: (_) => setState(() => _arrastrando = null),
                onHorizontalDragCancel: () => setState(() => _arrastrando = null),
                child: Center(
                  child: AnimatedContainer(
                    duration: ScMotion.of(context, ScMotion.quick),
                    width: tomado ? 42 : 34,
                    height: tomado ? 42 : 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: c.isFlat ? c.bg : (tomado ? c.accent : c.bg3),
                      border: Border.all(
                        color: c.isFlat ? c.text : (tomado ? c.accent : c.accent),
                        width: 1.5,
                      ),
                    ),
                    child: Icon(m.icono, size: 18, color: tomado && !c.isFlat ? c.ink : c.text),
                  ),
                ),
              ),
            ),
          ),
        );
    }
    return v;
  }
}

class _Pintor extends CustomPainter {
  _Pintor({
    required this.colores,
    required this.estilo,
    required this.escala,
    required this.x,
    required this.y,
    required this.desde,
    required this.limites,
    required this.pasado,
    required this.elegido,
    required this.bajo,
    required this.alto,
    required this.igual,
    required this.otro,
    required this.mirando,
    required this.moneda,
    required this.hoy,
    required this.rotulos,
  });

  final ScColors colores;
  final TextStyle estilo;
  final TextScaler escala;
  final double Function(double mes) x;
  final double Function(double monto) y;
  final double desde;
  final (double, double) limites;
  final List<(double, int)> pasado;
  final List<double> elegido;
  final List<double> bajo;
  final List<double> alto;
  final List<double>? igual;
  final List<double>? otro;
  final int? mirando;
  final String moneda;
  final String hoy;
  final Map<int, String> rotulos;

  Path _camino(List<double> v) =>
      Path()..addPolygon(<Offset>[for (final (int i, double m) in v.indexed) _punto(i, m)], false);

  Offset _punto(num mes, double monto) => Offset(x(mes.toDouble()), y(monto));

  @override
  void paint(Canvas canvas, Size size) {
    final ScColors c = colores;
    final Color principal = c.isFlat ? c.text : c.accent;
    final Paint linea = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final double izq = x(desde), der = x(elegido.length - 1.0);

    for (final double m in marcasRedondas(limites.$1, limites.$2, cuantas: 3)) {
      canvas.drawLine(
        Offset(izq, y(m)),
        Offset(der, y(m)),
        linea
          ..color = m == 0 ? c.text3 : c.line
          ..strokeWidth = 1,
      );
    }
    rotulos.forEach(
      (int mes, String t) => escribir(
        canvas,
        t,
        Offset(x(mes.toDouble()), size.height - 10),
        estilo,
        escala,
        ancla: 0.5,
      ),
    );

    // La franja de lo más probable y, debajo, el relleno de la línea.
    if (alto.last > bajo.last) {
      canvas.drawPath(
        Path()..addPolygon(<Offset>[
          for (final (int i, double m) in alto.indexed) _punto(i, m),
          for (int i = bajo.length - 1; i >= 0; i--) _punto(i, bajo[i]),
        ], true),
        Paint()..color = principal.withValues(alpha: c.isFlat ? 0.12 : 0.2),
      );
    }
    if (!c.isFlat) {
      final Rect r = Rect.fromLTRB(x(0), 0, der, y(0));
      canvas.drawPath(
        Path()..addPolygon(<Offset>[
          for (final (int i, double m) in elegido.indexed) _punto(i, m),
          Offset(der, y(0)),
          Offset(x(0), y(0)),
        ], true),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[principal.withValues(alpha: 0.32), principal.withValues(alpha: 0.03)],
          ).createShader(r.isEmpty ? Offset.zero & size : r),
      );
    }

    if (igual case final List<double> v) {
      trazos(
        canvas,
        _camino(v),
        linea
          ..color = c.text2
          ..strokeWidth = 1.6,
      );
    }
    if (otro case final List<double> v) {
      canvas.drawPath(
        _camino(v),
        linea
          ..color = seriesDe(c)[c.isFlat ? 1 : 2]
          ..strokeWidth = 2.4,
      );
    }
    if (pasado.isNotEmpty) {
      canvas.drawPath(
        Path()..addPolygon(<Offset>[
          for (final (double mes, int m) in pasado) _punto(mes, m.toDouble()),
          _punto(0, elegido.first),
        ], false),
        linea
          ..color = c.text2
          ..strokeWidth = 2.4,
      );
    }
    canvas
      ..drawLine(
        Offset(x(0), 22),
        Offset(x(0), size.height - 26),
        linea
          ..color = c.text3
          ..strokeWidth = 1,
      )
      ..drawPath(
        _camino(elegido),
        linea
          ..color = principal
          ..strokeWidth = 3,
      );
    escribir(
      canvas,
      hoy,
      Offset(x(0), 12),
      estilo.copyWith(color: c.text, fontWeight: FontWeight.w700),
      escala,
      ancla: x(0) < 24 ? 0 : 0.5,
    );
    for (final double m in marcasRedondas(limites.$1, limites.$2, cuantas: 3)) {
      if (m == 0) continue;
      final String t = dineroCorto(m.round(), moneda);
      final Offset o = Offset(izq, y(m) - 9);
      // Un respiro del color de la tarjeta: la línea de «Hoy» no tacha la cifra.
      escribir(canvas, t, o, estilo.copyWith(background: Paint()..color = c.bg2), escala);
    }
    void bola(Offset o, double r) => canvas
      ..drawCircle(o, r, Paint()..color = c.text)
      ..drawCircle(o, r - 2.5, Paint()..color = c.bg);
    bola(_punto(0, elegido.first), 6);

    if (mirando case final int m when m < elegido.length) {
      final Offset o = _punto(m, elegido[m]);
      canvas.drawLine(
        Offset(o.dx, 22),
        Offset(o.dx, size.height - 26),
        linea
          ..color = principal
          ..strokeWidth = 1.5,
      );
      bola(o, 7);
    }
  }

  @override
  bool shouldRepaint(_Pintor viejo) => true;
}
