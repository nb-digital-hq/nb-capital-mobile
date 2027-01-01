import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import '../../core/datos.dart';
import '../../core/dominio/bolsillos.dart';
import '../../core/dominio/categorias.dart';
import '../../core/dominio/cuentas.dart';
import '../../core/dominio/dinero.dart';
import '../../core/dominio/error.dart';
import '../../core/dominio/fechas.dart';
import '../../core/dominio/mostrador.dart';
import '../../core/dominio/movimientos.dart';
import '../../core/l10n/l10n.dart';
import '../../shared/capital/fechas_texto.dart';
import '../../shared/capital/formulario.dart';
import '../../shared/capital/iconos.dart';
import '../../shared/capital/piezas.dart';
import '../../shared/theme/sc_colors.dart';
import '../../shared/theme/sc_estilo.dart';
import '../../shared/theme/sc_tokens.dart';
import '../../shared/widgets/auto_fit_text.dart';
import '../../shared/widgets/chip_pill.dart';
import '../../shared/widgets/undo_snackbar.dart';

/// Lo que ya se sabe de un movimiento antes de anotarlo (una factura, un recibo…).
class BorradorMovimiento {
  const BorradorMovimiento({
    this.tipo = 'expense',
    this.monto,
    this.fecha,
    this.descripcion = '',
    this.comercio,
    this.cuenta,
    this.documento,
    this.origen = 'manual',
  });

  final String tipo;
  final int? monto;
  final String? fecha;
  final String descripcion;
  final String? comercio;
  final int? cuenta;

  /// Número fiscal del documento, para no anotarlo dos veces.
  final String? documento;
  final String origen;
}

const String _claveUltimaCuenta = 'ultima_cuenta';

/// El +. Monto con teclado propio, categoría a un toque y guardar: anotar un gasto cuesta
/// segundos. También edita un movimiento que ya existe.
class NuevoScreen extends ConsumerStatefulWidget {
  const NuevoScreen({super.key, this.movimiento, this.borrador});

  final int? movimiento;
  final BorradorMovimiento? borrador;

  @override
  ConsumerState<NuevoScreen> createState() => _NuevoScreenState();
}

class _NuevoScreenState extends ConsumerState<NuevoScreen> {
  static const List<String> _tipos = <String>['expense', 'income', 'transfer', 'adjustment'];

  Movimiento? _previo;
  bool _listo = false;
  bool _ocupado = false;

  String _tipo = 'expense';

  /// Cifras escritas, con una coma como marca decimal.
  String _crudo = '';
  bool _negativo = false;
  int? _cuenta;
  int? _destino;
  int? _categoria;
  int? _bolsillo;
  String _fecha = clave(hoy());
  String _descripcion = '';
  String? _comercio;
  String? _notas;
  int _cuotas = 1;
  bool _pendiente = false;
  int _guardados = 0;

