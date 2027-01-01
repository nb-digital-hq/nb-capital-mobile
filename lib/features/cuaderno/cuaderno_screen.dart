import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/widgets/profile_button.dart';
import '../../core/database/app_database.dart';
import '../../core/datos.dart';
import '../../core/dominio/cuaderno.dart';
import '../../core/dominio/dinero.dart';
import '../../core/dominio/fechas.dart';
import '../../core/dominio/perfil.dart';
import '../../core/l10n/l10n.dart';
import '../../core/navegacion/persistencia.dart';
import '../../core/platform/device_gateway.dart';
import '../../shared/capital/fechas_texto.dart';
import '../../shared/capital/formulario.dart';
import '../../shared/capital/piezas.dart';
import '../../shared/theme/sc_colors.dart';
import '../../shared/theme/sc_tokens.dart';
import '../../shared/widgets/progress_bar.dart';
import '../../shared/widgets/section_head.dart';
import '../../shared/widgets/tarjeta_base.dart';
import '../../shared/widgets/top_bar.dart';
import 'recibos.dart';

/// El Cuaderno: a quién se le presta o se le vende a cuotas, cuánto y cuándo paga.
class CuadernoScreen extends ConsumerStatefulWidget {
  const CuadernoScreen({super.key});

  @override
  ConsumerState<CuadernoScreen> createState() => _CuadernoScreenState();
}

class _CuadernoScreenState extends ConsumerState<CuadernoScreen> {
  bool _archivados = false;

