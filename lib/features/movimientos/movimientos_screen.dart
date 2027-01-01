import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/widgets/profile_button.dart';
import '../../core/database/app_database.dart';
import '../../core/datos.dart';
import '../../core/dominio/categorias.dart';
import '../../core/dominio/cuentas.dart';
import '../../core/dominio/dinero.dart';
import '../../core/dominio/fechas.dart';
import '../../core/dominio/movimientos.dart';
import '../../core/l10n/l10n.dart';
import '../../shared/capital/fechas_texto.dart';
import '../../shared/capital/formulario.dart';
import '../../shared/capital/iconos.dart';
import '../../shared/capital/piezas.dart';
import '../../shared/theme/sc_tokens.dart';
import '../../shared/widgets/chip_pill.dart';
import '../../shared/widgets/extremos.dart';
import '../../shared/widgets/top_bar.dart';
import '../../shared/widgets/undo_snackbar.dart';
import 'filtro.dart';

/// Todo lo que entra y sale, agrupado por día, con búsqueda, filtros y selección múltiple.
class MovimientosScreen extends ConsumerStatefulWidget {
  const MovimientosScreen({super.key});

  @override
  ConsumerState<MovimientosScreen> createState() => _MovimientosScreenState();
}

class _MovimientosScreenState extends ConsumerState<MovimientosScreen> {
  static const int _pagina = 80;
  final TextEditingController _buscar = TextEditingController();
  final ScrollController _lista = ScrollController();
  final Set<int> _elegidos = <int>{};
  Timer? _espera;
  int _limite = _pagina;
  int _total = 0;

  @override
  void initState() {
    super.initState();
    _buscar.text = ref.read(filtroProvider).texto;
    _lista.addListener(() {
      if (_lista.position.extentAfter < 600 && _limite < _total) {
        setState(() => _limite += _pagina);
      }
    });
  }

  @override
  void dispose() {
    _espera?.cancel();
    _buscar.dispose();
    _lista.dispose();
    super.dispose();
  }

  void _poner(FiltroMovimientos f) => ref.read(filtroProvider.notifier).poner(f);

  void _alternar(int id) {
    unawaited(HapticFeedback.selectionClick());
    setState(() => _elegidos.contains(id) ? _elegidos.remove(id) : _elegidos.add(id));
  }

  Future<void> _borrar(List<Movimiento> filas) async {
    final AppDatabase db = ref.read(appDatabaseProvider);
    final List<Movimiento> v = filas
        .where((Movimiento m) => _elegidos.contains(m.id))
        .toList(growable: false);
    if (!await intentar(context, () => db.borrarMovimientos(v.map((Movimiento m) => m.id)))) return;
    if (!mounted) return;
    setState(_elegidos.clear);
    showUndoSnackBar(
      context,
      message: context.l10n.capBorrados(v.length),
      onUndo: () => unawaited(db.restaurarMovimientos(v)),
    );
  }

