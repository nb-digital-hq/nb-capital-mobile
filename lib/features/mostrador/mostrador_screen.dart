import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import '../../core/datos.dart';
import '../../core/dominio/cuentas.dart';
import '../../core/dominio/dinero.dart';
import '../../core/dominio/mostrador.dart';
import '../../core/l10n/l10n.dart';
import '../../shared/capital/formulario.dart';
import '../../shared/capital/iconos.dart';
import '../../shared/capital/imagen_pequena.dart';
import '../../shared/capital/piezas.dart';
import '../../shared/theme/sc_colors.dart';
import '../../shared/theme/sc_estilo.dart';
import '../../shared/theme/sc_tokens.dart';
import '../../shared/widgets/crece.dart';
import '../../shared/widgets/sheet.dart';
import '../../shared/widgets/tarjeta_base.dart';
import 'caja_dia.dart';
import 'cobrar.dart';
import 'venta_en_curso.dart';
import 'ventas.dart';

/// El Mostrador, para quien vende: vender, los artículos, las ventas y la caja del día.
class MostradorScreen extends ConsumerStatefulWidget {
  const MostradorScreen({super.key});

  @override
  ConsumerState<MostradorScreen> createState() => _MostradorScreenState();
}

class _MostradorScreenState extends ConsumerState<MostradorScreen> {
  static String _ultima = 'vender';
  String? _vista;
  String _busqueda = '';
  bool _archivados = false;

