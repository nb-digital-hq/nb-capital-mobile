import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import '../../core/datos.dart';
import '../../core/dominio/activos.dart';
import '../../core/dominio/dinero.dart';
import '../../core/dominio/fechas.dart';
import '../../core/dominio/inversiones.dart';
import '../../core/l10n/l10n.dart';
import '../../core/network/precios_service.dart';
import '../../shared/capital/fechas_texto.dart';
import '../../shared/capital/formulario.dart';
import '../../shared/capital/piezas.dart';
import '../../shared/theme/sc_colors.dart';
import '../../shared/theme/sc_tokens.dart';
import '../../shared/widgets/tarjeta_base.dart';
import '../../shared/widgets/top_bar.dart';

IconData _iconoInversion(String tipo) => switch (tipo) {
  'crypto' => Icons.currency_bitcoin_rounded,
  'etf' => Icons.pie_chart_outline_rounded,
  'fund' => Icons.account_balance_outlined,
  _ => Icons.candlestick_chart_outlined,
};

IconData _iconoActivo(String tipo) => switch (tipo) {
  'property' => Icons.home_work_outlined,
  'vehicle' => Icons.directions_car_outlined,
  'equipment' => Icons.construction_rounded,
  _ => Icons.inventory_2_outlined,
};

/// El portafolio y los activos con lo que rentan.
class InversionesScreen extends ConsumerStatefulWidget {
  const InversionesScreen({super.key});

  @override
  ConsumerState<InversionesScreen> createState() => _InversionesScreenState();
}

class _InversionesScreenState extends ConsumerState<InversionesScreen> {
  String? _vista;
  bool _buscando = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _vista ??= GoRouterState.of(context).uri.queryParameters['vista'] ?? 'portafolio';
  }

  Future<void> _actualizar() async {
    final TextosCapital tc = context.tc;
    setState(() => _buscando = true);
    try {
      final int n = await ref.read(preciosServiceProvider).actualizarInversiones();
      if (mounted) {
        avisar(context, n == 0 ? tc.inversiones.ningunaEnLinea : tc.comun.actualizadas(n));
      }
    } on Object {
      if (mounted) avisar(context, context.l10n.capSinConexion);
    } finally {
      if (mounted) setState(() => _buscando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextosCapital tc = context.tc;
    final AppDatabase db = ref.read(appDatabaseProvider);
    final bool activos = _vista == 'activos';
    void nuevo() => unawaited(activos ? _formActivo(context, db) : _formInversion(context, db));
    return PantallaModulo(
      titulo: tc.inversiones.titulo,
      clave: 'inversiones-$_vista',
      accion: TopBarAction(
        icon: Icons.add_rounded,
        tooltip: activos ? tc.activos.nuevo : tc.inversiones.nueva,
        onPressed: nuevo,
      ),
      pestanas: Segmentos<String>(
        opciones: tc.inversiones.pestanas,
        valor: _vista!,
        alElegir: (String v) => setState(() => _vista = v),
      ),
      children: <Widget>[
        if (activos)
          Leido<List<ActivoConRenta>>(
            activosProvider,
            builder: (BuildContext context, List<ActivoConRenta> v) => v.isEmpty
                ? Vacio(
                    icono: Icons.home_work_outlined,
                    texto: tc.activos.vacio,
                    accion: tc.activos.nuevo,
                    alTocar: nuevo,
                  )
                : Column(children: <Widget>[for (final ActivoConRenta a in v) _Activo(a)]),
          )
        else
          Leido<List<InversionConPosicion>>(
            inversionesProvider,
            builder: (BuildContext context, List<InversionConPosicion> v) => v.isEmpty
                ? Vacio(
                    icono: Icons.trending_up_rounded,
                    texto: tc.inversiones.vacio,
                    accion: tc.inversiones.nueva,
                    alTocar: nuevo,
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      if (v.any((InversionConPosicion i) => i.fila.quoteOnline))
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: ScSpace.gutter),
                          child: OutlinedButton.icon(
                            onPressed: _buscando ? null : () => unawaited(_actualizar()),
                            icon: const Icon(Icons.refresh_rounded, size: 20),
                            label: Text(tc.inversiones.actualizarPrecios),
                          ),
                        ),
                      for (final InversionConPosicion i in v) _Inversion(i),
                    ],
                  ),
          ),
      ],
    );
  }
}