  Future<void> _recategorizar(List<Movimiento> filas) async {
    final Set<String> tipos = <String>{
      for (final Movimiento m in filas)
        if (_elegidos.contains(m.id)) m.kind,
    };
    final List<Categoria> cats = <Categoria>[
      for (final CategoriaConUso c
          in ref.read(categoriasProvider).value ?? const <CategoriaConUso>[])
        if (!c.fila.archived && tipos.contains(c.fila.kind)) c.fila,
    ];
    final (int?,)? v = await elegirDe<int?>(
      context,
      titulo: context.tc.movimientos.recategorizar,
      opciones: <int?, String>{
        null: context.tc.comun.sinCategoria,
        for (final Categoria c in cats) c.id: c.name,
      },
      valor: -1,
      iconos: (int? id) => iconoDe(cats.where((Categoria c) => c.id == id).firstOrNull?.icon),
    );
    if (v == null || !mounted) return;
    final List<int> ids = _elegidos.toList();
    if (await intentar(context, () => ref.read(appDatabaseProvider).recategorizar(ids, v.$1))) {
      setState(_elegidos.clear);
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextosCapital tc = context.tc;
    final FiltroMovimientos f = ref.watch(filtroProvider);
    ref.listen(filtroProvider, (_, FiltroMovimientos n) {
      if (n.texto != _buscar.text) _buscar.text = n.texto;
      setState(() {
        _limite = _pagina;
        _elegidos.clear();
      });
      if (_lista.hasClients) _lista.jumpTo(0);
    });
    final AsyncValue<PaginaMovimientos> leido = ref.watch(
      movimientosProvider((filtro: f, limite: _limite)),
    );
    // Al crecer la página o cambiar el filtro se sigue viendo lo anterior hasta que llega.
    if (leido.hasValue) _ultima = leido.requireValue;
    final PaginaMovimientos? p = _ultima;
    _total = p?.total ?? 0;
    final List<Movimiento> filas = p?.filas ?? const <Movimiento>[];
    final List<Object> piezas = _porDia(filas);

    return PopScope<Object?>(
      canPop: _elegidos.isEmpty,
      onPopInvokedWithResult: (bool salio, _) {
        if (!salio) setState(_elegidos.clear);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (_elegidos.isEmpty)
            TopBar(
              title: tc.movimientos.titulo,
              subtitle: p == null ? null : context.l10n.capCuantos(p.total),
              large: true,
              leading: const ProfileButton(),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  TopBarAction(
                    icon: Icons.receipt_long_rounded,
                    tooltip: tc.movimientos.factura,
                    onPressed: () => unawaited(context.push<void>('/factura')),
                  ),
                  const SizedBox(width: 8),
                  TopBarAction(
                    icon: Icons.file_download_outlined,
                    tooltip: tc.movimientos.importar,
                    onPressed: () => unawaited(context.push<void>('/importar')),
                  ),
                ],
              ),
            )
          else
            _BarraSeleccion(
              n: _elegidos.length,
              alCerrar: () => setState(_elegidos.clear),
              alRecategorizar: () => unawaited(_recategorizar(filas)),
              alBorrar: () => unawaited(_borrar(filas)),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(ScSpace.gutter, 0, ScSpace.gutter, ScSpace.s),
            child: TextField(
              controller: _buscar,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                // Entera aunque sea larga: el campo es lo primero que se busca.
                hint: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(tc.movimientos.buscar, maxLines: 1),
                ),
                prefixIcon: const Icon(Icons.search_rounded, size: 21),
                suffixIcon: f.texto.isEmpty
                    ? null
                    : IconButton(
                        tooltip: context.l10n.capQuitar,
                        icon: const Icon(Icons.close_rounded, size: 20),
                        onPressed: () => _poner(_con(f, texto: '')),
                      ),
              ),
              onChanged: (String t) {
                _espera?.cancel();
                _espera = Timer(const Duration(milliseconds: 250), () {
                  if (mounted) _poner(_con(ref.read(filtroProvider), texto: t));
                });
              },
            ),
          ),
          _Filtros(f, alPoner: _poner),
          Expanded(
            child: p == null
                ? const SizedBox.shrink()
                : filas.isEmpty
                ? ListView(
                    children: <Widget>[
                      Vacio(
                        icono: Icons.swap_vert_rounded,
                        texto: f.vacio
                            ? '${tc.movimientos.vacioTodo} ${context.l10n.capPrimeroTexto}'
                            : tc.movimientos.vacio,
                        accion: f.vacio ? tc.movimientos.nuevo : null,
                        alTocar: () => unawaited(context.push<void>('/nuevo')),
                      ),
                    ],
                  )
                : ListView.builder(
                    controller: _lista,
                    padding: const EdgeInsets.only(bottom: 32),
                    itemCount: piezas.length,
                    itemBuilder: (BuildContext context, int i) => switch (piezas[i]) {
                      final Movimiento m => FilaMovimiento(
                        m,
                        conFecha: false,
                        marcada: _elegidos.contains(m.id),
                        alMantener: () => _alternar(m.id),
                        alTocar: _elegidos.isEmpty ? null : () => _alternar(m.id),
                      ),
                      final _Dia d => _RotuloDia(d),
                      _ => const SizedBox.shrink(),
                    },
                  ),
          ),
        ],
      ),
    );
  }

  PaginaMovimientos? _ultima;

  static List<Object> _porDia(List<Movimiento> filas) {
    final List<Object> v = <Object>[];
    _Dia? dia;
    for (final Movimiento m in filas) {
      if (dia?.clave != m.occurredOn) v.add(dia = _Dia(m.occurredOn));
      if (m.kind == 'income' || m.kind == 'expense') {
        dia!.totales.update(
          m.currency,
          (int t) => t + (m.kind == 'income' ? m.amountMinor : -m.amountMinor),
          ifAbsent: () => m.kind == 'income' ? m.amountMinor : -m.amountMinor,
        );
      }
      v.add(m);
    }
    return v;
  }
}

