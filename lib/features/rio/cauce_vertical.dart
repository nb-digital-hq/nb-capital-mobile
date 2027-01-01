import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../shared/capital/lienzo.dart';
import '../../shared/theme/sc_colors.dart';
import '../../shared/theme/sc_tokens.dart';

/// Una corriente del río con su renglón: lo que lleva y lo que se escribe a su lado.
class Afluente {
  const Afluente({
    required this.monto,
    required this.color,
    required this.nombre,
    required this.detalle,
    required this.lectura,
    this.alTocar,
  });

  final int monto;
  final Color color;
  final String nombre;
  final String detalle;

  /// Lo que dice el lector de pantalla.
  final String lectura;
  final VoidCallback? alTocar;
}

/// El río para una pantalla alta: las fuentes entran por la derecha, se juntan en un cauce
/// que baja por la izquierda y de él se va separando cada rama hasta su renglón. El ancho es
/// el monto, con la misma escala para todo el año.
class CauceVertical extends StatefulWidget {
  const CauceVertical({
    super.key,
    required this.fuentes,
    required this.ramas,
    required this.mayor,
    required this.rotuloRamas,
  });

  final List<Afluente> fuentes;
  final List<Afluente> ramas;

  /// Lo que llena el cauce entero.
  final int mayor;
  final String rotuloRamas;

  /// Con la letra grande o la pantalla chica el río se estrecha para que las cifras quepan enteras.
  static bool _estrecho(BuildContext context) {
    final double letra = MediaQuery.textScalerOf(context).scale(1);
    return letra > 1.4 || MediaQuery.sizeOf(context).width / letra < 290;
  }

  /// En una tableta o con el teléfono tumbado el río ocupa el sitio que hay.
  static bool _ancho(BuildContext context) => MediaQuery.sizeOf(context).width >= 700;

  /// Dónde empieza lo escrito, a la derecha del agua.
  static double sangria(BuildContext context) => switch (context) {
    _ when _ancho(context) => MediaQuery.sizeOf(context).width * 0.42,
    _ when _estrecho(context) => 104,
    _ => 150,
  };

  /// Lo que mide el cauce cuando va lleno.
  static double _cauce(BuildContext context) => switch (context) {
    _ when _ancho(context) => 176,
    _ when _estrecho(context) => 58,
    _ => 92,
  };

  @override
  State<CauceVertical> createState() => _CauceVerticalState();
}

class _CauceVerticalState extends State<CauceVertical> with SingleTickerProviderStateMixin {
  static const double _remanso = 58;

  /// El agua corre un rato tras cada cambio y luego se queda quieta: no gasta batería.
  static const Duration _corre = Duration(seconds: 9);
  late final Ticker _agua = createTicker((Duration t) {
    if (t >= _corre) _agua.stop();
    _corriente.value = t.inMicroseconds / 1e6;
  });
  final ValueNotifier<double> _corriente = ValueNotifier<double>(0);

  void _soltarAgua() {
    _agua.stop();
    if (ScMotion.enabled(context)) _agua.start();
  }

  List<int> _montos(CauceVertical w) => <int>[
    w.mayor,
    for (final Afluente a in w.fuentes) a.monto,
    for (final Afluente a in w.ramas) a.monto,
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _soltarAgua();
  }

  @override
  void didUpdateWidget(CauceVertical viejo) {
    super.didUpdateWidget(viejo);
    final List<int> a = _montos(viejo), b = _montos(widget);
    if (a.length != b.length || a.indexed.any(((int, int) x) => b[x.$1] != x.$2)) _soltarAgua();
  }

