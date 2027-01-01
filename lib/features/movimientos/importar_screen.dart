import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import '../../core/datos.dart';
import '../../core/dominio/categorias.dart';
import '../../core/dominio/cuentas.dart';
import '../../core/dominio/dinero.dart';
import '../../core/dominio/error.dart';
import '../../core/dominio/importar.dart';
import '../../core/l10n/l10n.dart';
import '../../shared/capital/fechas_texto.dart';
import '../../shared/capital/formulario.dart';
import '../../shared/capital/iconos.dart';
import '../../shared/capital/piezas.dart';
import '../../shared/theme/sc_colors.dart';
import '../../shared/theme/sc_tokens.dart';
import '../../shared/widgets/sub_header.dart';
import '../../shared/widgets/tarjeta_base.dart';

/// Lo que se decide de cada fila antes de guardarla.
class _Decision {
  _Decision(this.fila)
    : entra = !fila.duplicada && fila.anotada == null,
      categoria = fila.categoria;

  final FilaImportada fila;
  bool entra;
  bool invertir = false;
  int? categoria;

  int get monto => invertir ? -fila.monto : fila.monto;
}

/// Importar un extracto: elegir la cuenta y el archivo, revisar cada fila y guardar.
class ImportarScreen extends ConsumerStatefulWidget {
  const ImportarScreen({super.key});

  @override
  ConsumerState<ImportarScreen> createState() => _ImportarScreenState();
}

class _ImportarScreenState extends ConsumerState<ImportarScreen> {
  int? _cuenta;
  VistaPrevia? _vista;
  List<_Decision> _filas = <_Decision>[];
  bool _ocupado = false;

  Future<void> _elegir(int cuenta) async {
    final PlatformFile? f = await FilePicker.pickFile(type: FileType.any);
    final String? ruta = f?.path;
    if (f == null || ruta == null) return;
    final Uint8List bytes = await File(ruta).readAsBytes();
    if (!mounted) return;
    String? clave;
    while (mounted) {
      setState(() => _ocupado = true);
      try {
        final VistaPrevia v = await ref
            .read(appDatabaseProvider)
            .analizarExtracto(bytes, f.name, cuenta, clavePdf: clave);
        if (!mounted) return;
        setState(() {
          _vista = v;
          _filas = <_Decision>[for (final FilaImportada x in v.filas) _Decision(x)];
        });
        return;
      } on ErrorCapital catch (e) {
        if (!mounted) return;
        if (e.codigo != CodigoError.pideClave) {
          avisar(context, textoDeError(context.l10n, e));
          return;
        }
        final String? otra = await _pedirClave(fallo: clave != null);
        if (otra == null) return;
        clave = otra;
      } on Object catch (e) {
        if (mounted) avisar(context, textoDeError(context.l10n, e));
        return;
      } finally {
        if (mounted) setState(() => _ocupado = false);
      }
    }
  }

