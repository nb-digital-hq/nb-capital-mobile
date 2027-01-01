import 'package:material_ui/material_ui.dart';

import '../../core/dominio/dinero.dart';
import '../../core/dominio/futuro.dart';
import '../../core/dominio/partida_futuro.dart';
import '../../core/l10n/l10n.dart';
import '../../shared/capital/fechas_texto.dart';
import '../../shared/capital/lienzo.dart';
import '../../shared/capital/piezas.dart';
import '../../shared/theme/sc_colors.dart';
import '../../shared/theme/sc_tokens.dart';
import '../../shared/widgets/section_head.dart';
import '../../shared/widgets/tarjeta_base.dart';

/// Los próximos sesenta días de una partida, con el ingreso ya nombrado.
Cerca cercaDe(PartidaFuturo p, TextosExperiencias tx) => cerca(
  p.disponible,
  p.diario,
  p.fechas,
  <EventoDia>[
    for (final EventoDia e in p.eventos)
      e.nombre.isEmpty
          ? EventoDia(fecha: e.fecha, nombre: tx.futuro.cerca.ingreso, tipo: e.tipo, monto: e.monto)
          : e,
  ],
);

/// «Tu futuro» de cerca: el dinero disponible día a día. Lo primero que se lee es si alcanza
/// y, si no, qué día se acaba y por qué.
class CercaFuturo extends StatefulWidget {
  const CercaFuturo(this.partida, {super.key});

  final PartidaFuturo partida;

  @override
  State<CercaFuturo> createState() => _CercaFuturoState();
}

class _CercaFuturoState extends State<CercaFuturo> {
  int? _mirando;

  @override
  Widget build(BuildContext context) {
    final ScColors c = context.sc;
    final TextosExperienciasFuturoCerca t = context.tx.futuro.cerca;
    final PartidaFuturo p = widget.partida;
    final Cerca d = cercaDe(p, context.tx);
    String monto(int n) => dinero(estimado(n), p.moneda);
    final DiaFuturo? corto = d.corto, visto = _mirando == null ? null : d.dias[_mirando!];
    final Color tono = corto == null ? c.success : c.danger;
    final String titulo = visto != null
        ? _mayuscula(context.diaDeLaSemana(visto.fecha))
        : corto == null
        ? t.alcanza
        : t.corto(context.diaDeLaSemana(corto.fecha), monto(-corto.saldo));
    final String detalle = visto != null
        ? <String>[
            t.quedan(monto(visto.saldo)),
            for (final EventoDia e in visto.eventos)
              '${e.nombre} ${dinero(e.monto, p.moneda, signo: true)}',
          ].join(' · ')
        : corto == null
        ? t.masJusto(context.diaDeLaSemana(d.minimo.fecha), monto(d.minimo.saldo))
        : d.causas.isEmpty
        ? ''
        : t.porque(
            context.enumerar(<String>[
              for (final EventoDia e in d.causas) '${e.nombre} (${monto(-e.monto)})',
            ]),
          );
    final List<DiaFuturo> conEventos = d.dias.where((DiaFuturo x) => x.eventos.isNotEmpty).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        TarjetaBase(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Semantics(
                liveRegion: true,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    InsigniaIcono(
                      icono: corto == null ? Icons.check_rounded : Icons.warning_amber_rounded,
                      tono: tono,
                    ),
                    const SizedBox(width: ScSpace.m),
                    Expanded(
                      child: ConstrainedBox(
                        // Con sitio para tres renglones, la gráfica no salta al mirar un día.
                        constraints: BoxConstraints(
                          minHeight: MediaQuery.textScalerOf(context).scale(84),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(titulo, style: context.text.titleLarge),
                            const SizedBox(height: 4),
                            Text(detalle, style: context.type.body),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: ScSpace.m),
              _Dias(
                dias: d.dias,
                moneda: p.moneda,
                mirando: _mirando,
                alMirar: (int? i) => setState(() => _mirando = i),
              ),
            ],
          ),
        ),
        Nota('${t.diario(monto(p.diario))} ${context.tx.futuro.estimacion}'),
        SectionHead(title: t.eventos),
        if (conEventos.isEmpty)
          Nota(t.sinEventos, icono: Icons.event_available_rounded)
        else
          TarjetaFilas(
            filas: <Widget>[
              for (final DiaFuturo x in conEventos)
                for (final (int i, EventoDia e) in x.eventos.indexed)
                  FilaDinero(
                    icono: switch (e.tipo) {
                      'ingreso' => Icons.payments_outlined,
                      'suscripcion' => Icons.repeat_rounded,
                      'deuda' => Icons.request_quote_outlined,
                      'tarjeta' => Icons.credit_card_rounded,
                      'cobro' => Icons.menu_book_rounded,
                      _ => Icons.account_balance_outlined,
                    },
                    titulo: e.nombre,
                    detalle: context.fechaCorta(x.fecha),
                    cifra: dinero(e.monto, p.moneda, signo: true),
                    tonoCifra: e.monto > 0 ? c.success : null,
                    detalleCifra: i == x.eventos.length - 1 ? t.quedan(monto(x.saldo)) : null,
                  ),
            ],
          ),
      ],
    );
  }
}