  @override
  void dispose() {
    _agua.dispose();
    _corriente.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<Afluente> todas = <Afluente>[...widget.fuentes, ...widget.ramas];
    final double cauce = CauceVertical._cauce(context);
    final double texto = CauceVertical.sangria(context);
    final double renglon = MediaQuery.textScalerOf(context).scale(57);
    return ListaAnimada(
      duration: ScMotion.of(context, const Duration(milliseconds: 900)),
      curve: Curves.easeInOutCubic,
      valores: <double>[
        for (final Afluente a in todas) a.monto / math.max(1, widget.mayor) * cauce,
        // Aparte, si está o no: una corriente muy fina ocupa su renglón entero.
        for (final Afluente a in todas) a.monto > 0 ? 1 : 0,
      ],
      builder: (BuildContext context, List<double> v) {
        final int n = todas.length, nf = widget.fuentes.length;
        double alto(int i) => math.max(renglon, v[i] + 10) * v[n + i];
        final List<double> altos = <double>[for (int i = 0; i < n; i++) alto(i)];
        final double altoFuentes = altos.take(nf).fold(0, (double s, double x) => s + x);
        double y = 0;
        final List<double> centros = <double>[
          for (int i = 0; i < n; i++)
            () {
              if (i == nf) y += _remanso;
              final double cy = y + altos[i] / 2;
              y += altos[i];
              return cy;
            }(),
        ];
        return SizedBox(
          height: y,
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: ExcludeSemantics(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _PintorRio(
                        gruesos: v.sublist(0, n),
                        centros: centros,
                        fuentes: nf,
                        remanso: altoFuentes + _remanso / 2,
                        colores: <Color>[for (final Afluente a in todas) a.color],
                        borde: context.sc.isFlat ? context.sc.text : null,
                        fondo: context.sc.bg2,
                        orilla: texto - 10,
                        corriente: _corriente,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: altoFuentes,
                left: texto,
                right: 0,
                height: _remanso,
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Semantics(
                      header: true,
                      child: Text(widget.rotuloRamas, style: context.type.overline),
                    ),
                  ),
                ),
              ),
              for (final (int i, Afluente a) in todas.indexed)
                if (altos[i] > 1)
                  Positioned(
                    top: centros[i] - altos[i] / 2,
                    left: 0,
                    right: 0,
                    height: altos[i],
                    child: _Renglon(a, presencia: v[n + i], sangria: texto, alto: renglon),
                  ),
            ],
          ),
        );
      },
    );
  }
}

class _Renglon extends StatelessWidget {
  const _Renglon(this.a, {required this.presencia, required this.sangria, required this.alto});

  final Afluente a;
  final double presencia;
  final double sangria;
  final double alto;