  Future<String?> _pedirClave({required bool fallo}) async {
    final TextosCapitalImportar t = context.tc.importar;
    String clave = '';
    final bool? si = await showDialog<bool>(
      context: context,
      builder: (BuildContext d) => AlertDialog(
        title: Text(t.claveTitulo),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(t.claveTexto),
              const SizedBox(height: ScSpace.l),
              TextField(
                autofocus: true,
                obscureText: true,
                enableSuggestions: false,
                autocorrect: false,
                decoration: InputDecoration(
                  labelText: t.clave,
                  errorText: fallo ? t.claveMal : null,
                  errorMaxLines: 3,
                ),
                onChanged: (String v) => clave = v,
                onSubmitted: (_) => Navigator.of(d).pop(true),
              ),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.of(d).pop(false), child: Text(d.l10n.commonCancel)),
          FilledButton(onPressed: () => Navigator.of(d).pop(true), child: Text(t.abrir)),
        ],
      ),
    );
    return si ?? false ? clave : null;
  }

  Future<void> _guardar() async {
    setState(() => _ocupado = true);
    int n = 0;
    final bool bien = await intentar(context, () async {
      n = await ref.read(appDatabaseProvider).confirmarExtracto(_vista!, <Eleccion>[
        for (final _Decision d in _filas)
          if (d.entra) Eleccion(d.fila, categoria: d.categoria, invertir: d.invertir),
      ]);
    });
    if (!mounted) return;
    setState(() => _ocupado = false);
    if (!bien) return;
    unawaited(HapticFeedback.mediumImpact());
    avisar(context, context.tc.importar.hecho(n));
    context.canPop() ? context.pop() : context.go('/movimientos');
  }

  @override
  Widget build(BuildContext context) {
    final TextosCapitalImportar t = context.tc.importar;
    final VistaPrevia? v = _vista;
    final int n = _filas.where((_Decision d) => d.entra).length;
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SubHeader(title: t.titulo, fallbackRoute: '/movimientos'),
            Expanded(child: v == null ? _inicio(context, t) : _revision(context, t, v)),
            if (v != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  children: <Widget>[
                    TextButton(
                      onPressed: _ocupado ? null : () => setState(() => _vista = null),
                      child: Text(t.descartar),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        onPressed: _ocupado || n == 0 ? null : () => unawaited(_guardar()),
                        child: Text(t.confirmar(n), textAlign: TextAlign.center),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _inicio(BuildContext context, TextosCapitalImportar t) => ListView(
    padding: const EdgeInsets.only(bottom: 32),
    children: <Widget>[
      Leido<List<CuentaConSaldo>>(
        cuentasProvider,
        builder: (BuildContext context, List<CuentaConSaldo> todas) {
          final Map<int, String> cuentas = <int, String>{
            for (final CuentaConSaldo c in todas)
              if (!c.fila.archived) c.fila.id: c.fila.name,
          };
          if (cuentas.isEmpty) {
            return Vacio(
              icono: Icons.account_balance_outlined,
              texto: context.l10n.capSinCuentas,
              accion: context.tc.cuentas.nueva,
              alTocar: () => context.go('/mas/cuentas'),
            );
          }
          final int cuenta = cuentas.containsKey(_cuenta) ? _cuenta! : cuentas.keys.first;
          return TarjetaBase(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: InsigniaIcono(icono: Icons.file_download_outlined, tamano: 52),
                ),
                const SizedBox(height: ScSpace.l),
                Text(context.l10n.capImportarTexto, style: context.type.body),
                const SizedBox(height: ScSpace.l),
                CampoOpcion<int>(
                  etiqueta: t.cuenta,
                  opciones: cuentas,
                  valor: cuenta,
                  alElegir: (int c) => setState(() => _cuenta = c),
                ),
                const SizedBox(height: ScSpace.l),
                FilledButton.icon(
                  onPressed: _ocupado ? null : () => unawaited(_elegir(cuenta)),
                  icon: _ocupado
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        )
                      : const Icon(Icons.folder_open_rounded, size: 20),
                  label: Text(t.elegir),
                ),
              ],
            ),
          );
        },
      ),
    ],
  );

  Widget _revision(BuildContext context, TextosCapitalImportar t, VistaPrevia v) {
    final Map<int, Categoria> categorias = <int, Categoria>{
      for (final CategoriaConUso c
          in ref.watch(categoriasProvider).value ?? const <CategoriaConUso>[])
        c.fila.id: c.fila,
    };
    final String moneda =
        (ref.watch(cuentasProvider).value ?? const <CuentaConSaldo>[])
            .where((CuentaConSaldo c) => c.fila.id == v.cuenta)
            .firstOrNull
            ?.fila
            .currency ??
        monedaPrincipal;
    final bool todas = _filas.every((_Decision d) => d.entra || d.fila.duplicada);
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: _filas.length + 1,
      itemBuilder: (BuildContext context, int i) {
        if (i == 0) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(t.vista(_filas.length, v.archivo), style: context.type.body),
                if (v.ignoradas > 0) Text(t.ignoradas(v.ignoradas), style: context.type.caption),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  children: <Widget>[
                    TextButton(
                      onPressed: () => setState(() {
                        for (final _Decision d in _filas) {
                          d.entra = !todas && !d.fila.duplicada;
                        }
                      }),
                      child: Text(todas ? t.ninguna : t.todas),
                    ),
                    TextButton(
                      onPressed: () => setState(() {
                        for (final _Decision d in _filas) {
                          d.invertir = !d.invertir;
                        }
                      }),
                      child: Text(t.invertirTodo),
                    ),
                  ],
                ),
              ],
            ),
          );
        }
        final _Decision d = _filas[i - 1];
        return _FilaRevision(
          d,
          moneda: moneda,
          categorias: categorias,
          alCambiar: () => setState(() {}),
        );
      },
    );
  }
}

class _FilaRevision extends StatelessWidget {
  const _FilaRevision(
    this.d, {
    required this.moneda,
    required this.categorias,
    required this.alCambiar,
  });

  final _Decision d;
  final String moneda;
  final Map<int, Categoria> categorias;
  final VoidCallback alCambiar;

  @override
  Widget build(BuildContext context) {
    final ScColors c = context.sc;
    final TextosCapitalImportar t = context.tc.importar;
    final FilaImportada f = d.fila;
    final String tipo = d.monto > 0 ? 'income' : 'expense';
    final Categoria? cat = categorias[d.categoria];
    final bool vale = cat?.kind == tipo;
    return Opacity(
      opacity: d.entra ? 1 : 0.6,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 12, 4),
        child: Row(
          children: <Widget>[
            Checkbox(
              value: d.entra,
              semanticLabel: f.descripcion,
              onChanged: f.duplicada
                  ? null
                  : (bool? v) {
                      d.entra = v ?? false;
                      alCambiar();
                    },
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(f.descripcion, style: context.type.label),
                  const SizedBox(height: 2),
                  Text(
                    <String>[
                      context.fechaCorta(f.fecha),
                      if (f.duplicada) t.yaEstaba,
                      if (f.anotada != null) t.anotada(f.anotada!),
                    ].join(' · '),
                    style: context.type.caption.copyWith(
                      color: f.duplicada || f.anotada != null ? c.warning : null,
                    ),
                  ),
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      alignment: AlignmentDirectional.centerStart,
                    ),
                    onPressed: f.duplicada
                        ? null
                        : () async {
                            final (int?,)? v = await elegirDe<int?>(
                              context,
                              titulo: context.tc.comun.categoria,
                              valor: vale ? d.categoria : null,
                              opciones: <int?, String>{
                                null: context.tc.comun.sinCategoria,
                                for (final Categoria x in categorias.values)
                                  if (x.kind == tipo && !x.archived) x.id: x.name,
                              },
                              iconos: (int? id) => iconoDe(categorias[id]?.icon),
                            );
                            if (v == null) return;
                            d.categoria = v.$1;
                            alCambiar();
                          },
                    icon: Icon(iconoDe(vale ? cat?.icon : null), size: 18),
                    label: Text(vale ? cat!.name : context.tc.comun.sinCategoria),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              dinero(d.monto, moneda, signo: true, siempre: true),
              style: context.type.label.copyWith(color: d.monto > 0 ? c.success : c.text),
            ),
            IconButton(
              tooltip: t.invertir,
              onPressed: f.duplicada
                  ? null
                  : () {
                      d.invertir = !d.invertir;
                      alCambiar();
                    },
              icon: const Icon(Icons.swap_vert_rounded, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}
