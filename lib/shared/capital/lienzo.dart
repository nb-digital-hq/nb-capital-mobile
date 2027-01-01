import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../theme/sc_colors.dart';

/// Piezas para las gráficas dibujadas a mano: colores de series, escalas y números que
/// llegan animados a la vez.

/// Los tonos de las series, los mismos del escritorio. En papel, tintas.
List<Color> seriesDe(ScColors c) {
  if (c.isFlat) return <Color>[c.text, c.text2, c.text3];
  return c.bg.computeLuminance() < 0.4
      ? const <Color>[
          Color(0xFF38BDF8),
          Color(0xFFFBBF24),
          Color(0xFFC084FC),
          Color(0xFF22D3EE),
          Color(0xFFF472B6),
        ]
      : const <Color>[
          Color(0xFF0369A1),
          Color(0xFFB45309),
          Color(0xFF7C3AED),
          Color(0xFF0E7490),
          Color(0xFFBE185D),
        ];
}

/// Marcas redondas (1, 2 o 5 por una potencia de diez) que cubren de [min] a [max].
List<double> marcasRedondas(double min, double max, {int cuantas = 4}) {
  final double rango = max - min;
  if (!(rango > 0) || !rango.isFinite) return <double>[min];
  final double bruto = rango / math.max(1, cuantas);
  final double potencia = math.pow(10, (math.log(bruto) / math.ln10).floor()).toDouble();
  final double paso =
      <int>[1, 2, 5, 10].firstWhere((int m) => m * potencia >= bruto, orElse: () => 10) * potencia;
  return <double>[for (double v = (min / paso).ceil() * paso; v <= max + paso * 1e-9; v += paso) v];
}

/// Varios números que van a su nuevo valor a la vez. Si cambia cuántos son, saltan: no hay
/// de dónde venir.
class ListaAnimada extends ImplicitlyAnimatedWidget {
  const ListaAnimada({
    super.key,
    required this.valores,
    required this.builder,
    required super.duration,
    super.curve = Curves.easeOutCubic,
  });

  final List<double> valores;
  final Widget Function(BuildContext context, List<double> v) builder;

  @override
  ImplicitlyAnimatedWidgetState<ListaAnimada> createState() => _ListaAnimadaState();
}

class _ListaAnimadaState extends AnimatedWidgetBaseState<ListaAnimada> {
  _TweenDeLista? _v;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) => _v = visitor(
    _v,
    widget.valores,
    (dynamic x) => _TweenDeLista(begin: x as List<double>),
  ) as _TweenDeLista?;

  @override
  Widget build(BuildContext context) => widget.builder(context, _v!.evaluate(animation));
}

class _TweenDeLista extends Tween<List<double>> {
  _TweenDeLista({super.begin});

  /// Aquí y no en [lerp]: en el primer instante [Tween] devuelve el valor de partida sin
  /// preguntar, y quien dibuja ya espera los números nuevos.
  @override
  List<double> transform(double t) => begin!.length == end!.length ? super.transform(t) : end!;

  @override
  List<double> lerp(double t) {
    final List<double> a = begin!, b = end!;
    return <double>[for (int i = 0; i < a.length; i++) ui.lerpDouble(a[i], b[i], t)!];
  }
}

/// Un texto de una línea en un lienzo. [ancla]: 0 empieza en el punto, 0,5 centrado, 1 acaba.
void escribir(
  Canvas lienzo,
  String texto,
  Offset punto,
  TextStyle estilo,
  TextScaler escala, {
  double ancla = 0,
}) {
  final TextPainter t = TextPainter(
    text: TextSpan(text: texto, style: estilo),
    textDirection: TextDirection.ltr,
    textScaler: escala,
    maxLines: 1,
  )..layout();
  t.paint(lienzo, punto - Offset(t.width * ancla, t.height / 2));
  t.dispose();
}

/// Una línea a trazos.
void trazos(Canvas lienzo, Path camino, Paint pincel, {double lleno = 5, double vacio = 4}) {
  for (final ui.PathMetric m in camino.computeMetrics()) {
    for (double d = 0; d < m.length; d += lleno + vacio) {
      lienzo.drawPath(m.extractPath(d, math.min(d + lleno, m.length)), pincel);
    }
  }
}