  @override
  Widget build(BuildContext context) {
    final TextosCapital tc = context.tc;
    final TextosCapitalCuaderno t = tc.cuaderno;
    final AppDatabase db = ref.read(appDatabaseProvider);
    return ScrollPersistido(
      clave: 'cuaderno',
      builder: (BuildContext context, ScrollController control) => ListView(
        controller: control,
        padding: const EdgeInsets.only(bottom: 32),
        children: <Widget>[
          TopBar(
            title: t.titulo,
            large: true,
            leading: const ProfileButton(),
            trailing: TopBarAction(
              icon: Icons.person_add_alt_1_rounded,
              tooltip: t.nuevoCliente,
              onPressed: () => unawaited(_formCliente(context, db)),
            ),
          ),
          Leido<List<ClienteConSaldo>>(
            clientesProvider,
            builder: (BuildContext context, List<ClienteConSaldo> todos) {
              final List<ClienteConSaldo> v = <ClienteConSaldo>[
                for (final ClienteConSaldo c in todos)
                  if (_archivados || !c.fila.archived) c,
              ];
              if (todos.isEmpty) {
                return Vacio(
                  icono: Icons.menu_book_rounded,
                  texto: t.vacio,
                  accion: t.nuevoCliente,
                  alTocar: () => unawaited(_formCliente(context, db)),
                );
              }
              // Pesos y dólares no se suman: cada moneda lleva su total.
              final Map<String, int> total = <String, int>{};
              for (final ClienteConSaldo c in todos) {
                c.saldos.forEach((String m, int x) => total[m] = (total[m] ?? 0) + x);
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  TarjetaBase(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        if (total.isEmpty)
                          Cifra(
                            rotulo: t.totalPorCobrar,
                            valor: dinero(0, monedaPrincipal),
                            grande: true,
                          ),
                        for (final MapEntry<String, int> e in total.entries)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Cifra(
                              rotulo: t.totalPorCobrar,
                              valor: dinero(e.value, e.key),
                              grande: true,
                            ),
                          ),
                        const SizedBox(height: 6),
                        Text(t.sub, style: context.type.caption),
                      ],
                    ),
                  ),
                  SectionHead(title: t.clientes),
                  TarjetaFilas(
                    filas: <Widget>[
                      for (final ClienteConSaldo c in v)
                        FilaDinero(
                          icono: Icons.person_outline_rounded,
                          titulo: c.fila.name,
                          detalle: c.vencidas > 0 ? t.vencidas(c.vencidas) : t.alDia,
                          tono: c.vencidas > 0 ? context.sc.danger : null,
                          tonoDetalle: c.vencidas > 0 ? context.sc.danger : null,
                          cifra: c.saldos.isEmpty
                              ? null
                              : c.saldos.entries
                                    .map((MapEntry<String, int> e) => dinero(e.value, e.key))
                                    .join('\n'),
                          alTocar: () => unawaited(
                            Navigator.of(context).push<void>(
                              MaterialPageRoute<void>(builder: (_) => ClienteScreen(c.fila.id)),
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (todos.any((ClienteConSaldo c) => c.fila.archived))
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
            },
          ),
        ],
      ),
    );
  }
}

Future<bool> _formCliente(BuildContext context, AppDatabase db, {Cliente? cliente}) {
  final TextosCapital tc = context.tc;
  String nombre = cliente?.name ?? '', telefono = cliente?.phone ?? '';
  String notas = cliente?.notes ?? '';
  return mostrarFormulario(
    context,
    titulo: cliente == null ? tc.cuaderno.nuevoCliente : tc.cuaderno.editarCliente,
    listo: () => nombre.trim().isNotEmpty,
    campos: (BuildContext context, StateSetter cambiar) => <Widget>[
      CampoTexto(
        etiqueta: tc.comun.nombre,
        valor: nombre,
        maximo: 80,
        foco: cliente == null,
        mayusculas: TextCapitalization.words,
        alCambiar: (String v) => cambiar(() => nombre = v),
      ),
      CampoTexto(
        etiqueta: tc.cuaderno.telefono,
        valor: telefono,
        maximo: 30,
        teclado: TextInputType.phone,
        alCambiar: (String v) => telefono = v,
      ),
      CampoTexto(
        etiqueta: tc.comun.notas,
        valor: notas,
        maximo: 1000,
        lineas: 4,
        alCambiar: (String v) => notas = v,
      ),
    ],
    alGuardar: () => db.guardarCliente(nombre, telefono: telefono, notas: notas, id: cliente?.id),
    textoEliminar: cliente?.archived ?? false ? tc.comun.desarchivar : tc.comun.archivar,
    alEliminar: cliente == null ? null : () => db.archivarCliente(cliente.id, !cliente.archived),
  );
}

/// Los préstamos y ventas de una persona, con sus abonos y su calendario.
class ClienteScreen extends ConsumerWidget {
  const ClienteScreen(this.id, {super.key});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextosCapitalCuaderno t = context.tc.cuaderno;
    final AppDatabase db = ref.read(appDatabaseProvider);
    final ClienteConSaldo? c = (ref.watch(clientesProvider).value ?? const <ClienteConSaldo>[])
        .where((ClienteConSaldo x) => x.fila.id == id)
        .firstOrNull;
    final String telefono = c?.fila.phone ?? '';
    return PantallaModulo(
      titulo: c?.fila.name ?? '',
      clave: 'cliente-$id',
      accion: c == null
          ? null
          : TopBarAction(
              icon: Icons.edit_outlined,
              tooltip: t.editarCliente,
              onPressed: () => unawaited(_formCliente(context, db, cliente: c.fila)),
            ),
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
          child: Wrap(
            spacing: 10,
            runSpacing: 8,
            children: <Widget>[
              FilledButton.icon(
                onPressed: () => unawaited(_formAcuerdo(context, db, id)),
                icon: const Icon(Icons.add_rounded, size: 20),
                label: Text(t.nuevoAcuerdo),
              ),
              if (telefono.isNotEmpty)
                OutlinedButton.icon(
                  onPressed: () => unawaited(ref.read(deviceGatewayProvider).dial(telefono)),
                  icon: const Icon(Icons.call_outlined, size: 20),
                  label: Text(telefono),
                ),
            ],
          ),
        ),
        if ((c?.fila.notes ?? '').isNotEmpty) Nota(c!.fila.notes!),
        Leido<List<AcuerdoConAbonos>>(
          acuerdosProvider,
          builder: (BuildContext context, List<AcuerdoConAbonos> todos) {
            final List<AcuerdoConAbonos> v =
                <AcuerdoConAbonos>[
                  for (final AcuerdoConAbonos a in todos)
                    if (a.fila.clientId == id) a,
                ]..sort(
                  (AcuerdoConAbonos a, AcuerdoConAbonos b) => a.cerrado == b.cerrado
                      ? 0
                      : a.cerrado
                      ? 1
                      : -1,
                );
            return v.isEmpty
                ? Vacio(icono: Icons.receipt_long_outlined, texto: t.sinAcuerdos)
                : Column(children: <Widget>[for (final AcuerdoConAbonos a in v) _Acuerdo(a)]);
          },
        ),
      ],
    );
  }
}