FiltroMovimientos _con(
  FiltroMovimientos f, {
  (int?,)? cuenta,
  (int?,)? categoria,
  (String?,)? tipo,
  (String?, String?)? fechas,
  String? texto,
}) => FiltroMovimientos(
  cuenta: cuenta == null ? f.cuenta : cuenta.$1,
  categoria: categoria == null ? f.categoria : categoria.$1,
  tipo: tipo == null ? f.tipo : tipo.$1,
  desde: fechas == null ? f.desde : fechas.$1,
  hasta: fechas == null ? f.hasta : fechas.$2,
  texto: texto ?? f.texto,
);

class _Dia {
  _Dia(this.clave);

  final String clave;

  /// Lo que entró menos lo que salió, por moneda.
  final Map<String, int> totales = <String, int>{};
}

class _RotuloDia extends StatelessWidget {
  const _RotuloDia(this.d);

  final _Dia d;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 18, 16, 4),
    child: Extremos(
      encabezado: true,
      texto: context.diaLargo(d.clave),
      cifra: <String>[
        for (final MapEntry<String, int> t in d.totales.entries)
          dinero(t.value, t.key, signo: true),
      ].join(' · '),
      estilo: context.type.label,
      estiloCifra: context.type.caption,
    ),
  );
}

class _BarraSeleccion extends StatelessWidget {
  const _BarraSeleccion({
    required this.n,
    required this.alCerrar,
    required this.alRecategorizar,
    required this.alBorrar,
  });

  final int n;
  final VoidCallback alCerrar;
  final VoidCallback alRecategorizar;
  final VoidCallback alBorrar;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(ScSpace.s, ScSpace.l, ScSpace.gutter, ScSpace.m),
    child: Row(
      children: <Widget>[
        IconButton(
          tooltip: context.l10n.commonCancel,
          onPressed: alCerrar,
          icon: const Icon(Icons.close_rounded),
        ),
        const SizedBox(width: ScSpace.xs),
        Expanded(
          child: Text(context.tc.movimientos.seleccionados(n), style: context.text.titleLarge),
        ),
        TopBarAction(
          icon: Icons.sell_outlined,
          tooltip: context.tc.movimientos.recategorizar,
          onPressed: alRecategorizar,
        ),
        const SizedBox(width: 8),
        TopBarAction(
          icon: Icons.delete_outline_rounded,
          tooltip: context.tc.movimientos.borrarSeleccion,
          onPressed: alBorrar,
        ),
      ],
    ),
  );
}

class _Filtros extends ConsumerWidget {
  const _Filtros(this.f, {required this.alPoner});