class _Inversion extends ConsumerWidget {
  const _Inversion(this.i);

  final InversionConPosicion i;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ScColors c = context.sc;
    final TextosCapitalInversiones t = context.tc.inversiones;
    final AppDatabase db = ref.read(appDatabaseProvider);
    final Inversion f = i.fila;
    final Posicion p = i.posicion;
    Color? signo(int? v) => v == null || v == 0 ? null : (v > 0 ? c.success : c.danger);
    return TarjetaBase(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
      onTap: () => unawaited(_formInversion(context, db, inversion: f)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              InsigniaIcono(icono: _iconoInversion(f.kind)),
              const SizedBox(width: ScSpace.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(f.name, style: context.type.label.copyWith(fontSize: 15)),
                    Text('${f.symbol} · ${t.tipos[f.kind] ?? ''}', style: context.type.caption),
                  ],
                ),
              ),
              Text(porcentaje(i.pesoBp, maximo: 1), style: context.type.caption),
            ],
          ),
          const SizedBox(height: ScSpace.l),
          Cifra(rotulo: t.valorActual, valor: dinero(i.valor, f.currency), grande: true),
          const SizedBox(height: ScSpace.l),
          RejillaCifras(<Widget>[
            Cifra(
              rotulo: t.noRealizada,
              valor: dinero(i.noRealizada, f.currency, signo: true),
              tono: signo(i.noRealizada),
            ),
            Cifra(rotulo: t.costoTotal, valor: dinero(p.costo, f.currency)),
            Cifra(rotulo: t.posicion, valor: montosOcultos ? montoOculto : unidades(p.cantidad)),
            Cifra(
              rotulo: t.costoPromedio,
              valor: montosOcultos ? montoOculto : precioUnitario(p.costoPromedio, f.currency),
            ),
            if (p.realizada != 0)
              Cifra(
                rotulo: t.realizada,
                valor: dinero(p.realizada, f.currency, signo: true),
                tono: signo(p.realizada),
              ),
            if (p.dividendos != 0)
              Cifra(rotulo: t.dividendos, valor: dinero(p.dividendos, f.currency)),
          ]),
          const SizedBox(height: ScSpace.m),
          Text(
            f.lastPriceE8 == null
                ? t.sinPrecio
                : '${precioUnitario(f.lastPriceE8, f.currency)} · '
                      '${t.precioDel(context.fechaCorta(f.lastPriceAt))}',
            style: context.type.caption,
          ),
          const SizedBox(height: ScSpace.m),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: <Widget>[
              FilledButton.tonal(
                onPressed: () => unawaited(_formOperacion(context, db, f)),
                child: Text(t.operar),
              ),
              OutlinedButton(
                onPressed: () => unawaited(_formPrecio(context, db, f)),
                child: Text(t.precioManual),
              ),
            ],
          ),
          if (i.operaciones.isNotEmpty)
            _Plegable(
              titulo: '${t.operaciones} (${i.operaciones.length})',
              filas: <Widget>[
                for (final OperacionInversion o in i.operaciones)
                  _FilaBorrable(
                    titulo: '${t.lados[o.side] ?? ''} · ${context.fechaCorta(o.occurredOn)}',
                    valor: o.side == 'buy' || o.side == 'sell'
                        ? '${montosOcultos ? montoOculto : unidades(o.quantityE8)} × ${precioUnitario(o.priceE8, f.currency)}'
                        : precioUnitario(o.priceE8, f.currency),
                    alBorrar: () => db.borrarOperacion(o.id),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Plegable extends StatelessWidget {
  const _Plegable({required this.titulo, required this.filas});

  final String titulo;
  final List<Widget> filas;

  @override
  Widget build(BuildContext context) => ExpansionTile(
    tilePadding: EdgeInsets.zero,
    shape: const Border(),
    title: Text(titulo, style: context.type.label),
    children: filas,
  );
}

class _FilaBorrable extends StatelessWidget {
  const _FilaBorrable({required this.titulo, required this.valor, required this.alBorrar});

  final String titulo;
  final String valor;
  final Future<void> Function() alBorrar;

  @override
  Widget build(BuildContext context) => Row(
    children: <Widget>[
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(titulo, style: context.type.caption),
            Text(valor, style: context.type.label),
          ],
        ),
      ),
      IconButton(
        tooltip: context.tc.comun.eliminar,
        icon: Icon(Icons.close_rounded, size: 18, color: context.sc.text3),
        onPressed: () async {
          if (await confirmar(
                context,
                titulo: context.tc.comun.eliminar,
                mensaje: context.l10n.capBorrarConfirmar(titulo),
              ) &&
              context.mounted) {
            await intentar(context, alBorrar);
          }
        },
      ),
    ],
  );
}

