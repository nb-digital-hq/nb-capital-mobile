import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dominio/dinero.dart';
import '../../core/dominio/panel.dart';
import '../../core/l10n/l10n.dart';
import '../../shared/capital/fechas_texto.dart';
import '../../shared/capital/formulario.dart';
import '../../shared/capital/lienzo.dart';
import '../../shared/theme/sc_colors.dart';
import '../../shared/theme/sc_theme.dart';
import '../../shared/theme/sc_tokens.dart';
import '../cuaderno/recibos.dart';
import 'laminas.dart';

/// Abre «Tu año en dinero» como historia, a pantalla completa.
Future<void> verHistoria(BuildContext context, TuAno d) =>
    Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder<void>(
        transitionDuration: ScMotion.of(context, ScMotion.standard),
        reverseTransitionDuration: ScMotion.of(context, ScMotion.quick),
        pageBuilder: (_, _, _) => HistoriaAno(d),
        transitionsBuilder: (_, Animation<double> a, _, Widget w) =>
            FadeTransition(opacity: a, child: w),
      ),
    );

/// Láminas que avanzan solas: se toca un lado para ir y venir, se mantiene para detenerlas y
/// se comparten como imagen. Los montos están apagados hasta que se enciendan.
class HistoriaAno extends StatefulWidget {
  const HistoriaAno(this.datos, {super.key});

  final TuAno datos;

  @override
  State<HistoriaAno> createState() => _HistoriaAnoState();
}

class _HistoriaAnoState extends State<HistoriaAno> with SingleTickerProviderStateMixin {
  static const Duration _dura = Duration(milliseconds: 5500);
  static const double _entra = 900 / 5500;

  late final AnimationController _reloj = AnimationController(vsync: this, duration: _dura)
    ..addStatusListener((AnimationStatus s) {
      if (s != AnimationStatus.completed) return;
      if (_i < _lista.length - 1) {
        _ir(1);
      } else {
        setState(() => _pausada = true);
      }
    });
  late List<Lamina> _lista;
  int _i = 0;
  bool _montos = false;
  bool? _pausa;

