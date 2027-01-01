import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../theme/sc_colors.dart';
import '../theme/sc_estilo.dart';
import '../theme/sc_tokens.dart';
import 'lienzo.dart';
import 'trazado_svg.dart';

/// De qué se pinta cada pieza: `a` es el color de la meta, `b` el fondo, `c` el detalle.
enum _Tinta { a, b, c, claro, tronco, rueda, gota, mango }

/// Las ilustraciones de las metas, las mismas del escritorio, en un lienzo de 208×120.
const Map<String, List<(_Tinta, String)>> _escenas = <String, List<(_Tinta, String)>>{
  'travel': <(_Tinta, String)>[
    (_Tinta.c, 'M142 34a16 16 0 1 0 32 0a16 16 0 1 0 -32 0z'),
    (_Tinta.b, 'M0 92 44 46l26 27 20-19 46 50v16H0z'),
    (_Tinta.a, 'M0 100c30-10 52-10 82 0s60 10 126-4v24H0z'),
    (_Tinta.claro, 'm62 40 44-13c6-2 10 0 10 3s-3 5-8 7L74 48l-14 12-6 1 6-13-10 2-7-6 4-2 8 1z'),
  ],
  'home': <(_Tinta, String)>[
    (_Tinta.c, 'M23 32a13 13 0 1 0 26 0a13 13 0 1 0 -26 0z'),
    (_Tinta.b, 'M0 98c40-14 78-14 110-6s66 4 98-6v34H0z'),
    (_Tinta.claro, 'M72 56h66v46H72z'),
    (_Tinta.a, 'M60 60 105 24l45 36-6 7-39-31-39 31z'),
    (_Tinta.a, 'M97 76h17v26H97z'),
    (_Tinta.c, 'M79 68h12v12H79zM120 68h12v12h-12z'),
    (_Tinta.a, 'M154 72a16 16 0 1 0 32 0a16 16 0 1 0 -32 0z'),
    (_Tinta.tronco, 'M167 78h6v24h-6z'),
  ],
  'car': <(_Tinta, String)>[
    (_Tinta.c, 'M156 32a14 14 0 1 0 28 0a14 14 0 1 0 -28 0z'),
    (_Tinta.b, 'M0 84c44-26 74-22 108-8s66 10 100-6v50H0z'),
    (_Tinta.tronco, 'M0 100h208v20H0z'),
    (
      _Tinta.a,
      'M44 78c2-5 6-7 12-8l12-16c3-4 6-6 11-6h34c6 0 9 2 13 6l15 15 19 4c7 2 9 5 9 11v9c0 3-2 5-5 5H48c-4 0-6-2-6-6z',
    ),
    (_Tinta.claro, 'm79 68 8-11c1-2 3-3 6-3h7v14zM107 54h7c4 0 6 1 8 3l11 11h-26z'),
    (_Tinta.rueda, 'M59 99a11 11 0 1 0 22 0a11 11 0 1 0 -22 0z'),
    (_Tinta.rueda, 'M132 99a11 11 0 1 0 22 0a11 11 0 1 0 -22 0z'),
    (_Tinta.c, 'M65.5 99a4.5 4.5 0 1 0 9 0a4.5 4.5 0 1 0 -9 0z'),
    (_Tinta.c, 'M138.5 99a4.5 4.5 0 1 0 9 0a4.5 4.5 0 1 0 -9 0z'),
  ],
  'study': <(_Tinta, String)>[
    (_Tinta.b, 'M0 96h208v24H0z'),
    (
      _Tinta.claro,
      'M104 44c-14-9-32-11-50-9v54c18-2 36 0 50 9 14-9 32-11 50-9V35c-18-2-36 0-50 9z',
    ),
    (_Tinta.tronco, 'M102 44h4v53h-4z'),
    (
      _Tinta.a,
      'M64 47c10-1 20 0 28 4v5c-8-4-18-5-28-4zM64 60c10-1 20 0 28 4v5c-8-4-18-5-28-4zM144 47c-10-1-20 0-28 4v5c8-4 18-5 28-4zM144 60c-10-1-20 0-28 4v5c8-4 18-5 28-4z',
    ),
    (_Tinta.a, 'm104 8 38 14-38 14-38-14z'),
    (_Tinta.c, 'M137 23h4v17h-4z'),
    (_Tinta.c, 'M135 42a4 4 0 1 0 8 0a4 4 0 1 0 -8 0z'),
  ],
  'tech': <(_Tinta, String)>[
    (_Tinta.b, 'M52 58a52 52 0 1 0 104 0a52 52 0 1 0 -104 0z'),
    (_Tinta.a, 'M52 28c0-4 2-6 6-6h92c4 0 6 2 6 6v54H52z'),
    (_Tinta.claro, 'M59 29h90v46H59z'),
    (_Tinta.tronco, 'M38 82h132l-6 12c-1 2-3 3-6 3H50c-3 0-5-1-6-3z'),
    (_Tinta.c, 'M68 62h12v7H68zM86 52h12v17H86zM104 44h12v25h-12zM122 36h12v33h-12z'),
  ],
  'family': <(_Tinta, String)>[
    (_Tinta.c, 'M157 30a13 13 0 1 0 26 0a13 13 0 1 0 -26 0z'),
    (_Tinta.b, 'M0 94c50-18 120-18 208 0v26H0z'),
    (_Tinta.tronco, 'M69 44a11 11 0 1 0 22 0a11 11 0 1 0 -22 0z'),
    (_Tinta.a, 'M62 100V72c0-9 7-14 18-14s18 5 18 14v28z'),
    (_Tinta.tronco, 'M117 46a11 11 0 1 0 22 0a11 11 0 1 0 -22 0z'),
    (_Tinta.claro, 'M110 100V74c0-9 7-14 18-14s18 5 18 14v26z'),
    (_Tinta.tronco, 'M96 69a8 8 0 1 0 16 0a8 8 0 1 0 -16 0z'),
    (_Tinta.c, 'M92 104V88c0-6 5-9 12-9s12 3 12 9v16z'),
  ],
  'rainy': <(_Tinta, String)>[
    (_Tinta.b, 'M0 100h208v20H0z'),
    (_Tinta.gota, 'M28 20v12M56 38v12M178 26v12M160 52v12M36 62v12M188 66v12M140 8v12M78 8v12'),
    (
      _Tinta.a,
      'M104 24c30 0 52 20 54 46-8-7-18-7-27 0-8-7-19-7-27 0-8-7-19-7-27 0-9-7-19-7-27 0 2-26 24-46 54-46z',
    ),
    (_Tinta.claro, 'M104 24c-14 8-24 26-27 46 8-7 19-7 27 0 8-7 19-7 27 0-3-20-13-38-27-46z'),
    (_Tinta.mango, 'M104 18v74c0 6-3 9-8 9s-8-3-8-8'),
  ],
  'business': <(_Tinta, String)>[
    (_Tinta.b, 'M0 100h208v20H0z'),
    (_Tinta.claro, 'M54 50h100v52H54z'),
    (_Tinta.a, 'M50 26h108l8 26H42z'),
    (_Tinta.claro, 'M76 26h14l-3 26H70zM118 26h14l6 26h-17z'),
    (
      _Tinta.a,
      'M42 52h20.7a10.35 9 0 0 1-20.7 0zM83.4 52h20.7a10.35 9 0 0 1-20.7 0zM124.8 52h20.7a10.35 9 0 0 1-20.7 0z',
    ),
    (
      _Tinta.c,
      'M62.7 52h20.7a10.35 9 0 0 1-20.7 0zM104.1 52h20.7a10.35 9 0 0 1-20.7 0zM145.5 52H166a10.25 9 0 0 1-20.5 0z',
    ),
    (_Tinta.tronco, 'M118 70h24v32h-24z'),
    (_Tinta.b, 'M64 70h42v20H64z'),
  ],
};

