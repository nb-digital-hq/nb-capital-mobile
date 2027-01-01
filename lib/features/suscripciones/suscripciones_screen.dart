import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import '../../core/datos.dart';
import '../../core/dominio/categorias.dart';
import '../../core/dominio/cuentas.dart';
import '../../core/dominio/dinero.dart';
import '../../core/dominio/fechas.dart';
import '../../core/dominio/mercado.dart';
import '../../core/dominio/suscripciones.dart';
import '../../core/l10n/l10n.dart';
import '../../shared/capital/escaner.dart';
import '../../shared/capital/fechas_texto.dart';
import '../../shared/capital/formulario.dart';
import '../../shared/capital/iconos.dart';
import '../../shared/capital/piezas.dart';
import '../../shared/theme/sc_colors.dart';
import '../../shared/theme/sc_tokens.dart';
import '../../shared/widgets/extremos.dart';
import '../../shared/widgets/section_head.dart';
import '../../shared/widgets/tarjeta_base.dart';
import '../../shared/widgets/top_bar.dart';

/// El radar de lo que se cobra solo y el comparador del mercado.
class SuscripcionesScreen extends ConsumerStatefulWidget {
  const SuscripcionesScreen({super.key});

  @override
  ConsumerState<SuscripcionesScreen> createState() => _SuscripcionesScreenState();
}

