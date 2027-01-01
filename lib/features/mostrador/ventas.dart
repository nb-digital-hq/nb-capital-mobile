import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import '../../core/datos.dart';
import '../../core/dominio/dinero.dart';
import '../../core/dominio/fechas.dart';
import '../../core/dominio/mostrador.dart';
import '../../core/l10n/l10n.dart';
import '../../shared/capital/fechas_texto.dart';
import '../../shared/capital/formulario.dart';
import '../../shared/capital/piezas.dart';
import '../../shared/theme/sc_colors.dart';
import '../../shared/theme/sc_tokens.dart';
import '../../shared/widgets/section_head.dart';
import '../../shared/widgets/sheet.dart';
import '../../shared/widgets/tarjeta_base.dart';
import 'recibo_venta.dart';

/// Las ventas de hoy, de la semana o del mes y lo que dejó cada artículo.
class VentasDelPeriodo extends ConsumerStatefulWidget {
  const VentasDelPeriodo({super.key});

  @override
  ConsumerState<VentasDelPeriodo> createState() => _VentasDelPeriodoState();
}

class _VentasDelPeriodoState extends ConsumerState<VentasDelPeriodo> {
  String _periodo = 'hoy';

  @override
  Widget build(BuildContext context) {
    final TextosExperienciasMostrador t = context.tx.mostrador;
    final ScColors c = context.sc;
    final DateTime h = hoy();
    final PeriodoDeVentas p = (
      desde: switch (_periodo) {
        'hoy' => clave(h),
        'mes' => '${clave(h).substring(0, 7)}-01',
        _ => clave(masDias(h, -6)),
      },
      hasta: clave(h),
    );
    final List<Venta> ventas = ref.watch(ventasProvider(p)).value ?? const <Venta>[];
    final String moneda = ref.watch(articulosProvider).value?.firstOrNull?.moneda ?? 'COP';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(ScSpace.gutter, ScSpace.xs, ScSpace.gutter, ScSpace.m),
          child: Segmentos<String>(
            opciones: t.periodos,
            valor: _periodo,
            compacto: true,
            alElegir: (String v) => setState(() => _periodo = v),
          ),
        ),
        Leido<ResumenDeVentas>(
          resumenDeVentasProvider(p),
          builder: (BuildContext context, ResumenDeVentas r) => ventas.isEmpty
              ? Vacio(icono: Icons.receipt_long_outlined, texto: t.sinVentas)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    TarjetaBase(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          RejillaCifras(<Widget>[
                            Cifra(rotulo: t.vendiste, valor: dinero(r.total, moneda)),
                            Cifra(
                              rotulo: t.ganaste,
                              valor: dinero(r.ganancia, moneda),
                              tono: r.ganancia < 0 ? c.warning : c.success,
                            ),
                          ]),
                          const SizedBox(height: ScSpace.m),
                          Text(
                            <String>[
                              t.cuantas(r.ventas),
                              if (r.sinCosto > 0) t.sinCosto(r.sinCosto),
                            ].join('. '),
                            style: context.type.caption,
                          ),
                        ],
                      ),
                    ),
                    SectionHead(title: t.pestanas['ventas']!),
                    TarjetaFilas(
                      filas: <Widget>[
                        for (final Venta v in ventas)
                          Opacity(
                            opacity: v.anulada ? 0.6 : 1,
                            child: FilaDinero(
                              icono: switch (v.metodo) {
                                'cash' => Icons.payments_outlined,
                                'transfer' => Icons.swap_horiz_rounded,
                                'card' => Icons.credit_card_rounded,
                                _ => Icons.menu_book_rounded,
                              },
                              titulo: _que(v),
                              detalle: <String>[
                                '${context.fechaCorta(v.cuando.substring(0, 10))}, '
                                    '${v.cuando.substring(11, 16)}',
                                t.metodos[v.metodo] ?? '',
                                ?v.cliente,
                                if (v.anulada) t.anulada,
                              ].join(' · '),
                              cifra: dinero(v.total, v.moneda),
                              alTocar: () => unawaited(_abrir(v)),
                            ),
                          ),
                      ],
                    ),
                    if (r.articulos.isNotEmpty) ...<Widget>[
                      SectionHead(title: t.loQueDeja),
                      TarjetaFilas(
                        filas: <Widget>[
                          for (final GananciaDeArticulo a in r.articulos)
                            FilaDinero(
                              icono: Icons.sell_outlined,
                              titulo: a.nombre,
                              detalle: '${t.unidades(a.cantidad)} · ${dinero(a.vendido, moneda)}',
                              cifra: a.ganancia == null
                                  ? t.costoSinAnotar
                                  : dinero(a.ganancia!, moneda),
                              tonoCifra: a.ganancia == null ? c.text2 : null,
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }

  static String _que(Venta v) => <String>[
    for (final LineaDeVenta l in v.lineas)
      l.cantidad == 1 ? l.nombre : '${l.cantidad} × ${l.nombre}',
  ].join(', ');

  Future<void> _abrir(Venta v) async {
    final TextosExperienciasMostrador t = context.tx.mostrador;
    final String? que = await mostrarHojaMenu<String>(
      context,
      builder: (BuildContext hoja) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(dinero(v.total, v.moneda), style: hoja.text.headlineSmall),
            const SizedBox(height: 4),
            Text(
              <String>[
                '${hoja.fechaCorta(v.cuando.substring(0, 10))}, ${v.cuando.substring(11, 16)}',
                t.metodos[v.metodo] ?? '',
                ?v.cliente,
                if (v.anulada) t.anulada,
              ].join(' · '),
              style: hoja.type.caption,
            ),
            const SizedBox(height: ScSpace.m),
            for (final LineaDeVenta l in v.lineas)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: <Widget>[
                    Expanded(child: Text('${l.cantidad} × ${l.nombre}', style: hoja.type.body)),
                    Text(dinero(l.cantidad * l.precio, v.moneda), style: hoja.type.label),
                  ],
                ),
              ),
            if (v.descuento > 0)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: <Widget>[
                    Expanded(child: Text(t.descuento, style: hoja.type.body)),
                    Text(dinero(-v.descuento, v.moneda), style: hoja.type.label),
                  ],
                ),
              ),
            if (!v.anulada) ...<Widget>[
              const SizedBox(height: ScSpace.l),
              FilledButton.icon(
                onPressed: () => Navigator.of(hoja).pop('recibo'),
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                icon: const Icon(Icons.receipt_long_outlined, size: 20),
                label: Text('${hoja.l10n.capCompartir} · ${t.recibo}'),
              ),
              TextButton(
                onPressed: () => Navigator.of(hoja).pop('anular'),
                style: TextButton.styleFrom(
                  foregroundColor: hoja.sc.danger,
                  minimumSize: const Size.fromHeight(48),
                ),
                child: Text(t.anular),
              ),
            ],
          ],
        ),
      ),
    );
    if (que == null || !mounted) return;
    if (que == 'recibo') return compartirVenta(context, ref, v);
    if (await confirmar(
          context,
          titulo: t.anularPregunta,
          mensaje: t.anularDetalle,
          accion: t.anular,
        ) &&
        mounted) {
      await intentar(context, () => ref.read(appDatabaseProvider).anularVenta(v.id));
    }
  }
}
