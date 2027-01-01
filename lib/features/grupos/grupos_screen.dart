import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import '../../core/datos.dart';
import '../../core/dominio/dinero.dart';
import '../../core/dominio/fechas.dart';
import '../../core/dominio/grupos.dart';
import '../../core/l10n/l10n.dart';
import '../../shared/capital/fechas_texto.dart';
import '../../shared/capital/formulario.dart';
import '../../shared/capital/piezas.dart';
import '../../shared/theme/sc_colors.dart';
import '../../shared/theme/sc_tokens.dart';
import '../../shared/widgets/section_head.dart';
import '../../shared/widgets/tarjeta_base.dart';
import '../../shared/widgets/top_bar.dart';
import '../cuaderno/recibos.dart';

IconData _iconoGrupo(String tipo) => switch (tipo) {
  'trip' => Icons.luggage_outlined,
  'home' => Icons.home_outlined,
  _ => Icons.local_activity_outlined,
};

/// Gastos compartidos: quién pagó qué y quién le debe a quién.
class GruposScreen extends ConsumerWidget {
  const GruposScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextosCapitalGrupos t = context.tc.grupos;
    final AppDatabase db = ref.read(appDatabaseProvider);
    return PantallaModulo(
      titulo: t.titulo,
      clave: 'grupos',
      accion: TopBarAction(
        icon: Icons.add_rounded,
        tooltip: t.nuevo,
        onPressed: () => unawaited(_formGrupo(context, db)),
      ),
      children: <Widget>[
        Leido<List<GrupoConCuentas>>(
          gruposProvider,
          builder: (BuildContext context, List<GrupoConCuentas> v) => v.isEmpty
              ? Vacio(
                  icono: Icons.group_outlined,
                  texto: '${t.sub} ${t.vacio}',
                  accion: t.nuevo,
                  alTocar: () => unawaited(_formGrupo(context, db)),
                )
              : TarjetaFilas(
                  filas: <Widget>[
                    for (final GrupoConCuentas g in v)
                      FilaDinero(
                        icono: _iconoGrupo(g.fila.kind),
                        titulo: g.fila.name,
                        detalle: g.cerrado
                            ? t.cerrado
                            : '${context.l10n.capNPersonas(g.integrantes.length)} · ${dinero(g.total, g.fila.currency)}',
                        cifra: dinero(g.miSaldo, g.fila.currency, signo: true),
                        tonoCifra: g.miSaldo == 0
                            ? null
                            : g.miSaldo > 0
                            ? context.sc.success
                            : context.sc.danger,
                        alTocar: () => unawaited(
                          Navigator.of(context).push<void>(
                            MaterialPageRoute<void>(builder: (_) => GrupoScreen(g.fila.id)),
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

Future<bool> _formGrupo(BuildContext context, AppDatabase db) {
  final TextosCapital tc = context.tc;
  String nombre = '', tipo = 'trip', moneda = monedaPrincipal, otros = '';
  List<String> lista() => otros
      .split(RegExp(r'[\n,;]'))
      .map((String s) => s.trim())
      .where((String s) => s.isNotEmpty)
      .toList();
  return mostrarFormulario(
    context,
    titulo: tc.grupos.nuevo,
    listo: () => nombre.trim().isNotEmpty && lista().isNotEmpty,
    campos: (BuildContext context, StateSetter cambiar) => <Widget>[
      CampoTexto(
        etiqueta: tc.comun.nombre,
        valor: nombre,
        maximo: 60,
        foco: true,
        alCambiar: (String v) => cambiar(() => nombre = v),
      ),
      Segmentos<String>(
        opciones: tc.grupos.tipos,
        valor: tipo,
        alElegir: (String v) => cambiar(() => tipo = v),
      ),
      CampoMoneda(valor: moneda, alElegir: (String v) => cambiar(() => moneda = v)),
      CampoTexto(
        etiqueta: tc.grupos.integrantes,
        ayuda: tc.grupos.integrantesAyuda,
        valor: otros,
        lineas: 5,
        mayusculas: TextCapitalization.words,
        alCambiar: (String v) => cambiar(() => otros = v),
      ),
    ],
    alGuardar: () => db.crearGrupo(nombre, moneda, tipo, lista(), tc.grupos.yo),
  );
}

class GrupoScreen extends ConsumerWidget {
  const GrupoScreen(this.id, {super.key});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextosCapital tc = context.tc;
    final TextosCapitalGrupos t = tc.grupos;
    final ScColors c = context.sc;
    final AppDatabase db = ref.read(appDatabaseProvider);
    final GrupoConCuentas? g = (ref.watch(gruposProvider).value ?? const <GrupoConCuentas>[])
        .where((GrupoConCuentas x) => x.fila.id == id)
        .firstOrNull;
    if (g == null) {
      return PantallaModulo(titulo: t.titulo, clave: 'grupo-$id', children: const <Widget>[]);
    }
    final String m = g.fila.currency;
    String frase(Transferencia x) {
      final Integrante? de = g.integrante(x.de), para = g.integrante(x.para);
      return de?.isMe ?? false
          ? t.teTocaPagar(para?.name ?? '')
          : para?.isMe ?? false
          ? t.teTocaRecibir(de?.name ?? '')
          : t.transferencia(de?.name ?? '', para?.name ?? '');
    }

    return PantallaModulo(
      titulo: g.fila.name,
      clave: 'grupo-$id',
      accion: TopBarAction(
        icon: Icons.share_outlined,
        tooltip: context.l10n.capCompartir,
        onPressed: () =>
            unawaited(intentar(context, () => compartirTexto(_resumen(g, tc, context.l10n)))),
      ),
      children: <Widget>[
        TarjetaBase(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Cifra(rotulo: tc.comun.total, valor: dinero(g.total, m), grande: true),
              const SizedBox(height: ScSpace.l),
              if (!g.cerrado)
                FilledButton.icon(
                  onPressed: () => unawaited(_formGasto(context, db, g)),
                  icon: const Icon(Icons.add_rounded, size: 20),
                  label: Text(t.gasto),
                )
              else
                Text(t.cerrado, style: context.type.label),
            ],
          ),
        ),
        SectionHead(title: t.paraSaldar),
        if (g.transferencias.isEmpty)
          Nota(t.enPaz, icono: Icons.check_circle_outline_rounded)
        else
          TarjetaFilas(
            filas: <Widget>[
              for (final Transferencia x in g.transferencias)
                FilaDinero(
                  icono: Icons.arrow_forward_rounded,
                  titulo: frase(x),
                  cifra: dinero(x.monto, m),
                ),
            ],
          ),
        SectionHead(title: t.integrantes),
        TarjetaFilas(
          filas: <Widget>[
            for (final IntegranteConSaldo i in g.integrantes)
              FilaDinero(
                icono: Icons.person_outline_rounded,
                titulo: i.fila.isMe ? t.yo : i.fila.name,
                detalle: '${t.pagado} ${dinero(i.pagado, m)} · ${t.leToca} ${dinero(i.leToca, m)}',
                cifra: dinero(i.saldo, m, signo: true),
                tonoCifra: i.saldo == 0 ? null : (i.saldo > 0 ? c.success : c.danger),
              ),
          ],
        ),
        SectionHead(title: t.gastos),
        if (g.gastos.isNotEmpty)
          TarjetaFilas(
            filas: <Widget>[
              for (final GastoGrupal x in g.gastos)
                FilaDinero(
                  icono: Icons.receipt_long_outlined,
                  titulo: x.description,
                  detalle:
                      '${context.fechaCorta(x.occurredOn)} · ${t.pago}: ${g.integrante(x.payerId)?.name ?? ''}',
                  cifra: dinero(x.amountMinor, m),
                  alTocar: () async {
                    if (await confirmar(
                          context,
                          titulo: tc.comun.eliminar,
                          mensaje: context.l10n.capBorrarConfirmar(x.description),
                        ) &&
                        context.mounted) {
                      await intentar(context, () => db.borrarGastoGrupal(x.id));
                    }
                  },
                ),
            ],
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, ScSpace.l, 20, 0),
          child: Wrap(
            spacing: 10,
            runSpacing: 8,
            children: <Widget>[
              if (!g.cerrado)
                OutlinedButton(
                  onPressed: () {
                    String nombre = '';
                    unawaited(
                      mostrarFormulario(
                        context,
                        titulo: t.agregarIntegrante,
                        listo: () => nombre.trim().isNotEmpty,
                        campos: (BuildContext context, StateSetter cambiar) => <Widget>[
                          CampoTexto(
                            etiqueta: tc.comun.nombre,
                            valor: nombre,
                            maximo: 60,
                            foco: true,
                            mayusculas: TextCapitalization.words,
                            alCambiar: (String v) => cambiar(() => nombre = v),
                          ),
                        ],
                        alGuardar: () => db.agregarIntegrante(id, nombre),
                      ),
                    );
                  },
                  child: Text(t.agregarIntegrante),
                ),
              OutlinedButton(
                onPressed: () => unawaited(intentar(context, () => db.cerrarGrupo(id, !g.cerrado))),
                child: Text(g.cerrado ? t.reabrir : t.cerrar),
              ),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: c.danger),
                onPressed: () async {
                  if (await confirmar(
                        context,
                        titulo: tc.comun.eliminar,
                        mensaje: context.l10n.capBorrarConfirmar(g.fila.name),
                      ) &&
                      context.mounted &&
                      await intentar(context, () => db.borrarGrupo(id)) &&
                      context.mounted) {
                    Navigator.of(context).pop();
                  }
                },
                child: Text(tc.comun.eliminar),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// El resumen del grupo para mandarlo por un chat.
String _resumen(GrupoConCuentas g, TextosCapital tc, AppLocalizations l10n) {
  final TextosCapitalGrupos t = tc.grupos;
  final String m = g.fila.currency;
  String nombre(int id) => g.integrante(id)?.name ?? '?';
  return <String>[
    '${g.fila.name} · ${tc.comun.total}: ${dinero(g.total, m)}',
    for (final IntegranteConSaldo i in g.integrantes)
      '- ${i.fila.name}: ${t.pagado} ${dinero(i.pagado, m)}, ${t.leToca} ${dinero(i.leToca, m)}',
    if (g.transferencias.isEmpty) t.enPaz else '${t.paraSaldar}:',
    for (final Transferencia x in g.transferencias)
      '- ${nombre(x.de)} → ${nombre(x.para)}: ${dinero(x.monto, m)}',
  ].join('\n');
}

Future<bool> _formGasto(BuildContext context, AppDatabase db, GrupoConCuentas g) {
  final TextosCapital tc = context.tc;
  final TextosCapitalGrupos t = tc.grupos;
  final String m = g.fila.currency;
  final Map<int, String> todos = <int, String>{
    for (final IntegranteConSaldo i in g.integrantes) i.fila.id: i.fila.isMe ? t.yo : i.fila.name,
  };
  String que = '', fecha = clave(hoy());
  int? monto;
  int pago = g.integrantes
      .firstWhere((IntegranteConSaldo i) => i.fila.isMe, orElse: () => g.integrantes.first)
      .fila
      .id;
  bool exactos = false;
  final Set<int> entre = todos.keys.toSet();
  final Map<int, int> partes = <int, int>{};
  int repartido() => partes.values.fold(0, (int a, int b) => a + b);
  return mostrarFormulario(
    context,
    titulo: t.gasto,
    listo: () =>
        que.trim().isNotEmpty &&
        (monto ?? 0) > 0 &&
        (exactos ? repartido() == monto : entre.isNotEmpty),
    campos: (BuildContext context, StateSetter cambiar) {
      final int falta = (monto ?? 0) - repartido();
      return <Widget>[
        CampoTexto(
          etiqueta: tc.comun.descripcion,
          valor: que,
          maximo: 120,
          foco: true,
          alCambiar: (String v) => cambiar(() => que = v),
        ),
        CampoDinero(
          etiqueta: tc.comun.monto,
          valor: monto,
          moneda: m,
          alCambiar: (int? v) => cambiar(() => monto = v),
        ),
        CampoOpcion<int>(
          etiqueta: t.pago,
          opciones: todos,
          valor: pago,
          alElegir: (int v) => cambiar(() => pago = v),
        ),
        CampoFecha(
          etiqueta: tc.comun.fecha,
          valor: fecha,
          alElegir: (String? v) => cambiar(() => fecha = v ?? fecha),
        ),
        Segmentos<bool>(
          opciones: <bool, String>{false: t.iguales, true: t.exactos},
          valor: exactos,
          alElegir: (bool v) => cambiar(() => exactos = v),
        ),
        if (exactos) ...<Widget>[
          for (final MapEntry<int, String> i in todos.entries)
            CampoDinero(
              key: ValueKey<int>(i.key),
              etiqueta: i.value,
              valor: partes[i.key],
              moneda: m,
              alCambiar: (int? v) =>
                  cambiar(() => v == null || v == 0 ? partes.remove(i.key) : partes[i.key] = v),
            ),
          if (falta != 0)
            Text(
              falta > 0 ? t.faltan(dinero(falta, m)) : t.sobran(dinero(-falta, m)),
              style: context.type.label.copyWith(color: context.sc.warning),
            ),
        ] else
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(t.entre, style: context.type.label),
              for (final MapEntry<int, String> i in todos.entries)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  value: entre.contains(i.key),
                  title: Text(i.value),
                  onChanged: (bool? v) =>
                      cambiar(() => v ?? false ? entre.add(i.key) : entre.remove(i.key)),
                ),
            ],
          ),
      ];
    },
    alGuardar: () => db.gastarEnGrupo(
      grupo: g.fila.id,
      pagador: pago,
      descripcion: que,
      monto: monto!,
      fecha: fecha,
      partes: exactos ? partes : const <int, int>{},
      entre: exactos ? const <int>[] : entre.toList(),
    ),
  );
}
