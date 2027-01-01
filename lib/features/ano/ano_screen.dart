import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/datos.dart';
import '../../core/dominio/dinero.dart';
import '../../core/dominio/fechas.dart';
import '../../core/dominio/panel.dart';
import '../../core/l10n/l10n.dart';
import '../../shared/capital/fechas_texto.dart';
import '../../shared/capital/iconos.dart';
import '../../shared/capital/piezas.dart';
import '../../shared/theme/sc_colors.dart';
import '../../shared/theme/sc_tokens.dart';
import '../../shared/widgets/section_head.dart';
import '../../shared/widgets/tarjeta_base.dart';
import 'historia_ano.dart';

/// Tu año en dinero, disponible en cualquier momento.
class AnoScreen extends ConsumerStatefulWidget {
  const AnoScreen({super.key});

  @override
  ConsumerState<AnoScreen> createState() => _AnoScreenState();
}

class _AnoScreenState extends ConsumerState<AnoScreen> {
  int _ano = hoy().year;

  @override
  Widget build(BuildContext context) {
    final TextosCapitalWrapped t = context.tc.wrapped;
    final int actual = hoy().year;
    return PantallaModulo(
      titulo: t.titulo,
      clave: 'ano-$_ano',
      pestanas: Segmentos<int>(
        opciones: <int, String>{for (int a = actual - 3; a <= actual; a++) a: '$a'},
        valor: _ano,
        alElegir: (int a) => setState(() => _ano = a),
      ),
      children: <Widget>[
        Leido<TuAno>(
          tuAnoProvider(_ano),
          builder: (BuildContext context, TuAno d) => d.movimientos == 0
              ? Vacio(icono: Icons.auto_awesome_rounded, texto: t.vacio)
              : _Resumen(d),
        ),
      ],
    );
  }
}

class _Resumen extends StatelessWidget {
  const _Resumen(this.d);

  final TuAno d;

  @override
  Widget build(BuildContext context) {
    final ScColors c = context.sc;
    final TextosCapitalWrapped t = context.tc.wrapped;
    final String m = d.moneda;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        TarjetaBase(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Cifra(rotulo: t.ganaste, valor: dinero(d.ingresos, m), tono: c.success, grande: true),
              const SizedBox(height: ScSpace.l),
              Cifra(rotulo: t.gastaste, valor: dinero(d.gastos, m), grande: true),
              if (d.ahorroBp > 0) ...<Widget>[
                const SizedBox(height: ScSpace.l),
                Text(
                  t.ahorraste(porcentaje(d.ahorroBp, maximo: 0)),
                  style: context.text.titleMedium,
                ),
              ],
              const SizedBox(height: 8),
              Text(t.movimientos(d.movimientos), style: context.type.caption),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(ScSpace.gutter, ScSpace.xs, ScSpace.gutter, 0),
          child: FilledButton.icon(
            onPressed: () => unawaited(verHistoria(context, d)),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            icon: const Icon(Icons.auto_awesome_rounded, size: 20),
            label: Text(context.tx.ano.ver),
          ),
        ),
        if (d.categorias.isNotEmpty) ...<Widget>[
          SectionHead(title: t.topCategorias),
          TarjetaFilas(
            filas: <Widget>[
              for (final GastoPorCategoria g in d.categorias)
                FilaDinero(
                  icono: iconoDe(g.icono),
                  titulo: g.nombre.isEmpty ? context.tc.comun.sinCategoria : g.nombre,
                  cifra: dinero(g.monto, m),
                ),
            ],
          ),
        ],
        if (d.comercios.isNotEmpty) ...<Widget>[
          SectionHead(title: t.topComercios),
          TarjetaFilas(
            filas: <Widget>[
              for (final (String comercio, int veces) in d.comercios)
                FilaDinero(
                  icono: Icons.storefront_outlined,
                  titulo: comercio,
                  cifra: t.vecesComercio(veces),
                ),
            ],
          ),
        ],
        TarjetaBase(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              RejillaCifras(<Widget>[
                if (d.mesMasCaro != null)
                  Cifra(rotulo: t.mesMasCaro, valor: context.mesLargo(d.mesMasCaro!)),
                if (d.mesMasAhorrador != null)
                  Cifra(rotulo: t.mesMasAhorrador, valor: context.mesLargo(d.mesMasAhorrador!)),
                if (d.diaFavorito != null)
                  Cifra(rotulo: t.diaFavorito, valor: _mayuscula(t.diasSemana[d.diaFavorito!])),
                Cifra(rotulo: t.intereses, valor: dinero(d.intereses, m)),
                Cifra(rotulo: t.suscripciones, valor: dinero(d.suscripciones, m)),
              ]),
              for (final (IconData icono, String texto) in <(IconData, String)>[
                if (d.metasLogradas > 0) (Icons.track_changes_rounded, t.metas(d.metasLogradas)),
                if (d.deudasLiquidadas > 0)
                  (Icons.check_circle_outline_rounded, t.deudas(d.deudasLiquidadas)),
              ])
                Padding(
                  padding: const EdgeInsets.only(top: ScSpace.l),
                  child: Row(
                    children: <Widget>[
                      InsigniaIcono(icono: icono, tono: c.success),
                      const SizedBox(width: ScSpace.m),
                      Expanded(child: Text(texto, style: context.text.titleMedium)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

String _mayuscula(String t) => t.isEmpty ? t : t[0].toUpperCase() + t.substring(1);
