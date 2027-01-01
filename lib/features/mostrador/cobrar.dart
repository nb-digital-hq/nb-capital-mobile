import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import '../../core/datos.dart';
import '../../core/dominio/cuaderno.dart';
import '../../core/dominio/cuentas.dart';
import '../../core/dominio/dinero.dart';
import '../../core/dominio/fechas.dart';
import '../../core/dominio/mostrador.dart';
import '../../core/l10n/l10n.dart';
import '../../shared/capital/formulario.dart';
import '../../shared/capital/piezas.dart';
import '../../shared/theme/sc_colors.dart';
import '../../shared/theme/sc_tokens.dart';
import '../../shared/widgets/chip_pill.dart';
import '../../shared/widgets/crece.dart';
import '../../shared/widgets/sheet.dart';
import 'recibo_venta.dart';
import 'venta_en_curso.dart';

/// Cobrar lo que hay en la venta. La hoja termina en «Vendido», con el recibo listo.
Future<void> abrirCobro(BuildContext context) =>
    mostrarHojaMenu<void>(context, builder: (_) => const _Cobro());

class _Cobro extends ConsumerStatefulWidget {
  const _Cobro();

  @override
  ConsumerState<_Cobro> createState() => _CobroState();
}

class _CobroState extends ConsumerState<_Cobro> {
  int? _descuento;
  bool _conDescuento = false;
  String _metodo = 'cash';
  int? _recibido;

  /// `null` hasta que se elige: mientras tanto manda la cuenta del negocio.
  (int?,)? _cuenta;
  int? _cliente;
  String _nombre = '';
  int? _cuotas = 1, _cadaDias = 30;
  bool _ocupado = false;
  ({Venta venta, int vueltas})? _hecha;

  AppDatabase get _db => ref.read(appDatabaseProvider);

  Future<void> _cobrar(List<LineaDeVenta> lineas, int total, int? cuenta) async {
    setState(() => _ocupado = true);
    final bool fiado = _metodo == 'credit';
    final bool bien = await intentar(context, () async {
      if (fiado && _cliente == null) {
        // Si la venta fallara, el segundo intento no crea a la misma persona otra vez.
        _cliente = await _db.guardarCliente(_nombre.trim());
      }
      final int id = await _db.registrarVenta(
        NuevaVenta(
          lineas: lineas,
          metodo: _metodo,
          descuento: _descuento ?? 0,
          cuenta: fiado ? null : cuenta,
          cliente: fiado ? _cliente : null,
          cuotas: _cuotas ?? 1,
          cadaDias: _cadaDias ?? 30,
        ),
      );
      final String dia = clave(hoy());
      final Venta v = (await _db.ventas(dia, dia)).firstWhere((Venta x) => x.id == id);
      _hecha = (
        venta: v,
        vueltas: _metodo == 'cash' && _recibido != null ? math.max(0, _recibido! - total) : 0,
      );
    });
    if (!mounted) return;
    setState(() => _ocupado = false);
    if (!bien) return;
    ref.read(ventaEnCursoProvider.notifier).vaciar();
    unawaited(HapticFeedback.mediumImpact());
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
    child: Crece(
      duracion: ScMotion.standard,
      child: _hecha == null ? _ticket(context) : _vendido(context),
    ),
  );