class _SuscripcionesScreenState extends ConsumerState<SuscripcionesScreen> {
  String? _vista;
  String _buscar = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _vista ??= GoRouterState.of(context).uri.queryParameters['vista'] ?? 'radar';
  }

  @override
  Widget build(BuildContext context) {
    final TextosCapital tc = context.tc;
    final AppDatabase db = ref.read(appDatabaseProvider);
    // A mano para los formularios.
    ref
      ..watch(cuentasProvider)
      ..watch(categoriasProvider);
    final bool mercado = _vista == 'mercado';
    void nuevo() => unawaited(mercado ? _formPrecio(context, db) : _formSuscripcion(context, ref));
    return PantallaModulo(
      titulo: tc.suscripciones.titulo,
      clave: 'suscripciones-$_vista',
      accion: TopBarAction(
        icon: Icons.add_rounded,
        tooltip: mercado ? tc.mercado.nuevoPrecio : tc.suscripciones.nueva,
        onPressed: nuevo,
      ),
      pestanas: Segmentos<String>(
        opciones: <String, String>{
          'radar': context.l10n.capRadar,
          'mercado': context.l10n.capMercado,
        },
        valor: _vista!,
        alElegir: (String v) => setState(() => _vista = v),
      ),
      children: mercado
          ? <Widget>[
              Leido<List<ProductoConPrecios>>(
                productosProvider,
                builder: (BuildContext context, List<ProductoConPrecios> todos) {
                  if (todos.isEmpty) {
                    return Vacio(
                      icono: Icons.shopping_basket_outlined,
                      texto: tc.mercado.vacio,
                      accion: tc.mercado.nuevoPrecio,
                      alTocar: nuevo,
                    );
                  }
                  final String q = _buscar.trim().toLowerCase();
                  return Column(
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
                        child: CampoTexto(
                          etiqueta: tc.mercado.buscar,
                          valor: _buscar,
                          icono: Icons.search_rounded,
                          alCambiar: (String v) => setState(() => _buscar = v),
                        ),
                      ),
                      for (final ProductoConPrecios p in todos)
                        if ('${p.fila.name} ${p.fila.brand ?? ''} ${p.fila.barcode ?? ''}'
                            .toLowerCase()
                            .contains(q))
                          _Producto(p),
                    ],
                  );
                },
              ),
            ]
          : <Widget>[
              Leido<List<SuscripcionConCosto>>(
                suscripcionesProvider,
                builder: (BuildContext context, List<SuscripcionConCosto> v) =>
                    _radar(context, v, nuevo),
              ),
              const _Candidatas(),
            ],
    );
  }

  Widget _radar(BuildContext context, List<SuscripcionConCosto> v, VoidCallback nuevo) {
    final TextosCapital tc = context.tc;
    if (v.isEmpty) {
      return Vacio(
        icono: Icons.repeat_rounded,
        texto: tc.suscripciones.vacio,
        accion: tc.suscripciones.nueva,
        alTocar: nuevo,
      );
    }
    final Iterable<SuscripcionConCosto> activas = v.where((SuscripcionConCosto s) => !s.cancelada);
    final Set<String> sinTasa = <String>{
      for (final SuscripcionConCosto s in activas)
        if (s.anualBase == null) s.fila.currency,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        TarjetaBase(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Cifra(
                rotulo: tc.suscripciones.totalAnual,
                valor: dinero(
                  activas.fold<int>(0, (int s, SuscripcionConCosto x) => s + (x.anualBase ?? 0)),
                  monedaPrincipal,
                ),
                grande: true,
              ),
              if (sinTasa.isNotEmpty)
                Nota(
                  tc.comun.sinTasa(sinTasa.join(', ')),
                  margen: const EdgeInsets.only(top: ScSpace.m),
                ),
            ],
          ),
        ),
        TarjetaFilas(
          filas: <Widget>[
            for (final SuscripcionConCosto s in v)
              FilaDinero(
                icono: Icons.repeat_rounded,
                titulo: s.fila.name,
                detalle: s.cancelada
                    ? tc.suscripciones.cancelada
                    : s.fila.trialEndsOn != null && s.fila.trialEndsOn!.compareTo(clave(hoy())) >= 0
                    ? '${tc.suscripciones.prueba} · ${context.cuando(s.fila.trialEndsOn!)}'
                    : '${tc.suscripciones.proximoCobro}: ${context.cuando(s.fila.nextChargeOn)}',
                cifra: dinero(s.fila.amountMinor, s.fila.currency),
                detalleCifra: tc.suscripciones.ciclos[s.fila.cycle],
                tono: s.cancelada ? context.sc.text3 : null,
                alTocar: () => unawaited(_verSuscripcion(context, s)),
              ),
          ],
        ),
      ],
    );
  }

  Future<void> _verSuscripcion(BuildContext context, SuscripcionConCosto s) async {
    final TextosCapitalSuscripciones t = context.tc.suscripciones;
    final AppDatabase db = ref.read(appDatabaseProvider);
    final (String,)? v = await elegirDe<String>(
      context,
      titulo: '${s.fila.name} · ${t.alAno}: ${dinero(s.anual, s.fila.currency)}',
      valor: null,
      iconos: (String x) => switch (x) {
        'cobrar' => Icons.check_circle_outline_rounded,
        'editar' => Icons.edit_outlined,
        _ => s.cancelada ? Icons.play_arrow_rounded : Icons.block_rounded,
      },
      opciones: <String, String>{
        if (!s.cancelada && s.fila.accountId != null) 'cobrar': t.cobrar,
        'editar': context.tc.comun.editar,
        'cancelar': s.cancelada ? t.reactivar : t.cancelar,
      },
    );
    if (v == null || !context.mounted) return;
    switch (v.$1) {
      case 'cobrar':
        if (await intentar(context, () => db.cobrarSuscripcion(s.fila.id)) && context.mounted) {
          avisar(context, context.l10n.capGuardado);
        }
      case 'editar':
        await _formSuscripcion(context, ref, suscripcion: s.fila);
      default:
        await intentar(context, () => db.cancelarSuscripcion(s.fila.id, !s.cancelada));
    }
  }
}

class _Candidatas extends ConsumerWidget {
  const _Candidatas();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextosCapitalSuscripciones t = context.tc.suscripciones;
    final List<Candidata> v = ref.watch(candidatasProvider).value ?? const <Candidata>[];
    if (v.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SectionHead(title: t.detectadas, subtitle: t.detectadasSub),
        TarjetaFilas(
          filas: <Widget>[
            for (final Candidata c in v)
              FilaDinero(
                icono: Icons.radar_rounded,
                titulo: c.comercio,
                detalle: '${t.veces(c.veces)} · ${t.agregar}',
                cifra: dinero(c.monto, c.moneda),
                alTocar: () => unawaited(_formSuscripcion(context, ref, candidata: c)),
              ),
          ],
        ),
      ],
    );
  }
}