  @override
  void initState() {
    super.initState();
    // El aviso del movimiento anterior taparía «Guardar».
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ScaffoldMessenger.of(context).hideCurrentSnackBar();
    });
    unawaited(_cargar());
  }

  Future<void> _cargar() async {
    final AppDatabase db = ref.read(appDatabaseProvider);
    final BorradorMovimiento? b = widget.borrador;
    final Movimiento? m = widget.movimiento == null
        ? null
        : await db.movimiento(widget.movimiento!);
    final int? ultima = int.tryParse(await db.readUiPreference(_claveUltimaCuenta) ?? '');
    final List<CuentaConSaldo> cuentas = await db.cuentas();
    if (!mounted) return;
    setState(() {
      _previo = m;
      if (m != null) {
        _tipo = m.kind;
        _crudo = crudoDe(m.amountMinor);
        _negativo = m.amountMinor < 0;
        _cuenta = m.accountId;
        _destino = m.counterAccountId;
        _categoria = m.categoryId;
        _bolsillo = m.pocketId;
        _fecha = m.occurredOn;
        _descripcion = m.description;
        _comercio = m.merchant;
        _notas = m.notes;
        _cuotas = m.installments;
        _pendiente = m.pending;
      } else {
        final Iterable<int> ids = cuentas.map((CuentaConSaldo c) => c.fila.id);
        _cuenta = b?.cuenta ?? (ids.contains(ultima) ? ultima : ids.firstOrNull);
        if (b != null) {
          _tipo = b.tipo;
          _crudo = b.monto == null ? '' : crudoDe(b.monto!);
          _fecha = b.fecha ?? _fecha;
          _descripcion = b.descripcion;
          _comercio = b.comercio;
        }
      }
      _listo = true;
    });
  }

  int get _monto => (aMinor(_crudo.replaceAll(',', '.')) ?? 0) * (_negativo ? -1 : 1);

  /// Una cifra suelta con más de dos decimales no existe: la marca es siempre la coma.
  void _tecla(String t, String moneda) {
    unawaited(HapticFeedback.selectionClick());
    setState(() {
      if (t == '<') {
        if (_crudo.isNotEmpty) _crudo = _crudo.substring(0, _crudo.length - 1);
        return;
      }
      if (t == ',') {
        if (!_crudo.contains(',')) _crudo = _crudo.isEmpty ? '0,' : '$_crudo,';
        return;
      }
      final List<String> p = _crudo.split(',');
      if (p.length > 1) {
        if (p[1].length < 2) _crudo += t;
      } else if (_crudo.isEmpty || _crudo == '0') {
        _crudo = t.startsWith('0') ? '' : t;
      } else if (_crudo.length + t.length <= 12) {
        _crudo += t;
      }
    });
  }

  Future<void> _guardar({required bool otro}) async {
    if (_ocupado || _monto == 0 || _cuenta == null) return;
    setState(() => _ocupado = true);
    final AppDatabase db = ref.read(appDatabaseProvider);
    final TextosCapital tc = context.tc;
    final AppLocalizations l10n = context.l10n;
    final BorradorMovimiento? b = widget.borrador;
    try {
      final List<CategoriaConUso> cats = await db.categorias();
      final List<CuentaConSaldo> cuentas = await db.cuentas(conArchivadas: true);
      final Cuenta cuenta = cuentas.firstWhere((CuentaConSaldo c) => c.fila.id == _cuenta).fila;
      if (_tipo == 'transfer' && _destino == null) {
        throw const ErrorCapital(CodigoError.datosInvalidos);
      }
      final int? categoria = _tipo == 'transfer' ? null : _categoria;
      // Sin descripción, el movimiento se llama como el comercio, la categoría o su tipo.
      final String nombre = <String?>[
        _descripcion.trim(),
        _comercio?.trim(),
        cats.where((CategoriaConUso c) => c.fila.id == categoria).firstOrNull?.fila.name,
        tc.movimientos.tipos[_tipo],
      ].nonNulls.firstWhere((String s) => s.isNotEmpty);
      final int id = await db.guardarMovimiento(
        TransactionsCompanion(
          accountId: Value<int>(_cuenta!),
          kind: Value<String>(_tipo),
          amountMinor: Value<int>(_tipo == 'adjustment' ? _monto : _monto.abs()),
          occurredOn: Value<String>(_fecha),
          description: Value<String>(nombre),
          merchant: Value<String?>(_comercio),
          categoryId: Value<int?>(categoria),
          pocketId: Value<int?>(_tipo == 'expense' ? _bolsillo : null),
          counterAccountId: Value<int?>(_tipo == 'transfer' ? _destino : null),
          installments: Value<int>(
            _tipo == 'expense' && cuenta.kind == 'credit_card' ? _cuotas : 1,
          ),
          notes: Value<String?>(_notas),
          pending: Value<bool>(_pendiente),
          taxDocumentId: b?.documento == null
              ? const Value<String?>.absent()
              : Value<String?>(b!.documento),
        ),
        id: _previo?.id,
        origen: b?.origen ?? 'manual',
      );
      await db.writeUiPreference(_claveUltimaCuenta, '$_cuenta');
      unawaited(HapticFeedback.mediumImpact());
      if (!mounted) return;
      if (otro) {
        setState(() {
          _guardados++;
          _ocupado = false;
          _crudo = '';
          _negativo = false;
          _categoria = _bolsillo = null;
          _descripcion = '';
          _comercio = _notas = null;
          _cuotas = 1;
        });
        // El contador del botón ya lo dice; un aviso flotante taparía «Guardar».
        unawaited(
          SemanticsService.sendAnnouncement(
            View.of(context),
            l10n.capGuardado,
            Directionality.of(context),
          ),
        );
        return;
      }
      if (_previo == null) {
        showUndoSnackBar(
          context,
          message: '${l10n.capGuardado} · $nombre',
          onUndo: () => unawaited(db.borrarMovimientos(<int>[id])),
        );
      }
      _cerrar();
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _ocupado = false);
      avisar(context, textoDeError(l10n, e));
    }
  }

  Future<void> _borrar() async {
    final AppDatabase db = ref.read(appDatabaseProvider);
    final Movimiento m = _previo!;
    if (!await intentar(context, () => db.borrarMovimientos(<int>[m.id])) || !mounted) return;
    showUndoSnackBar(
      context,
      message: context.l10n.capBorrados(1),
      onUndo: () => unawaited(db.restaurarMovimientos(<Movimiento>[m])),
    );
    _cerrar();
  }

  Future<void> _detalles(Cuenta? cuenta) {
    final TextosCapital tc = context.tc;
    final Map<int?, String> bolsillos = <int?, String>{
      null: tc.comun.ninguno,
      for (final BolsilloConUso b in ref.read(bolsillosProvider).value ?? const <BolsilloConUso>[])
        if (!b.fila.archived || b.fila.id == _bolsillo) b.fila.id: b.fila.name,
    };
    String descripcion = _descripcion, comercio = _comercio ?? '', notas = _notas ?? '';
    int? bolsillo = _bolsillo, cuotas = _cuotas;
    bool pendiente = _pendiente;
    return mostrarFormulario(
      context,
      titulo: tc.movimientos.masDetalles,
      textoGuardar: context.l10n.commonAccept,
      campos: (BuildContext context, StateSetter cambiar) => <Widget>[
        CampoTexto(
          etiqueta: tc.comun.descripcion,
          valor: descripcion,
          maximo: 200,
          foco: descripcion.isEmpty,
          alCambiar: (String v) => descripcion = v,
        ),
        if (_tipo == 'expense' || _tipo == 'income')
          CampoTexto(
            etiqueta: tc.movimientos.comercio,
            valor: comercio,
            maximo: 120,
            mayusculas: TextCapitalization.words,
            alCambiar: (String v) => comercio = v,
          ),
        if (_tipo == 'expense' && bolsillos.length > 1)
          CampoOpcion<int?>(
            etiqueta: tc.comun.bolsillo,
            opciones: bolsillos,
            valor: bolsillo,
            alElegir: (int? v) => cambiar(() => bolsillo = v),
          ),
        if (_tipo == 'expense' && cuenta?.kind == 'credit_card')
          CampoNumero(
            etiqueta: tc.movimientos.cuotas,
            valor: cuotas,
            cifras: 2,
            alCambiar: (int? v) => cuotas = v,
          ),
        CampoTexto(
          etiqueta: tc.comun.notas,
          valor: notas,
          maximo: 1000,
          lineas: 4,
          alCambiar: (String v) => notas = v,
        ),
        CampoInterruptor(
          etiqueta: tc.movimientos.pendienteCheck,
          valor: pendiente,
          alCambiar: (bool v) => cambiar(() => pendiente = v),
        ),
      ],
      alGuardar: () async => setState(() {
        _descripcion = descripcion;
        _comercio = comercio.trim().isEmpty ? null : comercio;
        _notas = notas.trim().isEmpty ? null : notas;
        _bolsillo = bolsillo;
        _cuotas = (cuotas ?? 1).clamp(1, 72);
        _pendiente = pendiente;
      }),
    );
  }

  /// Desde un enlace de NB Hub o un widget no hay ninguna pantalla debajo.
  void _cerrar() => context.canPop() ? context.pop() : context.go('/hoy');

  @override
  Widget build(BuildContext context) {
    final ScColors c = context.sc;
    final TextosCapital tc = context.tc;
    final List<CuentaConSaldo> cuentas = <CuentaConSaldo>[
      for (final CuentaConSaldo x in ref.watch(cuentasProvider).value ?? const <CuentaConSaldo>[])
        if (!x.fila.archived || x.fila.id == _cuenta) x,
    ];
    // Se leen aquí para que estén a mano al abrir los detalles.
    ref.watch(bolsillosProvider);
    final Cuenta? cuenta = cuentas
        .where((CuentaConSaldo x) => x.fila.id == _cuenta)
        .firstOrNull
        ?.fila;
    final String moneda = cuenta?.currency ?? monedaPrincipal;
    final List<Cuenta> destinos = <Cuenta>[
      for (final CuentaConSaldo x in cuentas)
        if (x.fila.id != _cuenta && x.fila.currency == moneda) x.fila,
    ];
    if (_tipo == 'transfer' && !destinos.any((Cuenta d) => d.id == _destino)) {
      _destino = destinos.length == 1 ? destinos.first.id : null;
    }
    final bool puede =
        _listo &&
        !_ocupado &&
        _monto != 0 &&
        cuenta != null &&
        (_tipo != 'transfer' || _destino != null);
    final bool detallado =
        _descripcion.isNotEmpty ||
        _comercio != null ||
        _notas != null ||
        _bolsillo != null ||
        _cuotas > 1 ||
        _pendiente;

    return Scaffold(
      backgroundColor: c.bg,
      body: FondoApp(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints b) {
              // Pantalla baja o letra muy grande: el tipo y el monto se desplazan con las
              // categorías, y el teclado y Guardar siguen siempre a la vista.
              // Tumbado, el teclado pasa a la derecha y lo demás se queda a la izquierda.
              final bool tumbado = b.maxWidth > 640 && b.maxHeight < 560;
              final bool apretado =
                  tumbado || b.maxHeight < 600 * MediaQuery.textScalerOf(context).scale(10) / 10;
              final List<Widget> cabecera = <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                  child: Segmentos<String>(
                    opciones: <String, String>{
                      for (final String t in _tipos) t: tc.movimientos.tipos[t]!,
                    },
                    valor: _tipo,
                    alElegir: (String t) => setState(() {
                      _tipo = t;
                      _categoria = null;
                      if (t != 'adjustment') _negativo = false;
                    }),
                  ),
                ),
                _Monto(
                  crudo: _crudo,
                  moneda: moneda,
                  negativo: _negativo,
                  alInvertir: _tipo == 'adjustment'
                      ? () => setState(() => _negativo = !_negativo)
                      : null,
                ),
              ];
              final Widget barra = Padding(
                padding: const EdgeInsets.fromLTRB(4, 6, 8, 0),
                child: Row(
                  children: <Widget>[
                    IconButton(
                      tooltip: context.l10n.commonClose,
                      icon: const Icon(Icons.close_rounded, size: 26),
                      onPressed: _cerrar,
                    ),
                    Expanded(
                      child: Text(
                        _previo == null ? tc.movimientos.nuevo : tc.movimientos.editar,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleMedium,
                      ),
                    ),
                    if (_previo != null)
                      IconButton(
                        tooltip: tc.comun.eliminar,
                        icon: Icon(Icons.delete_outline_rounded, color: c.danger),
                        onPressed: () => unawaited(_borrar()),
                      )
                    else if (widget.borrador == null) ...<Widget>[
                      // Quien vende también lo anota desde el +: el catálogo queda a un toque.
                      if (ref.watch(articulosProvider).value?.any((Articulo a) => !a.archivado) ??
                          false)
                        IconButton(
                          tooltip: context.tx.mostrador.pestanas['vender'],
                          icon: const Icon(Icons.storefront_outlined),
                          onPressed: () => context.go('/mas/mostrador'),
                        ),
                      IconButton(
                        tooltip: tc.movimientos.factura,
                        icon: const Icon(Icons.qr_code_scanner_rounded),
                        onPressed: () => context.pushReplacement('/factura'),
                      ),
                      IconButton(
                        tooltip: tc.movimientos.importar,
                        icon: const Icon(Icons.file_download_outlined),
                        onPressed: () => context.pushReplacement('/importar'),
                      ),
                    ],
                  ],
                ),
              );
              final Widget lista = ListView(
                padding: EdgeInsets.symmetric(horizontal: apretado ? 0 : 16),
                children: <Widget>[
                  if (apretado) ...cabecera,
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: apretado ? 16 : 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        if (_listo && cuentas.isEmpty)
                          Nota(context.l10n.capSinCuentas, margen: EdgeInsets.zero),
                        if (_tipo == 'transfer')
                          _Destino(
                            destinos: destinos,
                            elegido: _destino,
                            moneda: moneda,
                            hayOtras: cuentas.length > destinos.length + 1,
                            alElegir: (int id) => setState(() => _destino = id),
                          )
                        else
                          _Categorias(
                            tipo: _tipo == 'income' ? 'income' : 'expense',
                            elegida: _categoria,
                            alElegir: (int id) =>
                                setState(() => _categoria = _categoria == id ? null : id),
                          ),
                      ],
                    ),
                  ),
                ],
              );
              final Widget fichas = SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Row(
                  children: <Widget>[
                    ChipPill(
                      label: cuenta?.name ?? tc.comun.cuenta,
                      icon: iconoDeCuenta(cuenta?.kind ?? 'bank'),
                      onTap: () async {
                        final (int,)? v = await elegirDe<int>(
                          context,
                          titulo: tc.comun.cuenta,
                          opciones: <int, String>{
                            for (final CuentaConSaldo x in cuentas)
                              x.fila.id: '${x.fila.name} · ${dinero(x.saldo, x.fila.currency)}',
                          },
                          iconos: (int id) => iconoDeCuenta(
                            cuentas.firstWhere((CuentaConSaldo x) => x.fila.id == id).fila.kind,
                          ),
                          valor: _cuenta,
                        );
                        if (v != null) setState(() => _cuenta = v.$1);
                      },
                    ),
                    const SizedBox(width: 8),
                    ChipPill(
                      label: _fecha == clave(hoy())
                          ? context.l10n.capHoy
                          : context.fechaCorta(_fecha),
                      icon: Icons.calendar_today_rounded,
                      onTap: () async {
                        final String? d = await elegirDia(context, _fecha);
                        if (d != null) setState(() => _fecha = d);
                      },
                    ),
                    const SizedBox(width: 8),
                    ChipPill(
                      label: _descripcion.isNotEmpty ? _descripcion : tc.movimientos.masDetalles,
                      icon: Icons.edit_note_rounded,
                      active: detallado,
                      onTap: () => unawaited(_detalles(cuenta)),
                    ),
                  ],
                ),
              );
              final List<Widget> pie = <Widget>[
                _Teclado(
                  alto: b.maxHeight < 640 ? 44 : 54,
                  conCentavos: decimales(moneda) > 0,
                  alTocar: (String t) => _tecla(t, moneda),
                  alBorrarTodo: () => setState(() => _crudo = ''),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Row(
                    children: <Widget>[
                      if (_previo == null && widget.borrador == null)
                        Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: IconButton.outlined(
                            tooltip: context.l10n.capGuardarYOtro,
                            onPressed: puede ? () => unawaited(_guardar(otro: true)) : null,
                            constraints: const BoxConstraints.tightFor(width: 56, height: 56),
                            icon: Badge(
                              isLabelVisible: _guardados > 0,
                              label: Text('$_guardados'),
                              child: const Icon(Icons.playlist_add_rounded),
                            ),
                          ),
                        ),
                      Expanded(
                        child: FilledButton(
                          key: const ValueKey<String>('guardar'),
                          onPressed: puede ? () => unawaited(_guardar(otro: false)) : null,
                          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                          child: Text(tc.comun.guardar),
                        ),
                      ),
                    ],
                  ),
                ),
              ];
              if (tumbado) {
                return Column(
                  children: <Widget>[
                    barra,
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                Expanded(child: lista),
                                fichas,
                              ],
                            ),
                          ),
                          SizedBox(
                            width: 340,
                            child: SingleChildScrollView(
                              reverse: true,
                              child: Column(children: pie),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  barra,
                  if (!apretado) ...cabecera,
                  Expanded(child: lista),
                  fichas,
                  ...pie,
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Monto extends StatelessWidget {
  const _Monto({
    required this.crudo,
    required this.moneda,
    required this.negativo,
    required this.alInvertir,
  });

  final String crudo;
  final String moneda;
  final bool negativo;
  final VoidCallback? alInvertir;

  @override
  Widget build(BuildContext context) {
    final ScColors c = context.sc;
    final String cifra = crudo.isEmpty ? '0' : entradaConSeparadores(crudo);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          if (alInvertir != null) ...<Widget>[
            IconButton.outlined(
              tooltip: context.l10n.capCambiarSigno,
              onPressed: alInvertir,
              icon: Icon(negativo ? Icons.remove_rounded : Icons.add_rounded),
            ),
            const SizedBox(width: 12),
          ],
          Flexible(
            child: Semantics(
              liveRegion: true,
              label: '${context.tc.comun.monto}: ${negativo ? '-' : ''}$cifra $moneda',
              excludeSemantics: true,
              child: AutoFitText(
                '${negativo ? '-' : ''}${simbolo(moneda)} $cifra',
                minFontSize: 22,
                textAlign: TextAlign.center,
                style: context.type.metricXL.copyWith(
                  fontSize: 50,
                  color: crudo.isEmpty ? c.text3 : c.text,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Las categorías del tipo elegido, las más usadas primero.
class _Categorias extends ConsumerWidget {
  const _Categorias({required this.tipo, required this.elegida, required this.alElegir});

  final String tipo;
  final int? elegida;
  final ValueChanged<int> alElegir;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<CategoriaConUso> v =
        <CategoriaConUso>[
          for (final CategoriaConUso c
              in ref.watch(categoriasProvider).value ?? const <CategoriaConUso>[])
            if (c.fila.kind == tipo && (!c.fila.archived || c.fila.id == elegida)) c,
        ]..sort((CategoriaConUso a, CategoriaConUso b) {
          final int u = b.usos.compareTo(a.usos);
          return u != 0 ? u : a.fila.id.compareTo(b.fila.id);
        });
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: <Widget>[
        for (final CategoriaConUso c in v)
          ChipPill(
            label: c.fila.name,
            icon: iconoDe(c.fila.icon),
            active: c.fila.id == elegida,
            onTap: () => alElegir(c.fila.id),
          ),
      ],
    );
  }
}

class _Destino extends StatelessWidget {
  const _Destino({
    required this.destinos,
    required this.elegido,
    required this.moneda,
    required this.hayOtras,
    required this.alElegir,
  });

  final List<Cuenta> destinos;
  final int? elegido;
  final String moneda;
  final bool hayOtras;
  final ValueChanged<int> alElegir;

  @override
  Widget build(BuildContext context) {
    final TextosCapitalMovimientos t = context.tc.movimientos;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(destinos.isEmpty ? t.sinDestino(moneda) : t.hacia, style: context.type.body),
        const SizedBox(height: ScSpace.m),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final Cuenta d in destinos)
              ChipPill(
                label: d.name,
                icon: iconoDeCuenta(d.kind),
                active: d.id == elegido,
                onTap: () => alElegir(d.id),
              ),
          ],
        ),
        if (hayOtras) Nota(t.otraMoneda(moneda), margen: const EdgeInsets.only(top: ScSpace.l)),
      ],
    );
  }
}

/// Teclas grandes para una mano. En las monedas sin centavos la tecla de la izquierda pone
/// tres ceros; en las demás, la marca decimal.
class _Teclado extends StatelessWidget {
  const _Teclado({
    required this.alto,
    required this.conCentavos,
    required this.alTocar,
    required this.alBorrarTodo,
  });

  final double alto;
  final bool conCentavos;
  final ValueChanged<String> alTocar;
  final VoidCallback alBorrarTodo;

  @override
  Widget build(BuildContext context) {
    final ScColors c = context.sc;
    Widget tecla(String t) {
      final bool borrar = t == '<';
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: Semantics(
            button: true,
            label: borrar
                ? context.l10n.capBorrarCifra
                : t == ','
                ? context.l10n.capDecimales
                : t,
            excludeSemantics: true,
            child: Material(
              color: c.isFlat ? c.bg : c.bg2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(context.estilo.radioControl),
                side: context.estilo.borde(c),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                key: ValueKey<String>('tecla $t'),
                onTap: () => alTocar(t),
                onLongPress: borrar ? alBorrarTodo : null,
                child: SizedBox(
                  height: alto,
                  child: Center(
                    child: borrar
                        ? Icon(Icons.backspace_outlined, size: 22, color: c.text2)
                        : Text(
                            t == ',' ? separadorDecimal : t,
                            textScaler: TextScaler.noScaling,
                            style: context.type.metricM.copyWith(letterSpacing: 0),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 13),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (final List<String> fila in <List<String>>[
            <String>['1', '2', '3'],
            <String>['4', '5', '6'],
            <String>['7', '8', '9'],
            <String>[if (conCentavos) ',' else '000', '0', '<'],
          ])
            Row(children: <Widget>[for (final String t in fila) tecla(t)]),
        ],
      ),
    );
  }
}
