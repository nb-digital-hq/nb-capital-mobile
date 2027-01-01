import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import '../../core/datos.dart';
import '../../core/dominio/dinero.dart';
import '../../core/dominio/fechas.dart';
import '../../core/dominio/mostrador.dart';
import '../../core/l10n/l10n.dart';
import '../../shared/capital/formulario.dart';
import '../../shared/capital/piezas.dart';
import '../../shared/theme/sc_colors.dart';
import '../../shared/theme/sc_tokens.dart';
import '../../shared/widgets/extremos.dart';
import '../../shared/widgets/tarjeta_base.dart';

/// La caja de un día: lo que debe haber, lo que hay y la diferencia.
class CajaDelDia extends ConsumerStatefulWidget {
  const CajaDelDia({super.key});

  @override
  ConsumerState<CajaDelDia> createState() => _CajaDelDiaState();
}

class _CajaDelDiaState extends ConsumerState<CajaDelDia> {
  String _dia = clave(hoy());

  @override
  Widget build(BuildContext context) {
    final String moneda = ref.watch(articulosProvider).value?.firstOrNull?.moneda ?? 'COP';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(ScSpace.gutter, ScSpace.m, ScSpace.gutter, ScSpace.m),
          child: CampoFecha(
            etiqueta: context.tx.mostrador.cajaDe,
            valor: _dia,
            alElegir: (String? v) => setState(
              // Un día que no ha llegado no tiene caja.
              () => _dia = v == null || v.compareTo(clave(hoy())) > 0 ? clave(hoy()) : v,
            ),
          ),
        ),
        Leido<Caja>(
          cajaProvider(_dia),
          builder: (BuildContext context, Caja c) =>
              _Cuadre(c, moneda: moneda, key: ValueKey<String>(c.dia)),
        ),
      ],
    );
  }
}

/// Una venta nueva refresca las cifras sin borrar lo que se está escribiendo.
class _Cuadre extends ConsumerStatefulWidget {
  const _Cuadre(this.c, {super.key, required this.moneda});

  final Caja c;
  final String moneda;

  @override
  ConsumerState<_Cuadre> createState() => _CuadreState();
}

class _CuadreState extends ConsumerState<_Cuadre> {
  late int? _base = widget.c.base, _contado = widget.c.contado;
  late String _nota = widget.c.nota ?? '';

  @override
  Widget build(BuildContext context) {
    final TextosExperienciasMostrador t = context.tx.mostrador;
    final ScColors s = context.sc;
    final Caja c = widget.c;
    String monto(int n) => dinero(n, widget.moneda);
    final int esperado = (_base ?? 0) + c.efectivo;
    final int? diferencia = _contado == null ? null : _contado! - esperado;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        TarjetaBase(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Cifra(rotulo: t.vendiste, valor: monto(c.total), grande: true),
              Text(t.cuantas(c.ventas), style: context.type.caption),
              const SizedBox(height: ScSpace.m),
              for (final (String m, int n) in <(String, int)>[
                ('cash', c.efectivo),
                ('transfer', c.transferencias),
                ('card', c.tarjetas),
                ('credit', c.fiado),
              ])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Extremos(
                    texto: t.metodos[m]!,
                    cifra: monto(n),
                    estilo: context.type.body,
                    estiloCifra: context.type.label,
                  ),
                ),
            ],
          ),
        ),
        TarjetaBase(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (c.contado != null) ...<Widget>[
                Row(
                  children: <Widget>[
                    Icon(Icons.check_circle_outline_rounded, size: 20, color: s.success),
                    const SizedBox(width: ScSpace.s),
                    Expanded(child: Text(t.cajaCerrada, style: context.type.label)),
                  ],
                ),
                const SizedBox(height: ScSpace.m),
              ],
              CampoDinero(
                etiqueta: t.base,
                valor: _base,
                moneda: widget.moneda,
                alCambiar: (int? v) => setState(() => _base = v),
              ),
              const SizedBox(height: 14),
              Extremos(
                texto: t.debeHaber,
                cifra: monto(esperado),
                estilo: context.type.body,
                estiloCifra: context.text.titleMedium,
              ),
              const SizedBox(height: 14),
              CampoDinero(
                etiqueta: t.contado,
                valor: _contado,
                moneda: widget.moneda,
                alCambiar: (int? v) => setState(() => _contado = v),
              ),
              if (diferencia != null)
                Padding(
                  padding: const EdgeInsets.only(top: ScSpace.s),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      diferencia == 0
                          ? t.cuadra
                          : diferencia > 0
                          ? t.sobra(monto(diferencia))
                          : t.faltan(monto(-diferencia)),
                      style: context.text.titleMedium?.copyWith(
                        color: diferencia == 0 ? s.success : s.warning,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 14),
              CampoTexto(
                etiqueta: t.nota,
                valor: _nota,
                maximo: 200,
                alCambiar: (String v) => _nota = v,
              ),
              const SizedBox(height: ScSpace.l),
              FilledButton(
                onPressed: _contado == null
                    ? null
                    : () => unawaited(
                        intentar(
                          context,
                          () => ref
                              .read(appDatabaseProvider)
                              .cerrarCaja(
                                c.dia,
                                base: _base ?? 0,
                                contado: _contado!,
                                nota: _nota.trim().isEmpty ? null : _nota.trim(),
                              ),
                        ),
                      ),
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                child: Text(c.contado == null ? t.cerrarCaja : t.corregirCaja),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