Future<bool> _formSuscripcion(
  BuildContext context,
  WidgetRef ref, {
  Suscripcion? suscripcion,
  Candidata? candidata,
}) {
  final AppDatabase db = ref.read(appDatabaseProvider);
  final TextosCapital tc = context.tc;
  final TextosCapitalSuscripciones t = tc.suscripciones;
  final Suscripcion? s = suscripcion;
  String nombre = s?.name ?? candidata?.comercio ?? '';
  String moneda = s?.currency ?? candidata?.moneda ?? monedaPrincipal;
  String ciclo = s?.cycle ?? 'monthly';
  String cobro = s?.nextChargeOn ?? candidata?.proximo ?? clave(hoy());
  String? prueba = s?.trialEndsOn;
  int? monto = s?.amountMinor ?? candidata?.monto, avisar = s?.remindDaysBefore ?? 2;
  final Map<int?, String> cuentas = <int?, String>{
    null: tc.comun.ninguna,
    for (final CuentaConSaldo c in ref.read(cuentasProvider).value ?? const <CuentaConSaldo>[])
      if (!c.fila.archived || c.fila.id == s?.accountId) c.fila.id: c.fila.name,
  };
  final List<Categoria> cats = <Categoria>[
    for (final CategoriaConUso c in ref.read(categoriasProvider).value ?? const <CategoriaConUso>[])
      if (c.fila.kind == 'expense' && (!c.fila.archived || c.fila.id == s?.categoryId)) c.fila,
  ];
  int? cuenta = s?.accountId ?? candidata?.cuenta;
  if (!cuentas.containsKey(cuenta)) cuenta = null;
  int? categoria = s == null
      ? cats.where((Categoria c) => c.systemKey == 'subscriptions').firstOrNull?.id
      : s.categoryId;
  return mostrarFormulario(
    context,
    titulo: s == null ? t.nueva : t.editar,
    listo: () => nombre.trim().isNotEmpty && (monto ?? 0) > 0,
    campos: (BuildContext context, StateSetter cambiar) => <Widget>[
      CampoTexto(
        etiqueta: tc.comun.nombre,
        valor: nombre,
        maximo: 60,
        foco: s == null && candidata == null,
        mayusculas: TextCapitalization.words,
        alCambiar: (String v) => cambiar(() => nombre = v),
      ),
      CampoDinero(
        etiqueta: tc.comun.monto,
        valor: monto,
        moneda: moneda,
        alCambiar: (int? v) => cambiar(() => monto = v),
      ),
      EnLinea(
        CampoMoneda(valor: moneda, alElegir: (String v) => cambiar(() => moneda = v)),
        CampoOpcion<String>(
          etiqueta: context.l10n.capCadaCuanto,
          opciones: t.ciclos,
          valor: ciclo,
          alElegir: (String v) => cambiar(() => ciclo = v),
        ),
      ),
      CampoFecha(
        etiqueta: t.proximoCobro,
        valor: cobro,
        alElegir: (String? v) => cambiar(() => cobro = v ?? cobro),
      ),
      CampoFecha(
        etiqueta: t.finPrueba,
        valor: prueba,
        opcional: true,
        alElegir: (String? v) => cambiar(() => prueba = v),
      ),
      CampoOpcion<int?>(
        etiqueta: tc.comun.cuenta,
        opciones: cuentas,
        valor: cuenta,
        alElegir: (int? v) => cambiar(() => cuenta = v),
      ),
      CampoOpcion<int?>(
        etiqueta: tc.comun.categoria,
        opciones: <int?, String>{
          null: tc.comun.ninguna,
          for (final Categoria c in cats) c.id: c.name,
        },
        iconos: (int? id) => iconoDe(cats.where((Categoria c) => c.id == id).firstOrNull?.icon),
        valor: categoria,
        alElegir: (int? v) => cambiar(() => categoria = v),
      ),
      CampoNumero(etiqueta: t.avisar, valor: avisar, cifras: 2, alCambiar: (int? v) => avisar = v),
    ],
    alGuardar: () => db.guardarSuscripcion(
      nombre: nombre,
      monto: monto!,
      moneda: moneda,
      ciclo: ciclo,
      proximoCobro: cobro,
      avisarDiasAntes: avisar ?? 0,
      finPrueba: prueba,
      cuenta: cuenta,
      categoria: categoria,
      id: s?.id,
    ),
    avisoEliminar: context.l10n.capBorrarConfirmar(s?.name ?? ''),
    alEliminar: s == null ? null : () => db.borrarSuscripcion(s.id),
  );
}