  bool get _pausada => _pausa ?? false;
  set _pausada(bool v) => _pausa = v;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _armar();
    // Con el movimiento apagado se pasa a mano y no corre nada.
    _pausa ??= !ScMotion.enabled(context);
    if (_pausada) {
      _reloj.value = 1;
    } else if (!_reloj.isAnimating) {
      unawaited(_reloj.forward());
    }
  }

  void _armar() {
    final String moneda = widget.datos.moneda;
    _lista = laminas(
      widget.datos,
      context.tx.ano,
      FormatoDeLaminas(
        // Aquí los montos tienen su propio interruptor, a la vista.
        monto: (int n) => dinero(n, moneda, siempre: true),
        pct: (num bp) => porcentaje(bp, maximo: 0),
        mes: context.mesLargo,
        dia: (int n) => context.tc.wrapped.diasSemana[n],
        sinCategoria: context.tc.comun.sinCategoria,
      ),
      montos: _montos,
    );
  }

  @override
  void dispose() {
    _reloj.dispose();
    super.dispose();
  }

  void _ir(int d) {
    setState(() => _i = (_i + d).clamp(0, _lista.length - 1));
    if (_pausada) {
      _reloj.value = 1;
    } else {
      unawaited(_reloj.forward(from: 0));
    }
  }

  void _alternar() {
    setState(() => _pausada = !_pausada);
    if (_pausada) return _reloj.stop();
    if (_reloj.value < 1) {
      unawaited(_reloj.forward());
    } else if (_i == _lista.length - 1) {
      _ir(-_i);
    } else {
      unawaited(_reloj.forward(from: 0));
    }
  }

  PintorLamina _pintor(double avance) => PintorLamina(
    lamina: _lista[_i],
    n: _i,
    avance: avance,
    colores: context.sc,
    firma: context.l10n.appName,
  );

  Future<void> _compartir() async {
    setState(() => _pausada = true);
    _reloj.stop();
    final PintorLamina pintor = _pintor(1);
    final String nombre = '${context.tx.ano.inicio} ${widget.datos.ano}.png';
    await intentar(context, () async {
      final ui.PictureRecorder grabado = ui.PictureRecorder();
      pintor.paint(Canvas(grabado), const Size(PintorLamina.ancho, PintorLamina.alto));
      final ui.Picture dibujo = grabado.endRecording();
      final ui.Image imagen = await dibujo.toImage(
        PintorLamina.ancho.toInt(),
        PintorLamina.alto.toInt(),
      );
      dibujo.dispose();
      final ByteData? png = await imagen.toByteData(format: ui.ImageByteFormat.png);
      imagen.dispose();
      await compartirArchivo(png!.buffer.asUint8List(), nombre);
    });
  }

  @override
  Widget build(BuildContext context) {
    final TextosExperienciasAno t = context.tx.ano;
    final ScColors c = context.sc;
    final Lamina l = _lista[_i];
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(ScSpace.s),
                child: Center(
                  child: AspectRatio(
                    aspectRatio: PintorLamina.ancho / PintorLamina.alto,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: LayoutBuilder(
                        builder: (BuildContext context, BoxConstraints b) => Semantics(
                          liveRegion: true,
                          label: '${t.lamina(_i + 1, _lista.length)}. ${l.lectura}',
                          onIncrease: _i < _lista.length - 1 ? () => _ir(1) : null,
                          onDecrease: _i > 0 ? () => _ir(-1) : null,
                          value: t.lamina(_i + 1, _lista.length),
                          increasedValue: t.siguiente,
                          decreasedValue: t.anterior,
                          child: GestureDetector(
                            excludeFromSemantics: true,
                            onTapUp: (TapUpDetails d) =>
                                _ir(d.localPosition.dx < b.maxWidth * 0.35 ? -1 : 1),
                            onLongPressStart: (_) => _reloj.stop(),
                            onLongPressEnd: (_) {
                              if (!_pausada) unawaited(_reloj.forward());
                            },
                            child: AnimatedBuilder(
                              animation: _reloj,
                              builder: (BuildContext context, _) => CustomPaint(
                                painter: _pintor(_reloj.value / _entra),
                                foregroundPainter: _Tiempo(
                                  cuantas: _lista.length,
                                  i: _i,
                                  lleva: _reloj.value,
                                  color: PintorLamina.tinta(c),
                                ),
                                size: Size.infinite,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(ScSpace.gutter, 0, ScSpace.gutter, ScSpace.s),
              child: Row(
                children: <Widget>[
                  IconButton(
                    tooltip: t.cerrar,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                  IconButton(
                    tooltip: _pausada ? t.seguir : t.pausar,
                    onPressed: _alternar,
                    icon: Icon(_pausada ? Icons.play_arrow_rounded : Icons.pause_rounded),
                  ),
                  IconButton(
                    tooltip: t.conMontos,
                    isSelected: _montos,
                    onPressed: () => setState(() {
                      _montos = !_montos;
                      _armar();
                    }),
                    icon: const Icon(Icons.visibility_off_outlined),
                    selectedIcon: const Icon(Icons.visibility_outlined),
                  ),
                  const SizedBox(width: ScSpace.s),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => unawaited(_compartir()),
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                      icon: const Icon(Icons.ios_share_rounded, size: 20),
                      label: Text(context.l10n.capCompartir),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Las rayas de arriba: cuántas láminas hay y cuánto falta de esta.
class _Tiempo extends CustomPainter {
  _Tiempo({required this.cuantas, required this.i, required this.lleva, required this.color});

  final int cuantas;
  final int i;
  final double lleva;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const double borde = 16, aire = 4;
    final double ancho = (size.width - borde * 2 - aire * (cuantas - 1)) / cuantas;
    for (int k = 0; k < cuantas; k++) {
      final double x = borde + k * (ancho + aire);
      void raya(double w, Color c) => canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, 14, w, 3.5), const Radius.circular(2)),
        Paint()..color = c,
      );
      raya(ancho, color.withValues(alpha: 0.26));
      final double parte = k < i ? 1 : (k > i ? 0 : lleva);
      if (parte > 0) raya(ancho * parte, color);
    }
  }

  @override
  bool shouldRepaint(_Tiempo o) =>
      o.i != i || o.lleva != lleva || o.cuantas != cuantas || o.color != color;
}

/// Dibuja una lámina en un lienzo de 1080×1920: lo que se ve es lo que se comparte.
class PintorLamina extends CustomPainter {
  PintorLamina({
    required this.lamina,
    required this.n,
    required this.avance,
    required this.colores,
    required this.firma,
  });

  static const double ancho = 1080;
  static const double alto = 1920;
  static const double _margen = 96;
  static const double _util = ancho - _margen * 2;

  final Lamina lamina;
  final int n;
  final double avance;
  final ScColors colores;
  final String firma;

  static Color tinta(ScColors c) => c.text;

  static double _suavizar(double x) => 1 - math.pow(1 - x.clamp(0, 1), 3).toDouble();

  /// Los tres círculos cambian de sitio con cada lámina.
  static const List<List<(double, double, double)>> _circulos = <List<(double, double, double)>>[
    <(double, double, double)>[(930, 300, 430), (90, 1640, 360), (860, 1500, 120)],
    <(double, double, double)>[(110, 240, 380), (1010, 1700, 460), (880, 330, 110)],
    <(double, double, double)>[(540, 1880, 620), (980, 180, 240), (120, 420, 130)],
  ];

  TextPainter _texto(
    String t,
    double cuerpo,
    FontWeight peso,
    Color color, {
    double ancho = _util,
    int renglones = 3,
    String familia = ScFonts.ui,
    double alto = 1.25,
  }) => TextPainter(
    text: TextSpan(
      text: t,
      style: TextStyle(
        fontFamily: familia,
        fontSize: cuerpo,
        fontWeight: peso,
        color: color,
        height: alto,
      ),
    ),
    textDirection: TextDirection.ltr,
    maxLines: renglones,
    ellipsis: '…',
  )..layout(maxWidth: ancho);

  @override
  void paint(Canvas canvas, Size size) {
    final double a = _suavizar(avance);
    final Color acento = colores.isFlat
        ? colores.text
        : <Color>[colores.accent, colores.warning, seriesDe(colores).first][n % 3];
    final Color fondo = Color.lerp(colores.bg, acento, colores.isFlat ? 0 : 0.16)!;
    final Color tinta = colores.text;
    canvas
      ..save()
      ..scale(size.width / ancho)
      ..clipRect(const Rect.fromLTWH(0, 0, ancho, alto))
      ..drawRect(const Rect.fromLTWH(0, 0, ancho, alto), Paint()..color = fondo);
    for (final (double x, double y, double r) in _circulos[n % 3]) {
      canvas.drawCircle(
        Offset(x, y),
        r * (0.85 + 0.15 * a),
        Paint()..color = Color.lerp(fondo, acento, colores.isFlat ? 0.06 : 0.14)!,
      );
    }

    double y = (lamina.barras.isEmpty ? 660 : 420) + (1 - a) * 60;
    void escribir(TextPainter t) {
      t.paint(canvas, Offset(_margen, y));
      y += t.height;
    }

    escribir(_texto(lamina.rotulo, 52, FontWeight.w600, tinta.withValues(alpha: a)));
    y += 14;
    // La palabra más larga manda en el tamaño: nunca se parte.
    double cuerpo = lamina.grande.length <= 6 ? 260 : 150;
    while (cuerpo > 84 &&
        lamina.grande
            .split(' ')
            .any(
              (String w) =>
                  _texto(
                    w,
                    cuerpo,
                    FontWeight.w700,
                    acento,
                    familia: ScFonts.display,
                    ancho: double.infinity,
                  ).width >
                  _util,
            )) {
      cuerpo -= 6;
    }
    escribir(
      _texto(
        lamina.grande,
        cuerpo,
        FontWeight.w700,
        acento.withValues(alpha: a),
        familia: ScFonts.display,
        alto: 1.05,
      ),
    );
    if (lamina.detalle case final String d) {
      y += 22;
      escribir(_texto(d, 52, FontWeight.w600, tinta.withValues(alpha: a)));
    }
    y += 90;
    for (final (int i, Barra b) in lamina.barras.indexed) {
      final double sale = _suavizar(avance * 1.8 - 0.25 - i * 0.12);
      final Color c = tinta.withValues(alpha: sale);
      final TextPainter valor = _texto(b.valor, 42, FontWeight.w700, c, ancho: 460, renglones: 1);
      final TextPainter nombre = _texto(
        b.nombre,
        42,
        FontWeight.w500,
        c,
        ancho: _util - valor.width - 40,
        renglones: 1,
      );
      valor.paint(canvas, Offset(ancho - _margen - valor.width, y));
      nombre.paint(canvas, Offset(_margen, y));
      if (b.parte > 0) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(_margen, y + 66, math.max(18, _util * b.parte * sale), 18),
            const Radius.circular(9),
          ),
          Paint()..color = acento.withValues(alpha: sale),
        );
      }
      y += b.parte > 0 ? 124 : 100;
    }
    _texto(firma, 36, FontWeight.w700, tinta).paint(canvas, const Offset(_margen, alto - 150));
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorLamina o) =>
      o.lamina != lamina || o.avance != avance || o.colores != colores;
}