Future<bool> _formAcuerdo(BuildContext context, AppDatabase db, int cliente) {
  final TextosCapital tc = context.tc;
  final TextosCapitalCuaderno t = tc.cuaderno;
  String tipo = 'loan', que = '', moneda = monedaPrincipal, inicio = clave(hoy());
  int? valor, interes, cuotas = 1, dias = 30;
  bool listo() => que.trim().isNotEmpty && (valor ?? 0) > 0 && (cuotas ?? 0) > 0 && (dias ?? 0) > 0;
  return mostrarFormulario(
    context,
    titulo: t.nuevoAcuerdo,
    listo: listo,
    campos: (BuildContext context, StateSetter cambiar) => <Widget>[
      Segmentos<String>(
        opciones: t.tipos,
        valor: tipo,
        alElegir: (String v) => cambiar(() => tipo = v),
      ),
      CampoTexto(
        etiqueta: t.queFue,
        valor: que,
        maximo: 120,
        foco: true,
        alCambiar: (String v) => cambiar(() => que = v),
      ),
      CampoMoneda(valor: moneda, alElegir: (String v) => cambiar(() => moneda = v)),
      CampoDinero(
        etiqueta: t.valor,
        valor: valor,
        moneda: moneda,
        alCambiar: (int? v) => cambiar(() => valor = v),
      ),
      EnLinea(
        CampoTasa(
          etiqueta: t.interes,
          bp: interes,
          alCambiar: (int? v) => cambiar(() => interes = v),
        ),
        CampoNumero(
          etiqueta: t.cuotas,
          valor: cuotas,
          cifras: 3,
          alCambiar: (int? v) => cambiar(() => cuotas = v),
        ),
      ),
      EnLinea(
        CampoNumero(
          etiqueta: t.cadaDias,
          valor: dias,
          cifras: 3,
          alCambiar: (int? v) => cambiar(() => dias = v),
        ),
        CampoFecha(
          etiqueta: t.primeraCuota,
          valor: inicio,
          alElegir: (String? v) => cambiar(() => inicio = v ?? inicio),
        ),
      ),
      if (listo())
        Cifra(rotulo: t.aCobrar, valor: dinero(conInteres(valor!, interes ?? 0), moneda)),
    ],
    alGuardar: () => db.crearAcuerdo(
      cliente: cliente,
      tipo: tipo,
      descripcion: que,
      total: valor!,
      moneda: moneda,
      interesBp: interes ?? 0,
      cuotas: cuotas!,
      cadaDias: dias!,
      inicio: inicio,
    ),
  );
}

class _Acuerdo extends ConsumerWidget {
  const _Acuerdo(this.a);