  AppDatabase get _db => ref.read(appDatabaseProvider);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final String? pedida = GoRouterState.of(context).uri.queryParameters['vista'];
    _vista ??= context.tx.mostrador.pestanas.containsKey(pedida) ? pedida : _ultima;
  }

  @override
  Widget build(BuildContext context) {
    final TextosExperienciasMostrador t = context.tx.mostrador;
    final Negocio? negocio = ref.watch(negocioProvider).value;
    final bool vendiendo = _vista == 'vender';
    return Column(
      children: <Widget>[
        Expanded(
          child: PantallaModulo(
            titulo: negocio?.nombre ?? t.titulo,
            clave: 'mostrador-$_vista',
            accion: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                IconButton(
                  tooltip: t.negocio,
                  onPressed: () => unawaited(_formNegocio(negocio)),
                  icon: const Icon(Icons.storefront_outlined),
                ),
                if (_vista == 'articulos')
                  IconButton(
                    tooltip: t.nuevo,
                    onPressed: () => unawaited(_formArticulo(null)),
                    icon: const Icon(Icons.add_rounded),
                  ),
              ],
            ),
            pestanas: Segmentos<String>(
              opciones: t.pestanas,
              valor: _vista!,
              alElegir: (String v) => setState(() => _vista = _ultima = v),
            ),
            children: <Widget>[
              if (_vista == 'ventas')
                const VentasDelPeriodo()
              else if (_vista == 'caja')
                const CajaDelDia()
              else
                Leido<List<Articulo>>(
                  articulosProvider,
                  builder: (BuildContext context, List<Articulo> v) =>
                      vendiendo ? _catalogo(context, v) : _articulos(context, v),
                ),
              Nota(t.aviso),
            ],
          ),
        ),
        if (vendiendo) const _Barra(),
      ],
    );
  }

  Widget _vacio(BuildContext context) {
    final TextosExperienciasMostrador t = context.tx.mostrador;
    return Vacio(
      icono: Icons.storefront_outlined,
      texto: '${t.vacio}.\n${t.vacioDetalle}',
      accion: t.nuevo,
      alTocar: () => unawaited(_formArticulo(null)),
    );
  }

  // ── Vender ──────────────────────────────────────────────────────────────────────────────

  Widget _catalogo(BuildContext context, List<Articulo> todos) {
    final TextosExperienciasMostrador t = context.tx.mostrador;
    final List<Articulo> enVenta = todos.where((Articulo a) => !a.archivado).toList();
    final String buscado = _llano(_busqueda);
    final List<Articulo> v = enVenta
        .where((Articulo a) => _llano(a.nombre).contains(buscado))
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(ScSpace.gutter, ScSpace.xs, ScSpace.gutter, ScSpace.m),
          child: Row(
            children: <Widget>[
              // Con pocos artículos se ven todos: buscar solo estorbaría.
              if (enVenta.length > 6) ...<Widget>[
                Expanded(
                  child: TextField(
                    onChanged: (String x) => setState(() => _busqueda = x),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: t.buscar,
                      prefixIcon: const Icon(Icons.search_rounded),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: ScSpace.s),
              ],
              if (enVenta.length > 6 && MediaQuery.textScalerOf(context).scale(1) > 1.4)
                // Con la letra grande no caben los dos: el botón queda en su icono.
                IconButton.outlined(
                  tooltip: t.suelto,
                  onPressed: () => unawaited(_suelto()),
                  icon: const Icon(Icons.add_rounded),
                )
              else
                Flexible(
                  child: OutlinedButton.icon(
                    onPressed: () => unawaited(_suelto()),
                    icon: const Icon(Icons.add_rounded, size: 20),
                    label: Text(t.suelto),
                  ),
                ),
            ],
          ),
        ),
        if (enVenta.isEmpty)
          _vacio(context)
        else if (v.isEmpty)
          Nota(t.nadaEncontrado)
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ScSpace.gutter),
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints b) {
                final double minimo = MediaQuery.textScalerOf(context).scale(148);
                final int columnas = (b.maxWidth / minimo).floor().clamp(1, 6);
                return Column(
                  children: <Widget>[
                    for (int i = 0; i < v.length; i += columnas)
                      Padding(
                        padding: const EdgeInsets.only(bottom: ScSpace.cardGap),
                        child: IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              for (int j = i; j < i + columnas; j++) ...<Widget>[
                                if (j > i) const SizedBox(width: ScSpace.cardGap),
                                Expanded(
                                  child: j < v.length ? _Cuadro(v[j]) : const SizedBox.shrink(),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
      ],
    );
  }

  Future<void> _suelto() async {
    final TextosExperienciasMostrador t = context.tx.mostrador;
    final String moneda = await _db.monedaDelNegocio();
    if (!mounted) return;
    String nombre = '';
    int? precio;
    await mostrarFormulario(
      context,
      titulo: t.suelto,
      listo: () => nombre.trim().isNotEmpty && (precio ?? 0) > 0,
      textoGuardar: t.agregar,
      campos: (BuildContext context, StateSetter cambiar) => <Widget>[
        CampoTexto(
          etiqueta: t.sueltoNombre,
          valor: nombre,
          foco: true,
          maximo: 60,
          alCambiar: (String v) => cambiar(() => nombre = v),
        ),
        CampoDinero(
          etiqueta: t.precio,
          valor: precio,
          moneda: moneda,
          alCambiar: (int? v) => cambiar(() => precio = v),
        ),
      ],
      alGuardar: () async => ref.read(ventaEnCursoProvider.notifier).suelto(nombre.trim(), precio!),
    );
  }

  // ── Artículos ───────────────────────────────────────────────────────────────────────────

  Widget _articulos(BuildContext context, List<Articulo> todos) {
    final TextosExperienciasMostrador t = context.tx.mostrador;
    final ScColors c = context.sc;
    final List<Articulo> v = todos.where((Articulo a) => _archivados || !a.archivado).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (v.isEmpty)
          _vacio(context)
        else
          TarjetaFilas(
            filas: <Widget>[
              for (final Articulo a in v)
                InkWell(
                  onTap: () => unawaited(_formArticulo(a)),
                  child: Opacity(
                    opacity: a.archivado ? 0.6 : 1,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(ScSpace.l, 11, ScSpace.xs, 11),
                      child: Row(
                        children: <Widget>[
                          MuestraArticulo(foto: a.foto, icono: iconoDe(a.icono), lado: 56),
                          const SizedBox(width: ScSpace.m),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(a.nombre, style: context.type.label.copyWith(fontSize: 14.5)),
                                const SizedBox(height: 2),
                                Text(
                                  <String>[
                                    dinero(a.precio, a.moneda, siempre: true),
                                    if (a.costo case final int x)
                                      t.deja(dinero(a.precio - x, a.moneda)),
                                  ].join(' · '),
                                  style: context.type.caption.copyWith(color: c.text),
                                ),
                                if (a.conExistencias)
                                  Text(
                                    a.existencias <= 0
                                        ? t.agotado
                                        : a.quedaPoco
                                        ? '${t.quedan(a.existencias)} · ${t.porAcabarse}'
                                        : t.quedan(a.existencias),
                                    style: context.type.caption.copyWith(
                                      color: a.quedaPoco ? c.warning : null,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: '${context.tc.comun.acciones}: ${a.nombre}',
                            onPressed: () => unawaited(_acciones(a)),
                            icon: const Icon(Icons.more_vert_rounded),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        if (todos.any((Articulo a) => a.archivado))
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: CampoInterruptor(
              etiqueta: t.archivados,
              valor: _archivados,
              alCambiar: (bool x) => setState(() => _archivados = x),
            ),
          ),
      ],
    );
  }

  Future<void> _acciones(Articulo a) async {
    final TextosExperienciasMostrador t = context.tx.mostrador;
    final String? que = await mostrarHojaMenu<String>(
      context,
      builder: (BuildContext hoja) => Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (final (String id, IconData icono, String texto) in <(String, IconData, String)>[
            ('editar', Icons.edit_outlined, hoja.tc.comun.editar),
            if (a.conExistencias) ('entrada', Icons.add_box_outlined, t.entrada),
            if (a.archivado)
              ('archivar', Icons.undo_rounded, t.desarchivar)
            else
              ('archivar', Icons.archive_outlined, t.archivar),
          ])
            ListTile(
              leading: Icon(icono),
              title: Text(texto),
              onTap: () => Navigator.of(hoja).pop(id),
            ),
          const SizedBox(height: ScSpace.s),
        ],
      ),
    );
    if (!mounted) return;
    switch (que) {
      case 'editar':
        await _formArticulo(a);
      case 'entrada':
        await _formEntrada(a);
      case 'archivar':
        await intentar(context, () => _db.archivarArticulo(a.id, !a.archivado));
    }
  }

  Future<void> _formArticulo(Articulo? a) async {
    final TextosExperienciasMostrador t = context.tx.mostrador;
    final String moneda = a?.moneda ?? await _db.monedaDelNegocio();
    if (!mounted) return;
    String nombre = a?.nombre ?? '', icono = a?.icono ?? 'etiqueta';
    String? foto = a?.foto;
    int? precio = a?.precio, costo = a?.costo, avisar = a?.avisarEn ?? 3, hay;
    bool contar = a?.conExistencias ?? false;
    await mostrarFormulario(
      context,
      titulo: a == null ? t.nuevo : t.editar,
      listo: () => nombre.trim().isNotEmpty && (precio ?? 0) > 0,
      campos: (BuildContext context, StateSetter cambiar) => <Widget>[
        CampoTexto(
          etiqueta: t.nombre,
          valor: nombre,
          foco: a == null,
          maximo: 60,
          alCambiar: (String v) => cambiar(() => nombre = v),
        ),
        CampoDinero(
          etiqueta: t.precio,
          valor: precio,
          moneda: moneda,
          alCambiar: (int? v) => cambiar(() => precio = v),
        ),
        CampoDinero(
          etiqueta: t.costo,
          valor: costo,
          moneda: moneda,
          ayuda: t.costoAyuda,
          alCambiar: (int? v) => costo = v,
        ),
        CampoFoto(
          etiqueta: t.foto,
          valor: foto,
          icono: iconoDe(icono),
          alCambiar: (String? v) => cambiar(() => foto = v),
        ),
        if (foto == null)
          CampoIcono(valor: icono, alElegir: (String v) => cambiar(() => icono = v)),
        CampoInterruptor(
          etiqueta: t.contar,
          valor: contar,
          alCambiar: (bool v) => cambiar(() => contar = v),
        ),
        if (contar) ...<Widget>[
          if (a == null)
            CampoNumero(etiqueta: t.hay, valor: hay, cifras: 6, alCambiar: (int? v) => hay = v),
          CampoNumero(
            etiqueta: t.avisar,
            valor: avisar,
            cifras: 6,
            alCambiar: (int? v) => avisar = v,
          ),
        ],
      ],
      alGuardar: () => _db.guardarArticulo(
        Articulo(
          id: a?.id ?? 0,
          nombre: nombre.trim(),
          precio: precio!,
          costo: costo,
          moneda: moneda,
          conExistencias: contar,
          avisarEn: avisar ?? 0,
          foto: foto,
          icono: icono,
          archivado: a?.archivado ?? false,
        ),
        iniciales: contar ? hay ?? 0 : 0,
      ),
    );
  }

  Future<void> _formEntrada(Articulo a) async {
    final TextosExperienciasMostrador t = context.tx.mostrador;
    int? cantidad, costo = a.costo;
    bool perdida = false;
    String nota = '';
    await mostrarFormulario(
      context,
      titulo: '${t.entrada} · ${a.nombre}',
      listo: () => (cantidad ?? 0) > 0,
      campos: (BuildContext context, StateSetter cambiar) => <Widget>[
        // El teclado de números del teléfono no trae el signo menos: se elige aparte.
        Segmentos<bool>(
          opciones: <bool, String>{false: t.entrada, true: context.l10n.capSePerdio},
          valor: perdida,
          alElegir: (bool v) => cambiar(() => perdida = v),
        ),
        CampoNumero(
          etiqueta: perdida ? context.l10n.capCuantosSePerdieron : t.entradaCantidad,
          valor: cantidad,
          cifras: 6,
          alCambiar: (int? v) => cambiar(() => cantidad = v),
        ),
        if (!perdida)
          CampoDinero(
            etiqueta: t.entradaCosto,
            valor: costo,
            moneda: a.moneda,
            alCambiar: (int? v) => costo = v,
          ),
        CampoTexto(etiqueta: t.nota, valor: nota, maximo: 120, alCambiar: (String v) => nota = v),
      ],
      alGuardar: () => _db.registrarEntrada(
        a.id,
        perdida ? -cantidad! : cantidad!,
        costo: perdida ? null : costo,
        nota: nota.trim().isEmpty ? null : nota.trim(),
      ),
    );
  }

  Future<void> _formNegocio(Negocio? n) async {
    final TextosExperienciasMostrador t = context.tx.mostrador;
    final List<CuentaConSaldo> cuentas = (await _db.cuentas())
        .where((CuentaConSaldo c) => !c.fila.archived)
        .toList();
    if (!mounted) return;
    String nombre = n?.nombre ?? '', contacto = n?.contacto ?? '';
    String? logo = n?.logo;
    int? cuenta = n?.cuenta;
    await mostrarFormulario(
      context,
      titulo: t.negocio,
      listo: () => nombre.trim().isNotEmpty,
      campos: (BuildContext context, StateSetter cambiar) => <Widget>[
        CampoTexto(
          etiqueta: t.negocioNombre,
          valor: nombre,
          foco: n == null,
          maximo: 60,
          alCambiar: (String v) => cambiar(() => nombre = v),
        ),
        CampoTexto(
          etiqueta: t.negocioContacto,
          valor: contacto,
          maximo: 160,
          alCambiar: (String v) => contacto = v,
        ),
        CampoFoto(
          etiqueta: t.logo,
          valor: logo,
          icono: Icons.storefront_outlined,
          alCambiar: (String? v) => cambiar(() => logo = v),
        ),
        CampoOpcion<int?>(
          etiqueta: t.cuentaVentas,
          opciones: <int?, String>{
            null: t.sinCuenta,
            for (final CuentaConSaldo c in cuentas) c.fila.id: c.fila.name,
          },
          valor: cuenta,
          alElegir: (int? v) => cambiar(() => cuenta = v),
        ),
      ],
      alGuardar: () => _db.guardarNegocio(
        Negocio(
          nombre: nombre.trim(),
          contacto: contacto.trim().isEmpty ? null : contacto.trim(),
          logo: logo,
          cuenta: cuenta,
        ),
      ),
    );
  }
}

/// Sin tildes ni mayúsculas, para buscar.
String _llano(String t) {
  const String con = 'áàâãäéèêëíìîïóòôõöúùûüñç', sin = 'aaaaaeeeeiiiiooooouuuunc';
  return t.trim().toLowerCase().split('').map((String c) {
    final int i = con.indexOf(c);
    return i < 0 ? c : sin[i];
  }).join();
}

/// Un artículo del catálogo: cada toque suma uno a la venta.
class _Cuadro extends ConsumerWidget {
  const _Cuadro(this.a);

  final Articulo a;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ScColors c = context.sc;
    final TextosExperienciasMostrador t = context.tx.mostrador;
    final int van = ref.watch(
      ventaEnCursoProvider.select(
        (List<LineaDeVenta> v) => v
            .where((LineaDeVenta l) => l.articulo == a.id)
            .fold<int>(0, (int s, LineaDeVenta l) => s + l.cantidad),
      ),
    );
    final int libres = a.existencias - van;
    final String precio = dinero(a.precio, a.moneda, siempre: true);
    final String? quedan = !a.conExistencias
        ? null
        : libres <= 0
        ? t.agotado
        : t.quedan(libres);
    return Semantics(
      button: true,
      label: <String>[
        t.uno(a.nombre),
        precio,
        ?quedan,
        if (van > 0) '${t.ticket}: $van',
      ].join(', '),
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: ScMotion.of(context, ScMotion.quick),
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(context.estilo.radioTarjeta),
          border: Border.all(
            color: van > 0 ? (c.isFlat ? c.text : c.accent) : Colors.transparent,
            width: 2,
          ),
        ),
        child: TarjetaBase(
          margin: EdgeInsets.zero,
          padding: const EdgeInsets.all(12),
          onTap: () {
            unawaited(HapticFeedback.selectionClick());
            ref.read(ventaEnCursoProvider.notifier).sumar(a);
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              AspectRatio(
                aspectRatio: 1.45,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    MuestraArticulo(foto: a.foto, icono: iconoDe(a.icono)),
                    if (van > 0)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Container(
                          constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: c.isFlat ? c.text : c.accent,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            '$van',
                            style: context.type.label.copyWith(color: c.isFlat ? c.bg : c.ink),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                a.nombre,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.type.label.copyWith(fontSize: 14.5),
              ),
              const SizedBox(height: 2),
              Text(precio, style: context.type.body.copyWith(color: c.text)),
              if (quedan != null)
                Text(
                  quedan,
                  style: context.type.caption.copyWith(
                    color: libres <= a.avisarEn ? c.warning : null,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// La venta que va, siempre a mano al pie: un toque lleva a cobrar.
class _Barra extends ConsumerWidget {
  const _Barra();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<LineaDeVenta> v = ref.watch(ventaEnCursoProvider);
    final ScColors c = context.sc;
    final TextosExperienciasMostrador t = context.tx.mostrador;
    final String moneda = ref.watch(articulosProvider).value?.firstOrNull?.moneda ?? 'COP';
    final int cuantas = v.fold(0, (int s, LineaDeVenta l) => s + l.cantidad);
    return Crece(
      child: v.isEmpty
          ? const SizedBox(width: double.infinity)
          : Container(
              padding: const EdgeInsets.fromLTRB(ScSpace.gutter, 10, ScSpace.gutter, 10),
              decoration: BoxDecoration(
                color: c.bg,
                border: Border(top: BorderSide(color: c.line)),
              ),
              child: FilledButton(
                onPressed: () => unawaited(abrirCobro(context)),
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                child: Row(
                  children: <Widget>[
                    const Icon(Icons.shopping_bag_outlined, size: 22),
                    const SizedBox(width: ScSpace.s),
                    Text(t.unidades(cuantas)),
                    const SizedBox(width: ScSpace.m),
                    Expanded(
                      child: Text(
                        t.cobrar(dinero(sumaDe(v), moneda, siempre: true)),
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