String _mayuscula(String t) => t.isEmpty ? t : t[0].toUpperCase() + t.substring(1);

/// Una barra por día. Se desliza el dedo para leer cualquiera.
class _Dias extends StatelessWidget {
  const _Dias({
    required this.dias,
    required this.moneda,
    required this.mirando,
    required this.alMirar,
  });

  final List<DiaFuturo> dias;
  final String moneda;
  final int? mirando;
  final ValueChanged<int?> alMirar;

  static const double _alto = 190;

  @override
  Widget build(BuildContext context) {
    final TextStyle estilo = context.type.overline.copyWith(letterSpacing: 0);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints b) {
        final double paso = b.maxWidth / dias.length;
        void mirar(double x) => alMirar((x / paso).floor().clamp(0, dias.length - 1));
        String leer(int i) =>
            '${context.diaDeLaSemana(dias[i].fecha)}: ${dinero(dias[i].saldo, moneda)}';
        final int i = mirando ?? 0;
        return Semantics(
          slider: true,
          label: context.tx.futuro.cerca.grafica,
          value: leer(i),
          increasedValue: leer((i + 1).clamp(0, dias.length - 1)),
          decreasedValue: leer((i - 1).clamp(0, dias.length - 1)),
          onIncrease: () => alMirar((i + 1).clamp(0, dias.length - 1)),
          onDecrease: () => alMirar((i - 1).clamp(0, dias.length - 1)),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (TapDownDetails d) => mirar(d.localPosition.dx),
            onTapUp: (_) => alMirar(null),
            onTapCancel: () => alMirar(null),
            onHorizontalDragStart: (DragStartDetails d) => mirar(d.localPosition.dx),
            onHorizontalDragUpdate: (DragUpdateDetails d) => mirar(d.localPosition.dx),
            onHorizontalDragEnd: (_) => alMirar(null),
            onHorizontalDragCancel: () => alMirar(null),
            child: CustomPaint(
              size: Size(b.maxWidth, _alto),
              painter: _PintorDias(
                dias: dias,
                moneda: moneda,
                mirando: mirando,
                colores: context.sc,
                estilo: estilo,
                escala: MediaQuery.textScalerOf(context),
                fecha: context.fechaCorta,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PintorDias extends CustomPainter {
  _PintorDias({
    required this.dias,
    required this.moneda,
    required this.mirando,
    required this.colores,
    required this.estilo,
    required this.escala,
    required this.fecha,
  });

  final List<DiaFuturo> dias;
  final String moneda;
  final int? mirando;
  final ScColors colores;
  final TextStyle estilo;
  final TextScaler escala;
  final String Function(String clave) fecha;

  @override
  void paint(Canvas canvas, Size size) {
    final ScColors c = colores;
    double min = 0, max = 100;
    for (final DiaFuturo d in dias) {
      if (d.saldo < min) min = d.saldo.toDouble();
      if (d.saldo > max) max = d.saldo.toDouble();
    }
    // Aire arriba para que las cifras del eje no queden bajo las barras.
    max += (max - min) * 0.16;
    const double abajo = 22;
    double y(double m) => 4 + (1 - (m - min) / (max - min)) * (size.height - abajo - 4);
    final double paso = size.width / dias.length;
    for (final (int i, DiaFuturo d) in dias.indexed) {
      final bool entra = d.eventos.any((EventoDia e) => e.monto > 0);
      final Color base = c.isFlat ? c.text : (d.saldo < 0 ? c.danger : c.accent);
      final double alfa = mirando == i || entra ? 1 : (c.isFlat ? 0.35 : 0.5);
      final double a = y(0), b = y(d.saldo.toDouble());
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(
            i * paso + 0.6,
            a < b ? a : b,
            (i + 1) * paso - 0.6,
            (a - b).abs() < 1.5 ? (a < b ? a : b) + 1.5 : (a > b ? a : b),
          ),
          const Radius.circular(1.6),
        ),
        Paint()..color = base.withValues(alpha: alfa),
      );
    }
    final Paint guia = Paint()..strokeWidth = 1;
    for (final double m in marcasRedondas(min, max, cuantas: 2)) {
      canvas.drawLine(
        Offset(0, y(m)),
        Offset(size.width, y(m)),
        guia..color = m == 0 ? c.text3 : c.line,
      );
      // Solo donde no hay barra detrás.
      if (m > dias.take(12).fold<int>(0, (int s, DiaFuturo d) => s > d.saldo ? s : d.saldo)) {
        escribir(canvas, dineroCorto(m.round(), moneda), Offset(0, y(m) - 8), estilo, escala);
      }
    }
    for (int i = 14; i < dias.length - 3; i += 14) {
      escribir(
        canvas,
        fecha(dias[i].fecha),
        Offset((i + 0.5) * paso, size.height - 8),
        estilo,
        escala,
        ancla: 0.5,
      );
    }
  }

  @override
  bool shouldRepaint(_PintorDias viejo) => true;
}
