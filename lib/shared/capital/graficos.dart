import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/dominio/dinero.dart';
import '../../core/dominio/panel.dart';
import '../../core/l10n/l10n.dart';
import '../theme/sc_colors.dart';
import '../theme/sc_tokens.dart';
import 'fechas_texto.dart';

/// Ingresos y gastos de cada mes, en pares de barras. Se toca un mes para leer sus cifras.
class GraficoMeses extends StatefulWidget {
  const GraficoMeses({super.key, required this.meses, required this.moneda, this.alto = 150});

  final List<Mes> meses;
  final String moneda;
  final double alto;

  @override
  State<GraficoMeses> createState() => _GraficoMesesState();
}

class _GraficoMesesState extends State<GraficoMeses> {
  int? _elegido;

  @override
  Widget build(BuildContext context) {
    final ScColors c = context.sc;
    final List<Mes> v = widget.meses;
    if (v.isEmpty) return const SizedBox.shrink();
    final int e = math.min(_elegido ?? v.length - 1, v.length - 1);
    final int tope = v.fold(1, (int m, Mes x) => math.max(m, math.max(x.ingresos, x.gastos)));
    final Color ingreso = c.isFlat ? c.text : c.success;
    final Color gasto = c.isFlat ? c.text3 : c.accent;

    Widget barra(int valor, Color color) => Flexible(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 16),
        height: valor <= 0 ? 2 : math.max(3, valor / tope * (widget.alto - 26)),
        decoration: BoxDecoration(
          color: color,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
        ),
      ),
    );

    Widget leyenda(String t, int monto, Color color) => Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text('$t ${dineroCorto(monto, widget.moneda)}', style: context.type.caption),
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(context.mesLargo(v[e].mes), style: context.type.label),
        const SizedBox(height: 6),
        Wrap(
          spacing: 16,
          runSpacing: 4,
          children: <Widget>[
            leyenda(context.tc.panel.ingresos, v[e].ingresos, ingreso),
            leyenda(context.tc.panel.gastos, v[e].gastos, gasto),
          ],
        ),
        const SizedBox(height: ScSpace.m),
        SizedBox(
          height: widget.alto,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              for (final (int i, Mes m) in v.indexed)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: i == e,
                    label:
                        '${context.mesLargo(m.mes)}: '
                        '${context.tc.panel.ingresos} ${dinero(m.ingresos, widget.moneda)}, '
                        '${context.tc.panel.gastos} ${dinero(m.gastos, widget.moneda)}',
                    excludeSemantics: true,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() => _elegido = i),
                      child: Opacity(
                        opacity: i == e || c.isFlat ? 1 : 0.5,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: <Widget>[
                            Expanded(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: <Widget>[
                                  barra(m.ingresos, ingreso),
                                  const SizedBox(width: 3),
                                  barra(m.gastos, gasto),
                                ],
                              ),
                            ),
                            const SizedBox(height: 6),
                            FittedBox(
                              child: Text(
                                context.mesCorto(m.mes),
                                style: context.type.overline.copyWith(
                                  color: i == e ? c.text : c.text3,
                                  letterSpacing: 0,
                                ),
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

/// Barras sueltas de una serie (el saldo de cada año, lo que crece un ahorro).
class GraficoBarras extends StatelessWidget {
  const GraficoBarras({
    super.key,
    required this.valores,
    required this.descripcion,
    this.primera = 1,
    this.alto = 120,
  });

  final List<int> valores;
  final String descripcion;

  /// El número de la primera barra; las demás siguen de uno en uno.
  final int primera;
  final double alto;

  @override
  Widget build(BuildContext context) {
    final ScColors c = context.sc;
    if (valores.isEmpty) return const SizedBox.shrink();
    final int tope = valores.fold(1, math.max);
    final int paso = (valores.length / 6).ceil();
    return Semantics(
      label: descripcion,
      excludeSemantics: true,
      child: SizedBox(
        height: alto,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            for (final (int i, int v) in valores.indexed)
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 1.5),
                      constraints: const BoxConstraints(maxWidth: 26),
                      height: math.max(2, v / tope * (alto - 22)),
                      decoration: BoxDecoration(
                        color: c.isFlat ? c.text : c.accent,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                      ),
                    ),
                    SizedBox(
                      height: 20,
                      child: i % paso == 0
                          ? Center(
                              child: Text(
                                '${primera + i}',
                                style: context.type.overline.copyWith(letterSpacing: 0),
                              ),
                            )
                          : null,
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

/// Una sola barra partida: lo que se tiene frente a lo que se debe.
class BarraPartida extends StatelessWidget {
  const BarraPartida({super.key, required this.parte, required this.a, required this.b});

  /// De 0 a 1.
  final double parte;
  final Color a;
  final Color b;

  @override
  Widget build(BuildContext context) {
    final int n = (parte.clamp(0, 1) * 1000).round();
    return ExcludeSemantics(
      child: SizedBox(
        height: 8,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (n > 0)
              Expanded(
                flex: n,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: a, borderRadius: BorderRadius.circular(4)),
                ),
              ),
            if (n > 0 && n < 1000) const SizedBox(width: 3),
            if (n < 1000)
              Expanded(
                flex: 1000 - n,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: b, borderRadius: BorderRadius.circular(4)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