  final AcuerdoConAbonos a;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ScColors c = context.sc;
    final TextosCapital tc = context.tc;
    final TextosCapitalCuaderno t = tc.cuaderno;
    final AppDatabase db = ref.read(appDatabaseProvider);
    final Acuerdo f = a.fila;
    final String m = f.currency, dia = clave(hoy());
    final Cuota? proxima = a.proxima;
    final int vencidas = a.cerrado ? 0 : a.vencidas(dia);
    return TarjetaBase(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(f.description, style: context.text.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      '${t.tipos[f.kind]} · ${context.fechaCorta(f.startOn)}',
                      style: context.type.caption,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: ScSpace.s),
              Text(
                a.cerrado
                    ? t.saldado
                    : vencidas > 0
                    ? t.vencidas(vencidas)
                    : t.alDia,
                style: context.type.label.copyWith(color: vencidas > 0 ? c.danger : c.success),
              ),
            ],
          ),
          const SizedBox(height: ScSpace.l),
          Cifra(rotulo: tc.comun.saldo, valor: dinero(a.saldo, m), grande: true),
          const SizedBox(height: ScSpace.m),
          ScProgressBar(
            value: a.aCobrar == 0 ? 0 : (a.pagado / a.aCobrar).clamp(0, 1).toDouble(),
            color: c.success,
            semanticsLabel: tc.comun.pagado,
          ),
          const SizedBox(height: 6),
          Text(
            '${tc.comun.pagado}: ${dinero(a.pagado, m)} / ${dinero(a.aCobrar, m)}',
            style: context.type.caption,
          ),
          if (proxima != null && !a.cerrado)
            Padding(
              padding: const EdgeInsets.only(top: ScSpace.m),
              child: Text(
                '${t.cuota(proxima.numero)}: ${dinero(proxima.falta, m)} · '
                '${context.cuando(proxima.fecha)}',
                style: context.type.body.copyWith(color: c.text),
              ),
            ),
          const SizedBox(height: ScSpace.m),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: <Widget>[
              if (!a.cerrado)
                FilledButton(
                  onPressed: () => unawaited(_formAbono(context, db, a)),
                  child: Text(t.abonar),
                ),
              OutlinedButton.icon(
                onPressed: () => unawaited(_compartir(context, ref)),
                icon: const Icon(Icons.share_outlined, size: 18),
                label: Text(context.l10n.capRecibo),
              ),
            ],
          ),
          if (a.abonos.isNotEmpty)
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              shape: const Border(),
              title: Text('${t.abonos} (${a.abonos.length})', style: context.type.label),
              children: <Widget>[
                for (final Abono x in a.abonos)
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          <String>[
                            context.fechaCorta(x.paidOn),
                            if ((x.note ?? '').isNotEmpty) x.note!,
                          ].join(' · '),
                          style: context.type.body,
                        ),
                      ),
                      Text(dinero(x.amountMinor, m), style: context.type.label),
                      IconButton(
                        tooltip: tc.comun.eliminar,
                        icon: Icon(Icons.close_rounded, size: 18, color: c.text3),
                        onPressed: () async {
                          if (await confirmar(
                                context,
                                titulo: tc.comun.eliminar,
                                mensaje: context.l10n.capBorrarConfirmar(dinero(x.amountMinor, m)),
                              ) &&
                              context.mounted) {
                            await intentar(context, () => db.borrarAbono(x.id));
                          }
                        },
                      ),
                    ],
                  ),
              ],
            ),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            shape: const Border(),
            title: Text(t.calendario, style: context.type.label),
            children: <Widget>[
              for (final Cuota q in a.cuotas)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        !q.pendiente
                            ? Icons.check_circle_rounded
                            : q.fecha.compareTo(dia) < 0
                            ? Icons.error_rounded
                            : Icons.circle_outlined,
                        size: 18,
                        color: !q.pendiente
                            ? c.success
                            : q.fecha.compareTo(dia) < 0
                            ? c.danger
                            : c.text3,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${t.cuota(q.numero)} · ${context.fechaCorta(q.fecha)}'
                          '${q.pendiente && q.fecha.compareTo(dia) < 0 ? ' · ${t.vencida}' : ''}',
                          style: context.type.body,
                        ),
                      ),
                      Text(dinero(q.monto, m), style: context.type.label),
                    ],
                  ),
                ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  style: TextButton.styleFrom(foregroundColor: c.danger),
                  onPressed: () async {
                    if (await confirmar(
                          context,
                          titulo: tc.comun.eliminar,
                          mensaje: context.l10n.capBorrarConfirmar(f.description),
                        ) &&
                        context.mounted) {
                      await intentar(context, () => db.borrarAcuerdo(f.id));
                    }
                  },
                  child: Text(tc.comun.eliminar),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _compartir(BuildContext context, WidgetRef ref) async {
    final TextosCapital tc = context.tc;
    final AppLocalizations l10n = context.l10n;
    final (String,)? v = await elegirDe<String>(
      context,
      titulo: l10n.capRecibo,
      valor: null,
      opciones: <String, String>{
        'imagen': l10n.capReciboImagen,
        'pdf': l10n.capReciboPdf,
        'texto': l10n.capReciboTexto,
      },
      iconos: (String x) => switch (x) {
        'imagen' => Icons.image_outlined,
        'pdf' => Icons.picture_as_pdf_outlined,
        _ => Icons.notes_rounded,
      },
    );
    if (v == null || !context.mounted) return;
    await intentar(context, () async {
      final String yo = (await ref.read(appDatabaseProvider).perfil())?.name ?? l10n.appName;
      final String nombre = tc.cuaderno.reciboNombre(a.cliente);
      switch (v.$1) {
        case 'imagen':
          await compartirArchivo(
            await reciboEnImagen(a, yo, tc, l10n),
            nombre.replaceFirst(RegExp(r'\.pdf$'), '.png'),
          );
        case 'pdf':
          await compartirArchivo(await reciboEnPdf(a, yo, tc, l10n), nombre);
        default:
          await compartirTexto(reciboEnTexto(a, tc, l10n));
      }
    });
  }
}

Future<void> _formAbono(BuildContext context, AppDatabase db, AcuerdoConAbonos a) async {
  final TextosCapital tc = context.tc;
  int? monto = a.proxima?.falta ?? a.saldo;
  String fecha = clave(hoy()), nota = '';
  final bool hecho = await mostrarFormulario(
    context,
    titulo: '${tc.cuaderno.abonar} · ${a.cliente}',
    listo: () => (monto ?? 0) > 0,
    campos: (BuildContext context, StateSetter cambiar) => <Widget>[
      CampoDinero(
        etiqueta: tc.comun.monto,
        valor: monto,
        moneda: a.fila.currency,
        foco: true,
        ayuda: '${tc.comun.saldo}: ${dinero(a.saldo, a.fila.currency)}',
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
    alGuardar: () => db.abonar(a.fila.id, monto!, fecha, nota: nota),
  );
  if (hecho) unawaited(HapticFeedback.mediumImpact());
}