  @override
  Widget build(BuildContext context) => Semantics(
    button: a.alTocar != null,
    label: a.lectura,
    excludeSemantics: true,
    onTap: a.alTocar,
    child: Opacity(
      opacity: presencia.clamp(0, 1),
      child: InkWell(
        onTap: a.alTocar,
        borderRadius: BorderRadius.circular(12),
        child: ClipRect(
          child: OverflowBox(
            minHeight: 0,
            maxHeight: double.infinity,
            child: Padding(
              padding: EdgeInsets.only(left: sangria),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          a.nombre,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.type.label.copyWith(height: 1.2),
                        ),
                        Text(
                          a.detalle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.type.caption,
                        ),
                      ],
                    ),
                  ),
                  if (a.alTocar != null && sangria > 104)
                    Icon(Icons.chevron_right_rounded, size: 18, color: context.sc.text3),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _PintorRio extends CustomPainter {
  _PintorRio({
    required this.gruesos,
    required this.centros,
    required this.fuentes,
    required this.remanso,
    required this.colores,
    required this.borde,
    required this.fondo,
    required this.orilla,
    required this.corriente,
  }) : super(repaint: corriente);

  final List<double> gruesos;
  final List<double> centros;
  final int fuentes;

  /// La altura donde ya van todas juntas.
  final double remanso;
  final List<Color> colores;

  /// En papel las corrientes se distinguen por su contorno y no por su color.
  final Color? borde;
  final Color fondo;
  final double orilla;
  static const double _dura = 9;
  final ValueNotifier<double> corriente;

  /// El centro de una corriente: del renglón al cauce, o del cauce al renglón.
  Path _camino(double x, double yCauce, double yRenglon) {
    final double alto = (yRenglon - yCauce).abs();
    final double r = math.min(alto, orilla - x);
    final double hacia = yRenglon > yCauce ? 1 : -1;
    return Path()
      ..moveTo(x, yCauce)
      ..lineTo(x, yRenglon - hacia * r)
      ..cubicTo(x, yRenglon - hacia * r * 0.4, x + r * 0.45, yRenglon, x + r, yRenglon)
      ..lineTo(orilla, yRenglon);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final List<(Path, double, Color, bool)> v = <(Path, double, Color, bool)>[];
    // Las fuentes de arriba van por fuera (la izquierda) y las de abajo se les suman.
    double x = 0;
    for (int i = 0; i < fuentes; i++) {
      final double g = gruesos[i];
      if (g > 0) v.add((_camino(x + g / 2, remanso + 0.8, centros[i]), g, colores[i], true));
      x += g;
    }
    // Las ramas de arriba se separan primero: van por la derecha del cauce.
    x = gruesos.skip(fuentes).fold(0, (double s, double g) => s + g);
    for (int i = fuentes; i < gruesos.length; i++) {
      final double g = gruesos[i];
      x -= g;
      if (g > 0) v.add((_camino(x + g / 2, remanso, centros[i]), g, colores[i], false));
    }
    final Paint pincel = Paint()..style = PaintingStyle.stroke;
    // Las de abajo primero: al girar, las de arriba les pasan por delante.
    for (final (Path camino, double g, Color color, _) in v.reversed) {
      final double visible = math.max(g, 1.5);
      if (borde case final Color b) {
        canvas
          ..drawPath(
            camino,
            pincel
              ..color = b
              ..strokeWidth = visible,
          )
          ..drawPath(
            camino,
            pincel
              ..color = Color.lerp(fondo, color, 0.22)!
              ..strokeWidth = math.max(0, visible - 2.4),
          );
      } else {
        canvas.drawPath(
          camino,
          pincel
            ..color = color
            ..strokeWidth = visible,
        );
      }
    }
    if (borde != null) return;
    // El agua: reflejos finos que avanzan y se desvanecen al aquietarse.
    final double t = corriente.value;
    final double brillo = math.min(1, math.min(t, _dura - t) / 1.2);
    if (brillo <= 0) return;
    for (final (int i, (Path camino, double g, _, bool entra)) in v.indexed) {
      if (g < 3) continue;
      final int hilos = g > 40 ? 3 : (g > 16 ? 2 : 1);
      pincel
        ..color = fondo.withValues(alpha: 0.3 * brillo)
        ..strokeCap = StrokeCap.round
        ..strokeWidth = math.min(1.8, g / 4);
      for (final ui.PathMetric m in camino.computeMetrics()) {
        const double paso = 74, largo = 30;
        for (int h = 0; h < hilos; h++) {
          final double lado = hilos == 1 ? 0 : (h / (hilos - 1) - 0.5) * g * 0.6;
          // Las fuentes corren del renglón al cauce, al revés de como se trazan.
          final double fase = (t * (38 + h * 7) + i * 23 + h * 31) % paso;
          for (double d = (entra ? paso - fase : fase) - paso; d < m.length; d += paso) {
            final Path hilo = Path();
            bool abierto = false;
            for (int k = 0; k <= 5; k++) {
              final double en = d + largo * k / 5;
              if (en < 0 || en > m.length) continue;
              final ui.Tangent? p = m.getTangentForOffset(en);
              if (p == null) continue;
              final Offset o = p.position + Offset(-p.vector.dy, p.vector.dx) * lado;
              abierto ? hilo.lineTo(o.dx, o.dy) : hilo.moveTo(o.dx, o.dy);
              abierto = true;
            }
            canvas.drawPath(hilo, pincel);
          }
        }
      }
      pincel.strokeCap = StrokeCap.butt;
    }
  }

  @override
  bool shouldRepaint(_PintorRio viejo) => true;
}