Future<bool> _formInversion(BuildContext context, AppDatabase db, {Inversion? inversion}) {
  final TextosCapital tc = context.tc;
  final TextosCapitalInversiones t = tc.inversiones;
  String nombre = inversion?.name ?? '', simbolo = inversion?.symbol ?? '';
  String tipo = inversion?.kind ?? 'stock', moneda = inversion?.currency ?? 'USD';
  bool enLinea = inversion?.quoteOnline ?? false;
  return mostrarFormulario(
    context,
    titulo: inversion == null ? t.nueva : t.editar,
    listo: () => nombre.trim().isNotEmpty && simbolo.trim().isNotEmpty,
    campos: (BuildContext context, StateSetter cambiar) => <Widget>[
      CampoTexto(
        etiqueta: tc.comun.nombre,
        valor: nombre,
        maximo: 80,
        foco: inversion == null,
        mayusculas: TextCapitalization.words,
        alCambiar: (String v) => cambiar(() => nombre = v),
      ),
      CampoTexto(
        etiqueta: t.simbolo,
        valor: simbolo,
        maximo: 20,
        mayusculas: TextCapitalization.characters,
        formato: <TextInputFormatter>[FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9._-]'))],
        alCambiar: (String v) => cambiar(() => simbolo = v),
      ),
      CampoOpcion<String>(
        etiqueta: tc.movimientos.tipo,
        opciones: t.tipos,
        valor: tipo,
        iconos: _iconoInversion,
        alElegir: (String v) => cambiar(() => tipo = v),
      ),
      CampoMoneda(valor: moneda, alElegir: (String v) => cambiar(() => moneda = v)),
      CampoInterruptor(
        etiqueta: t.cotizacionEnLinea,
        ayuda: t.cotizacionEnLineaSub,
        valor: enLinea,
        alCambiar: (bool v) => cambiar(() => enLinea = v),
      ),
    ],
    alGuardar: () => db.guardarInversion(
      simbolo: simbolo.trim(),
      nombre: nombre,
      tipo: tipo,
      moneda: moneda,
      enLinea: enLinea,
      id: inversion?.id,
    ),
    avisoEliminar: context.l10n.capBorrarConfirmar(inversion?.name ?? ''),
    alEliminar: inversion == null ? null : () => db.borrarInversion(inversion.id),
  );
}