  Widget _vendido(BuildContext context) {
    final TextosExperienciasMostrador t = context.tx.mostrador;
    final (:Venta venta, :int vueltas) = _hecha!;
    String monto(int n) => dinero(n, venta.moneda, siempre: true);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: ScMotion.enabled(context) ? 0.6 : 1, end: 1),
            duration: ScMotion.of(context, const Duration(milliseconds: 420)),
            curve: Curves.easeOutBack,
            builder: (_, double e, Widget? w) => Transform.scale(scale: e, child: w),
            child: InsigniaIcono(icono: Icons.check_rounded, tono: context.sc.success, tamano: 72),
          ),
        ),
        const SizedBox(height: ScSpace.m),
        Semantics(
          liveRegion: true,
          child: Column(
            children: <Widget>[
              Text(
                venta.metodo == 'credit' ? t.fiado : t.vendido,
                textAlign: TextAlign.center,
                style: context.text.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(monto(venta.total), style: context.type.metricXL),
              if (vueltas > 0) ...<Widget>[
                const SizedBox(height: 6),
                Text(
                  t.vueltas(monto(vueltas)),
                  style: context.text.titleMedium?.copyWith(color: context.sc.success),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: ScSpace.xl),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          child: Text(t.otraVenta),
        ),
        const SizedBox(height: ScSpace.s),
        OutlinedButton.icon(
          onPressed: () => unawaited(compartirVenta(context, ref, venta)),
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          icon: const Icon(Icons.receipt_long_outlined, size: 20),
          label: Text('${context.l10n.capCompartir} · ${t.recibo}'),
        ),
      ],
    );
  }

  Widget _ticket(BuildContext context) {
    final TextosExperienciasMostrador t = context.tx.mostrador;
    final ScColors c = context.sc;
    final List<LineaDeVenta> lineas = ref.watch(ventaEnCursoProvider);
    if (lineas.isEmpty) return Vacio(icono: Icons.shopping_bag_outlined, texto: t.ticketVacio);
    final String moneda = ref.watch(articulosProvider).value?.firstOrNull?.moneda ?? 'COP';
    String monto(int n) => dinero(n, moneda, siempre: true);
    final int total = sumaDe(lineas) - (_descuento ?? 0);
    final int? cuenta = _cuenta == null ? ref.watch(negocioProvider).value?.cuenta : _cuenta!.$1;
    final bool fiado = _metodo == 'credit';
    final int? vueltas = _metodo == 'cash' && _recibido != null ? _recibido! - total : null;
    final bool lista = total > 0 && (!fiado || _cliente != null || _nombre.trim().isNotEmpty);
    final List<ClienteConSaldo> clientes =
        (ref.watch(clientesProvider).value ?? const <ClienteConSaldo>[])
            .where((ClienteConSaldo x) => !x.fila.archived)
            .toList();
    final List<CuentaConSaldo> cuentas =
        (ref.watch(cuentasProvider).value ?? const <CuentaConSaldo>[])
            .where((CuentaConSaldo x) => !x.fila.archived)
            .toList();
    final VentaEnCurso venta = ref.read(ventaEnCursoProvider.notifier);
    const Widget aire = SizedBox(height: 14);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Semantics(header: true, child: Text(t.ticket, style: context.text.titleLarge)),
            ),
            TextButton(
              onPressed: () {
                venta.vaciar();
                Navigator.of(context).pop();
              },
              child: Text(t.vaciar),
            ),
          ],
        ),
        for (final (int i, LineaDeVenta l) in lineas.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(l.nombre, style: context.type.label.copyWith(fontSize: 14.5)),
                      const SizedBox(height: 2),
                      Text(monto(l.cantidad * l.precio), style: context.type.caption),
                    ],
                  ),
                ),
                IconButton.outlined(
                  tooltip: t.menos(l.nombre),
                  onPressed: () => venta.cambiar(i, -1),
                  icon: Icon(
                    l.cantidad == 1 ? Icons.delete_outline_rounded : Icons.remove_rounded,
                    size: 20,
                  ),
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 40),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      '${l.cantidad}',
                      textAlign: TextAlign.center,
                      style: context.text.titleMedium,
                    ),
                  ),
                ),
                IconButton.outlined(
                  tooltip: t.uno(l.nombre),
                  onPressed: () => venta.cambiar(i, 1),
                  icon: const Icon(Icons.add_rounded, size: 20),
                ),
              ],
            ),
          ),
        const Divider(height: ScSpace.xl),
        Row(
          children: <Widget>[
            Expanded(child: Text(t.total, style: context.type.label)),
            Text(monto(total), style: context.text.headlineSmall),
          ],
        ),
        if (_conDescuento) ...<Widget>[
          aire,
          CampoDinero(
            etiqueta: t.descuento,
            valor: _descuento,
            moneda: moneda,
            foco: true,
            alCambiar: (int? v) => setState(() => _descuento = v),
          ),
        ] else
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => setState(() => _conDescuento = true),
              icon: const Icon(Icons.sell_outlined, size: 18),
              label: Text(t.descuento),
            ),
          ),
        const SizedBox(height: ScSpace.s),
        Text(t.comoPaga, style: context.type.caption),
        const SizedBox(height: 6),
        // De dos en dos: ninguna forma de pago queda sola en otra fila.
        for (int i = 0; i < metodosDePago.length; i += 2)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : ScSpace.s),
            child: Row(
              children: <Widget>[
                for (final String m in metodosDePago.skip(i).take(2)) ...<Widget>[
                  if (m != metodosDePago[i]) const SizedBox(width: ScSpace.s),
                  Expanded(
                    child: ChipPill(
                      label: t.metodos[m]!,
                      active: _metodo == m,
                      onTap: () => setState(() => _metodo = m),
                    ),
                  ),
                ],
              ],
            ),
          ),
        aire,
        if (fiado) ...<Widget>[
          if (clientes.isNotEmpty) ...<Widget>[
            CampoOpcion<int?>(
              etiqueta: t.quien,
              opciones: <int?, String>{
                null: t.otraPersona,
                for (final ClienteConSaldo x in clientes) x.fila.id: x.fila.name,
              },
              valor: _cliente,
              alElegir: (int? v) => setState(() => _cliente = v),
            ),
            aire,
          ],
          if (_cliente == null) ...<Widget>[
            CampoTexto(
              etiqueta: clientes.isEmpty ? t.quien : context.tc.comun.nombre,
              valor: _nombre,
              maximo: 60,
              mayusculas: TextCapitalization.words,
              alCambiar: (String v) => setState(() => _nombre = v),
            ),
            aire,
          ],
          EnLinea(
            CampoNumero(
              etiqueta: t.cuotas,
              valor: _cuotas,
              cifras: 3,
              alCambiar: (int? v) => setState(() => _cuotas = v),
            ),
            CampoNumero(
              etiqueta: t.cadaDias,
              valor: _cadaDias,
              cifras: 3,
              alCambiar: (int? v) => _cadaDias = v,
            ),
          ),
          const SizedBox(height: ScSpace.s),
          Text(t.fiadoAyuda, style: context.type.caption),
        ] else ...<Widget>[
          if (_metodo == 'cash') ...<Widget>[
            CampoDinero(
              etiqueta: t.recibido,
              valor: _recibido,
              moneda: moneda,
              alCambiar: (int? v) => setState(() => _recibido = v),
            ),
            if (vueltas != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    vueltas < 0 ? t.falta(monto(-vueltas)) : t.vueltas(monto(vueltas)),
                    style: context.text.titleMedium?.copyWith(
                      color: vueltas < 0 ? c.warning : c.success,
                    ),
                  ),
                ),
              ),
            aire,
          ],
          CampoOpcion<int?>(
            etiqueta: t.cuentaVentas,
            opciones: <int?, String>{
              null: t.sinCuenta,
              for (final CuentaConSaldo x in cuentas) x.fila.id: x.fila.name,
            },
            valor: cuenta,
            alElegir: (int? v) => setState(() => _cuenta = (v,)),
          ),
        ],
        const SizedBox(height: ScSpace.l),
        FilledButton(
          onPressed: lista && !_ocupado ? () => unawaited(_cobrar(lineas, total, cuenta)) : null,
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
          child: Text(fiado ? t.fiar(monto(total)) : t.cobrar(monto(total))),
        ),
      ],
    );
  }
}