  final FiltroMovimientos f;
  final ValueChanged<FiltroMovimientos> alPoner;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextosCapital tc = context.tc;
    final List<Cuenta> cuentas = <Cuenta>[
      for (final CuentaConSaldo c in ref.watch(cuentasProvider).value ?? const <CuentaConSaldo>[])
        c.fila,
    ];
    final List<Categoria> cats = <Categoria>[
      for (final CategoriaConUso c
          in ref.watch(categoriasProvider).value ?? const <CategoriaConUso>[])
        c.fila,
    ];
    final String periodo = f.desde == null && f.hasta == null
        ? context.l10n.capFechas
        : '${f.desde == null ? '…' : context.fechaCorta(f.desde)} – '
              '${f.hasta == null ? '…' : context.fechaCorta(f.hasta)}';
    return SizedBox(
      height: 48 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.5),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: ScSpace.gutter),
        children: <Widget>[
          for (final Widget w in <Widget>[
            if (!f.vacio)
              ChipPill(
                label: context.l10n.capLimpiar,
                icon: Icons.close_rounded,
                onTap: () => alPoner(const FiltroMovimientos()),
              ),
            for (final String t in const <String>['expense', 'income', 'transfer'])
              ChipPill(
                label: tc.movimientos.tipos[t]!,
                active: f.tipo == t,
                onTap: () => alPoner(_con(f, tipo: (f.tipo == t ? null : t,))),
              ),
            ChipPill(
              label: periodo,
              icon: Icons.calendar_today_rounded,
              active: f.desde != null || f.hasta != null,
              onTap: () => unawaited(_fechas(context)),
            ),
            ChipPill(
              label:
                  cuentas.where((Cuenta c) => c.id == f.cuenta).firstOrNull?.name ??
                  tc.comun.cuenta,
              icon: Icons.account_balance_outlined,
              active: f.cuenta != null,
              onTap: () async {
                final (int?,)? v = await elegirDe<int?>(
                  context,
                  titulo: tc.comun.cuenta,
                  opciones: <int?, String>{
                    null: tc.movimientos.todas,
                    for (final Cuenta c in cuentas) c.id: c.name,
                  },
                  valor: f.cuenta,
                );
                if (v != null) alPoner(_con(f, cuenta: v));
              },
            ),
            ChipPill(
              label:
                  cats.where((Categoria c) => c.id == f.categoria).firstOrNull?.name ??
                  tc.comun.categoria,
              icon: Icons.sell_outlined,
              active: f.categoria != null,
              onTap: () async {
                final (int?,)? v = await elegirDe<int?>(
                  context,
                  titulo: tc.comun.categoria,
                  opciones: <int?, String>{
                    null: tc.movimientos.todasCategorias,
                    for (final Categoria c in cats) c.id: c.name,
                  },
                  valor: f.categoria,
                  iconos: (int? id) => iconoDe(
                    cats.where((Categoria c) => c.id == id).firstOrNull?.icon,
                    alterno: 'etiqueta',
                  ),
                );
                if (v != null) alPoner(_con(f, categoria: v));
              },
            ),
          ])
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Center(child: w),
            ),
        ],
      ),
    );
  }

  Future<void> _fechas(BuildContext context) async {
    final DateTime h = hoy();
    final DateTime mes = DateTime(h.year, h.month);
    final DateTime antes = DateTime(h.year, h.month - 1);
    final (int,)? v = await elegirDe<int>(
      context,
      titulo: context.l10n.capFechas,
      valor: null,
      opciones: <int, String>{
        0: context.tc.panel.flujoMes,
        1: context.mesLargo(clave(antes).substring(0, 7)),
        2: '${h.year}',
        3: context.l10n.capElegirFechas,
        4: context.l10n.capSiempre,
      },
    );
    if (v == null || !context.mounted) return;
    switch (v.$1) {
      case 0:
        alPoner(_con(f, fechas: (clave(mes), clave(DateTime(h.year, h.month + 1, 0)))));
      case 1:
        alPoner(_con(f, fechas: (clave(antes), clave(DateTime(h.year, h.month, 0)))));
      case 2:
        alPoner(_con(f, fechas: ('${h.year}-01-01', '${h.year}-12-31')));
      case 3:
        final DateTimeRange? r = await showDateRangePicker(
          context: context,
          firstDate: DateTime(1990),
          lastDate: DateTime(h.year + 5),
          initialDateRange: DateTimeRange(
            start: deClave(f.desde) ?? mes,
            end: deClave(f.hasta) ?? (deClave(f.desde) ?? h),
          ),
        );
        if (r != null) alPoner(_con(f, fechas: (clave(r.start), clave(r.end))));
      default:
        alPoner(_con(f, fechas: (null, null)));
    }
  }
}