Future<bool> _formOperacion(BuildContext context, AppDatabase db, Inversion f) {
  final TextosCapital tc = context.tc;
  final TextosCapitalInversiones t = tc.inversiones;
  String lado = 'buy', cantidad = '', precio = '', fecha = clave(hoy()), nota = '';
  int? comision;
  bool unidad() => lado == 'buy' || lado == 'sell';
  return mostrarFormulario(
    context,
    titulo: '${t.operar} · ${f.symbol}',
    listo: () => (aE8(precio) ?? 0) > 0 && (!unidad() || (aE8(cantidad) ?? 0) > 0),
    campos: (BuildContext context, StateSetter cambiar) => <Widget>[
      Segmentos<String>(
        opciones: t.lados,
        valor: lado,
        alElegir: (String v) => cambiar(() => lado = v),
      ),
      if (unidad())
        CampoTexto(
          key: const ValueKey<String>('cantidad'),
          etiqueta: t.cantidad,
          valor: cantidad,
          teclado: const TextInputType.numberWithOptions(decimal: true),
          formato: formatoDecimal,
          alCambiar: (String v) => cambiar(() => cantidad = v),
        ),
      CampoTexto(
        key: const ValueKey<String>('precio'),
        etiqueta: '${unidad() ? t.precio : tc.comun.monto} (${f.currency})',
        valor: precio,
        teclado: const TextInputType.numberWithOptions(decimal: true),
        formato: formatoDecimal,
        alCambiar: (String v) => cambiar(() => precio = v),
      ),
      if (unidad())
        CampoDinero(
          etiqueta: t.comision,
          valor: comision,
          moneda: f.currency,
          alCambiar: (int? v) => comision = v,
        ),
      CampoFecha(
        etiqueta: tc.comun.fecha,
        valor: fecha,
        alElegir: (String? v) => cambiar(() => fecha = v ?? fecha),
      ),
      CampoTexto(
        etiqueta: tc.comun.nota,
        valor: nota,
        maximo: 200,
        alCambiar: (String v) => nota = v,
      ),
    ],
    alGuardar: () => db.operarInversion(
      inversion: f.id,
      lado: lado,
      cantidad: unidad() ? cantidad : '0',
      precio: precio,
      comision: unidad() ? comision ?? 0 : 0,
      fecha: fecha,
      nota: nota,
    ),
  );
}

Future<bool> _formPrecio(BuildContext context, AppDatabase db, Inversion f) {
  final TextosCapitalInversiones t = context.tc.inversiones;
  String precio = f.lastPriceE8 == null
      ? ''
      : textoE8(f.lastPriceE8!).replaceAll('.', separadorDecimal);
  return mostrarFormulario(
    context,
    titulo: '${t.precioManual} · ${f.symbol}',
    listo: () => aE8(precio) != null,
    campos: (BuildContext context, StateSetter cambiar) => <Widget>[
      CampoTexto(
        etiqueta: '${t.precio} (${f.currency})',
        valor: precio,
        foco: true,
        teclado: const TextInputType.numberWithOptions(decimal: true),
        formato: formatoDecimal,
        alCambiar: (String v) => cambiar(() => precio = v),
      ),
    ],
    alGuardar: () => db.fijarPrecio(f.id, aE8(precio)!),
  );
}

class _Activo extends ConsumerWidget {
  const _Activo(this.a);