final Map<String, List<(_Tinta, Path)>> _trazadas = <String, List<(_Tinta, Path)>>{};

List<(_Tinta, Path)> _piezas(String escena) => _trazadas[escena] ??= <(_Tinta, Path)>[
  for (final (_Tinta t, String d) in _escenas[escena] ?? _escenas['business']!) (t, trazadoSvg(d)),
];

/// La ilustración de una meta: primero apagada, y se pinta de abajo arriba con lo ahorrado.
class EscenaMeta extends StatelessWidget {
  const EscenaMeta(this.escena, {super.key, required this.avance});

  final String escena;
  final double avance;

  @override
  Widget build(BuildContext context) {
    final List<Color> series = seriesDe(context.sc);
    final int i = _escenas.keys.toList().indexOf(escena);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: avance.clamp(0, 1)),
      duration: ScMotion.of(context, const Duration(milliseconds: 700)),
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double v, _) => ExcludeSemantics(
        child: CustomPaint(
          painter: _PintorEscena(escena, v, context.sc, series[(i < 0 ? 0 : i) % series.length]),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _PintorEscena extends CustomPainter {
  _PintorEscena(this.escena, this.avance, this.c, this.serie);

  final String escena;
  final double avance;
  final ScColors c;
  final Color serie;

  Color _color(_Tinta t) {
    final bool noche = c.bg.computeLuminance() < 0.4;
    // De noche lo claro sigue siendo claro: una casa blanca, no un hueco.
    final Color luz = noche ? c.text : c.bg, sombra = noche ? c.bg : c.text;
    return switch (t) {
      _Tinta.a => serie,
      _Tinta.b => Color.lerp(c.bg2, serie, c.isFlat ? 0.2 : 0.42)!,
      _Tinta.c => c.isFlat ? c.text2 : c.warning,
      _Tinta.claro => Color.lerp(luz, serie, noche ? 0.22 : 0.08)!,
      _Tinta.tronco || _Tinta.rueda => Color.lerp(sombra, serie, noche ? 0.3 : 0.45)!,
      _Tinta.gota => Color.lerp(c.bg2, serie, 0.55)!,
      _Tinta.mango => Color.lerp(c.text, serie, 0.55)!,
    };
  }

  void _dibujar(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 208, 120),
      Paint()..color = Color.lerp(c.bg2, serie, 0.16)!,
    );
    for (final (_Tinta t, Path p) in _piezas(escena)) {
      final Paint pincel = Paint()..color = _color(t);
      if (t == _Tinta.gota || t == _Tinta.mango) {
        pincel
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round;
      }
      canvas.drawPath(p, pincel);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    // Llena el hueco sin deformarse, como una foto.
    final double e = size.width / 208 > size.height / 120 ? size.width / 208 : size.height / 120;
    canvas
      ..clipRect(Offset.zero & size)
      ..translate((size.width - 208 * e) / 2, (size.height - 120 * e) / 2)
      ..scale(e);
    if (avance < 1) {
      canvas.saveLayer(
        const Rect.fromLTWH(0, 0, 208, 120),
        Paint()..color = Colors.black.withValues(alpha: 0.4),
      );
      _dibujar(canvas);
      canvas.restore();
    }
    canvas.clipRect(Rect.fromLTRB(0, 120 * (1 - avance), 208, 120));
    _dibujar(canvas);
  }

  @override
  bool shouldRepaint(_PintorEscena o) =>
      o.escena != escena || o.avance != avance || o.c != c || o.serie != serie;
}

/// Elegir la ilustración de una meta, o ninguna.
class CampoEscena extends StatelessWidget {
  const CampoEscena({super.key, required this.valor, required this.alElegir});

  final String? valor;
  final ValueChanged<String?> alElegir;

  @override
  Widget build(BuildContext context) {
    final TextosExperienciasMetas t = context.tx.metas;
    final ScColors c = context.sc;
    final BorderRadius borde = BorderRadius.circular(context.estilo.radioFila);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(t.ilustracion, style: context.type.label),
        const SizedBox(height: 2),
        Text(t.ilustracionAyuda, style: context.type.caption),
        const SizedBox(height: ScSpace.s),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: <Widget>[
              for (final (String? id, String nombre) in <(String?, String)>[
                (null, t.ninguna),
                for (final MapEntry<String, String> e in t.escenas.entries) (e.key, e.value),
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Semantics(
                    button: true,
                    selected: id == valor,
                    label: nombre,
                    excludeSemantics: true,
                    child: InkWell(
                      onTap: () => alElegir(id),
                      borderRadius: borde,
                      child: SizedBox(
                        width: 112,
                        child: Column(
                          children: <Widget>[
                            Container(
                              height: 66,
                              clipBehavior: Clip.antiAlias,
                              foregroundDecoration: BoxDecoration(
                                borderRadius: borde,
                                border: Border.all(
                                  color: id == valor ? (c.isFlat ? c.text : c.accent) : c.line2,
                                  width: id == valor ? 2.5 : 1,
                                ),
                              ),
                              decoration: BoxDecoration(borderRadius: borde),
                              child: id == null
                                  ? Center(child: Icon(Icons.block_rounded, color: c.text3))
                                  : EscenaMeta(id, avance: 1),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              nombre,
                              textAlign: TextAlign.center,
                              style: context.type.caption.copyWith(
                                color: id == valor ? c.text : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