class _Producto extends ConsumerWidget {
  const _Producto(this.p);

  final ProductoConPrecios p;

  /// Por 100 g o ml, que es como se compara en la tienda; por unidad en lo demás.
  static String _unitario(BuildContext context, Precio x, String unidad) {
    final TextosCapitalMercado t = context.tc.mercado;
    final double uno = porUnidad(x);
    return unidad == 'unit'
        ? t.porUnidad(dinero(uno.round(), x.currency), t.unidadCorta[unidad]!)
        : t.porCien(dinero((uno * 100).round(), x.currency), t.unidadCorta[unidad]!);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ScColors c = context.sc;
    final TextosCapital tc = context.tc;
    final TextosCapitalMercado t = tc.mercado;
    final AppDatabase db = ref.read(appDatabaseProvider);
    final Producto f = p.fila;
    final Precio? mejor = p.mejor;
    final int? cambio = p.variacionBp;
    return TarjetaBase(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(f.name, style: context.text.titleMedium),
                    if (f.brand != null) Text(f.brand!, style: context.type.caption),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => unawaited(_formPrecio(context, db, producto: f)),
                child: Text(t.nuevoPrecio),
              ),
            ],
          ),
          if (mejor != null) ...<Widget>[
            const SizedBox(height: ScSpace.s),
            Text(t.mejor, style: context.type.caption),
            const SizedBox(height: 4),
            Text(
              '${mejor.store} · ${_unitario(context, mejor, f.unit)}',
              style: context.type.label.copyWith(color: c.success),
            ),
            for (final Precio x in p.porTienda.skip(1).take(4))
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Extremos(
                  texto: x.store,
                  cifra: _unitario(context, x, f.unit),
                  estilo: context.type.body,
                  estiloCifra: context.type.caption,
                ),
              ),
          ],
          if (cambio != null && cambio != 0)
            Padding(
              padding: const EdgeInsets.only(top: ScSpace.m),
              child: Text(
                t.variacion('${cambio > 0 ? '+' : ''}${porcentaje(cambio, maximo: 1)}'),
                style: context.type.caption.copyWith(color: cambio > 0 ? c.warning : c.success),
              ),
            ),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            shape: const Border(),
            title: Text('${t.historial} (${p.historial.length})', style: context.type.label),
            children: <Widget>[
              for (final Precio x in p.historial.take(20))
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        '${context.fechaCorta(x.observedOn)} · ${x.store}',
                        style: context.type.body,
                      ),
                    ),
                    Text(dinero(x.priceMinor, x.currency), style: context.type.label),
                    IconButton(
                      tooltip: tc.comun.eliminar,
                      icon: Icon(Icons.close_rounded, size: 18, color: c.text3),
                      onPressed: () => unawaited(intentar(context, () => db.borrarPrecio(x.id))),
                    ),
                  ],
                ),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: c.danger),
                onPressed: () async {
                  if (await confirmar(
                        context,
                        titulo: tc.comun.eliminar,
                        mensaje: context.l10n.capBorrarConfirmar(f.name),
                      ) &&
                      context.mounted) {
                    await intentar(context, () => db.borrarProducto(f.id));
                  }
                },
                child: Text(tc.comun.eliminar),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Future<bool> _formPrecio(BuildContext context, AppDatabase db, {Producto? producto}) {
  final TextosCapital tc = context.tc;
  final TextosCapitalMercado t = tc.mercado;
  String nombre = '', marca = '', codigo = '', tienda = '', cantidad = '';
  String unidad = producto?.unit ?? 'g', fecha = clave(hoy());
  Producto? elegido = producto;
  int? precio;
  double numero() => double.tryParse(cantidad.replaceAll(',', '.')) ?? 0;
  return mostrarFormulario(
    context,
    titulo: producto == null ? t.nuevoPrecio : '${t.nuevoPrecio} · ${producto.name}',
    listo: () =>
        (elegido != null || nombre.trim().isNotEmpty) &&
        tienda.trim().isNotEmpty &&
        (precio ?? 0) > 0 &&
        numero() > 0,
    campos: (BuildContext context, StateSetter cambiar) => <Widget>[
      if (producto == null)
        OutlinedButton.icon(
          onPressed: () async {
            final String? leido = await escanearCodigo(context, soloQr: false);
            if (leido == null) return;
            final Producto? ya = (await db.productos())
                .where((ProductoConPrecios p) => p.fila.barcode == leido)
                .firstOrNull
                ?.fila;
            if (!context.mounted) return;
            cambiar(() {
              codigo = leido.substring(0, math.min(leido.length, 40));
              elegido = ya;
              if (ya != null) unidad = ya.unit;
            });
          },
          icon: const Icon(Icons.qr_code_scanner_rounded, size: 20),
          label: Text(codigo.isEmpty ? t.codigo : '${t.codigo}: $codigo'),
        ),
      if (elegido != null && producto == null)
        Text(elegido!.name, style: context.text.titleMedium)
      else if (producto == null) ...<Widget>[
        CampoTexto(
          etiqueta: t.producto,
          valor: nombre,
          maximo: 80,
          foco: true,
          alCambiar: (String v) => cambiar(() => nombre = v),
        ),
        CampoTexto(
          etiqueta: t.marca,
          valor: marca,
          maximo: 60,
          mayusculas: TextCapitalization.words,
          alCambiar: (String v) => marca = v,
        ),
        Segmentos<String>(
          opciones: t.unidades,
          valor: unidad,
          alElegir: (String v) => cambiar(() => unidad = v),
        ),
      ],
      CampoTexto(
        etiqueta: t.tienda,
        valor: tienda,
        maximo: 60,
        mayusculas: TextCapitalization.words,
        alCambiar: (String v) => cambiar(() => tienda = v),
      ),
      CampoDinero(
        etiqueta: tc.deseos.precio,
        valor: precio,
        moneda: monedaPrincipal,
        alCambiar: (int? v) => cambiar(() => precio = v),
      ),
      CampoTexto(
        etiqueta: '${t.cantidad} (${t.unidadCorta[unidad]})',
        valor: cantidad,
        teclado: const TextInputType.numberWithOptions(decimal: true),
        formato: <TextInputFormatter>[
          FilteringTextInputFormatter.allow(RegExp(r'^\d{0,6}([.,]\d{0,3})?')),
        ],
        alCambiar: (String v) => cambiar(() => cantidad = v),
      ),
      CampoFecha(
        etiqueta: tc.comun.fecha,
        valor: fecha,
        alElegir: (String? v) => cambiar(() => fecha = v ?? fecha),
      ),
    ],
    alGuardar: () => db.registrarPrecio(
      producto: elegido?.id,
      nombre: nombre,
      marca: marca,
      unidad: unidad,
      codigo: codigo,
      tienda: tienda,
      precio: precio!,
      moneda: monedaPrincipal,
      cantidad: numero(),
      fecha: fecha,
    ),
  );
}