  final ActivoConRenta a;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextosCapitalActivos t = context.tc.activos;
    final AppDatabase db = ref.read(appDatabaseProvider);
    final Activo f = a.fila;
    return TarjetaBase(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
      onTap: () => unawaited(_formActivo(context, db, activo: f)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              InsigniaIcono(icono: _iconoActivo(f.kind)),
              const SizedBox(width: ScSpace.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(f.name, style: context.type.label.copyWith(fontSize: 15)),
                    Text(
                      <String>[t.tipos[f.kind] ?? '', if (f.rented) t.enArriendo].join(' · '),
                      style: context.type.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: ScSpace.l),
          Cifra(rotulo: t.valor, valor: dinero(f.valueMinor, f.currency), grande: true),
          const SizedBox(height: ScSpace.l),
          RejillaCifras(<Widget>[
            Cifra(
              rotulo: t.ingresos12,
              valor: dinero(a.ingresos, f.currency),
              tono: context.sc.success,
            ),
            Cifra(rotulo: t.egresos12, valor: dinero(a.egresos, f.currency)),
            if (a.rentabilidadBp != null)
              Cifra(rotulo: t.rentabilidad, valor: porcentaje(a.rentabilidadBp!)),
          ]),
          const SizedBox(height: ScSpace.m),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton.tonal(
              onPressed: () => unawaited(_formRegistro(context, db, f)),
              child: Text(t.registrar),
            ),
          ),
          if (a.registros.isNotEmpty)
            _Plegable(
              titulo: '${context.tc.movimientos.titulo} (${a.registros.length})',
              filas: <Widget>[
                for (final RegistroActivo r in a.registros)
                  _FilaBorrable(
                    titulo: '${t.registros[r.kind] ?? ''} · ${context.fechaCorta(r.occurredOn)}',
                    valor: dinero(
                      r.kind == 'income' ? r.amountMinor : -r.amountMinor,
                      f.currency,
                      signo: true,
                    ),
                    alBorrar: () => db.borrarRegistroActivo(r.id),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

Future<bool> _formActivo(BuildContext context, AppDatabase db, {Activo? activo}) {
  final TextosCapital tc = context.tc;
  final TextosCapitalActivos t = tc.activos;
  String nombre = activo?.name ?? '', tipo = activo?.kind ?? 'property';
  String moneda = activo?.currency ?? monedaPrincipal, notas = activo?.notes ?? '';
  int? valor = activo?.valueMinor;
  String? adquirido = activo?.acquiredOn;
  bool arriendo = activo?.rented ?? false;
  return mostrarFormulario(
    context,
    titulo: activo == null ? t.nuevo : t.editar,
    listo: () => nombre.trim().isNotEmpty && valor != null,
    campos: (BuildContext context, StateSetter cambiar) => <Widget>[
      CampoTexto(
        etiqueta: tc.comun.nombre,
        valor: nombre,
        maximo: 80,
        foco: activo == null,
        alCambiar: (String v) => cambiar(() => nombre = v),
      ),
      CampoOpcion<String>(
        etiqueta: tc.movimientos.tipo,
        opciones: t.tipos,
        valor: tipo,
        iconos: _iconoActivo,
        alElegir: (String v) => cambiar(() => tipo = v),
      ),
      CampoMoneda(valor: moneda, alElegir: (String v) => cambiar(() => moneda = v)),
      CampoDinero(
        etiqueta: t.valor,
        valor: valor,
        moneda: moneda,
        alCambiar: (int? v) => cambiar(() => valor = v),
      ),
      CampoFecha(
        etiqueta: t.adquirido,
        valor: adquirido,
        opcional: true,
        alElegir: (String? v) => cambiar(() => adquirido = v),
      ),
      CampoInterruptor(
        etiqueta: t.enArriendo,
        valor: arriendo,
        alCambiar: (bool v) => cambiar(() => arriendo = v),
      ),
      CampoTexto(
        etiqueta: tc.comun.notas,
        valor: notas,
        maximo: 1000,
        lineas: 4,
        alCambiar: (String v) => notas = v,
      ),
    ],
    alGuardar: () => db.guardarActivo(
      nombre: nombre,
      tipo: tipo,
      valor: valor!,
      moneda: moneda,
      enArriendo: arriendo,
      adquirido: adquirido,
      notas: notas,
      id: activo?.id,
    ),
    avisoEliminar: context.l10n.capBorrarConfirmar(activo?.name ?? ''),
    alEliminar: activo == null ? null : () => db.borrarActivo(activo.id),
  );
}

Future<bool> _formRegistro(BuildContext context, AppDatabase db, Activo f) {
  final TextosCapital tc = context.tc;
  String tipo = 'income', fecha = clave(hoy()), nota = '';
  int? monto;
  return mostrarFormulario(
    context,
    titulo: tc.activos.registrar,
    listo: () => (monto ?? 0) > 0,
    campos: (BuildContext context, StateSetter cambiar) => <Widget>[
      CampoOpcion<String>(
        etiqueta: tc.movimientos.tipo,
        opciones: tc.activos.registros,
        valor: tipo,
        alElegir: (String v) => cambiar(() => tipo = v),
      ),
      CampoDinero(
        etiqueta: tc.comun.monto,
        valor: monto,
        moneda: f.currency,
        foco: true,
        alCambiar: (int? v) => cambiar(() => monto = v),
      ),
      CampoFecha(
        etiqueta: tc.comun.fecha,
        valor: fecha,
        alElegir: (String? v) => cambiar(() => fecha = v ?? fecha),
      ),
      CampoTexto(
        etiqueta: tc.comun.nota,
        valor: nota,
        maximo: 200,
        alCambiar: (String v) => nota = v,
      ),
    ],
    alGuardar: () => db.registrarEnActivo(f.id, tipo, monto!, fecha, nota: nota),
  );
}
