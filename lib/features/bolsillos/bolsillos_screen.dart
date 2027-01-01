import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import '../../core/datos.dart';
import '../../core/dominio/bolsillos.dart';
import '../../core/dominio/dinero.dart';
import '../../core/l10n/l10n.dart';
import '../../shared/capital/formulario.dart';
import '../../shared/capital/iconos.dart';
import '../../shared/capital/piezas.dart';
import '../../shared/theme/sc_colors.dart';
import '../../shared/theme/sc_tokens.dart';
import '../../shared/widgets/extremos.dart';
import '../../shared/widgets/progress_bar.dart';
import '../../shared/widgets/section_head.dart';
import '../../shared/widgets/tarjeta_base.dart';
import '../../shared/widgets/top_bar.dart';

/// Bolsillos: cada peso con un trabajo.
class BolsillosScreen extends ConsumerWidget {
  const BolsillosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextosCapital tc = context.tc;
    final TextosCapitalBolsillos t = tc.bolsillos;
    final AppDatabase db = ref.read(appDatabaseProvider);
    final String m = monedaPrincipal;
    final int libre = ref.watch(porAsignarProvider).value ?? 0;
    final List<SugerenciaBolsillo> sugerencias =
        ref.watch(sugerenciasProvider).value ?? const <SugerenciaBolsillo>[];
    return PantallaModulo(
      titulo: t.titulo,
      clave: 'bolsillos',
      accion: TopBarAction(
        icon: Icons.add_rounded,
        tooltip: t.nuevo,
        onPressed: () => unawaited(formBolsillo(context, db)),
      ),
      children: <Widget>[
        Leido<List<BolsilloConUso>>(
          bolsillosProvider,
          builder: (BuildContext context, List<BolsilloConUso> todos) {
            final List<BolsilloConUso> v = <BolsilloConUso>[
              for (final BolsilloConUso b in todos)
                if (!b.fila.archived) b,
            ];
            final List<BolsilloConUso> archivados = <BolsilloConUso>[
              for (final BolsilloConUso b in todos)
                if (b.fila.archived) b,
            ];
            if (v.isEmpty && archivados.isEmpty) {
              return Vacio(
                icono: Icons.savings_outlined,
                texto: '${t.sub} ${t.vacio}',
                accion: t.nuevo,
                alTocar: () => unawaited(formBolsillo(context, db)),
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                TarjetaBase(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Cifra(
                        rotulo: t.porAsignar,
                        valor: dinero(libre, m),
                        grande: true,
                        tono: libre < 0 ? context.sc.danger : null,
                      ),
                      const SizedBox(height: 8),
                      Text(t.porAsignarSub, style: context.type.caption),
                      const SizedBox(height: ScSpace.l),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: <Widget>[
                          FilledButton.icon(
                            onPressed: v.isEmpty
                                ? null
                                : () => unawaited(_mover(context, db, v, hacia: v.first.fila.id)),
                            icon: const Icon(Icons.swap_horiz_rounded, size: 20),
                            label: Text(t.mover),
                          ),
                          OutlinedButton(
                            onPressed: v.isEmpty ? null : () => unawaited(_nomina(context, ref, v)),
                            child: Text(t.reparto),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                for (final BolsilloConUso b in v)
                  _Bolsillo(b, alMover: () => unawaited(_mover(context, db, v, hacia: b.fila.id))),
                if (sugerencias.isNotEmpty) ...<Widget>[
                  SectionHead(title: t.sugerencias),
                  for (final SugerenciaBolsillo s in sugerencias)
                    TarjetaBase(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            t.sugerencia(
                              s.bolsillo.name,
                              dinero(s.bolsillo.monthlyTargetMinor, m),
                              dinero(s.metaSugerida, m),
                            ),
                            style: context.type.body,
                          ),
                          const SizedBox(height: ScSpace.m),
                          FilledButton.tonal(
                            onPressed: () => unawaited(
                              intentar(
                                context,
                                () => db.guardarBolsillo(
                                  nombre: s.bolsillo.name,
                                  tipo: s.bolsillo.kind,
                                  metaMensual: s.metaSugerida,
                                  icono: s.bolsillo.icon,
                                  acumula: s.bolsillo.rollover,
                                  id: s.bolsillo.id,
                                ),
                              ),
                            ),
                            child: Text(t.aplicar),
                          ),
                        ],
                      ),
                    ),
                ],
                if (archivados.isNotEmpty) ...<Widget>[
                  SectionHead(title: tc.perfil.archivadas),
                  TarjetaFilas(
                    filas: <Widget>[
                      for (final BolsilloConUso b in archivados)
                        FilaDinero(
                          icono: iconoDe(b.fila.icon, alterno: 'sobre'),
                          titulo: b.fila.name,
                          detalle: tc.comun.desarchivar,
                          alTocar: () => unawaited(
                            intentar(context, () => db.archivarBolsillo(b.fila.id, false)),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

class _Bolsillo extends ConsumerWidget {
  const _Bolsillo(this.b, {required this.alMover});

  final BolsilloConUso b;
  final VoidCallback alMover;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ScColors c = context.sc;
    final TextosCapitalBolsillos t = context.tc.bolsillos;
    final String m = monedaPrincipal;
    final Bolsillo f = b.fila;
    final int meta = f.monthlyTargetMinor;
    // En los de gasto importa lo que queda del mes; en los demás, lo que se ha juntado.
    final double parte = meta <= 0
        ? (f.balanceMinor > 0 ? 1 : 0)
        : (f.balanceMinor / meta).clamp(0, 1).toDouble();
    return TarjetaBase(
      onTap: () => unawaited(formBolsillo(context, ref.read(appDatabaseProvider), bolsillo: f)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              InsigniaIcono(icono: iconoDe(f.icon, alterno: 'sobre')),
              const SizedBox(width: ScSpace.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Extremos(
                      texto: f.name,
                      cifra: dinero(f.balanceMinor, m),
                      estilo: context.type.label.copyWith(fontSize: 15),
                      estiloCifra: context.type.metricS.copyWith(
                        letterSpacing: -0.3,
                        color: f.balanceMinor < 0 ? c.danger : c.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(t.tipos[f.kind] ?? '', style: context.type.caption),
                  ],
                ),
              ),
              IconButton(
                tooltip: t.mover,
                onPressed: alMover,
                icon: const Icon(Icons.swap_horiz_rounded, size: 22),
              ),
            ],
          ),
          const SizedBox(height: ScSpace.m),
          ScProgressBar(
            value: parte,
            color: f.balanceMinor < 0 ? c.danger : null,
            semanticsLabel: t.disponible,
          ),
          const SizedBox(height: 8),
          Text(
            <String>[
              if (meta > 0) '${t.metaMensual}: ${dinero(meta, m)}',
              if (f.kind == 'spending') '${t.gastadoMes}: ${dinero(b.gastadoMes, m)}',
            ].join(' · '),
            style: context.type.caption,
          ),
        ],
      ),
    );
  }
}

Future<bool> formBolsillo(BuildContext context, AppDatabase db, {Bolsillo? bolsillo}) {
  final TextosCapital tc = context.tc;
  String nombre = bolsillo?.name ?? '', tipo = bolsillo?.kind ?? 'spending';
  String icono = bolsillo?.icon ?? 'sobre';
  if (!iconosCapital.containsKey(icono)) icono = 'sobre';
  int? meta = bolsillo?.monthlyTargetMinor;
  bool acumula = bolsillo?.rollover ?? true;
  return mostrarFormulario(
    context,
    titulo: bolsillo == null ? tc.bolsillos.nuevo : tc.bolsillos.editar,
    listo: () => nombre.trim().isNotEmpty,
    campos: (BuildContext context, StateSetter cambiar) => <Widget>[
      CampoTexto(
        etiqueta: tc.comun.nombre,
        valor: nombre,
        maximo: 60,
        foco: bolsillo == null,
        alCambiar: (String v) => cambiar(() => nombre = v),
      ),
      CampoOpcion<String>(
        etiqueta: tc.movimientos.tipo,
        opciones: tc.bolsillos.tipos,
        valor: tipo,
        alElegir: (String v) => cambiar(() => tipo = v),
      ),
      CampoDinero(
        etiqueta: tc.bolsillos.metaMensual,
        valor: meta,
        moneda: monedaPrincipal,
        alCambiar: (int? v) => meta = v,
      ),
      CampoIcono(valor: icono, alElegir: (String v) => cambiar(() => icono = v)),
      CampoInterruptor(
        etiqueta: tc.bolsillos.acumula,
        valor: acumula,
        alCambiar: (bool v) => cambiar(() => acumula = v),
      ),
    ],
    alGuardar: () => db.guardarBolsillo(
      nombre: nombre,
      tipo: tipo,
      metaMensual: meta ?? 0,
      icono: icono,
      acumula: acumula,
      id: bolsillo?.id,
    ),
    textoEliminar: tc.comun.archivar,
    alEliminar: bolsillo == null ? null : () => db.archivarBolsillo(bolsillo.id, true),
  );
}

Future<bool> _mover(BuildContext context, AppDatabase db, List<BolsilloConUso> v, {int? hacia}) {
  final TextosCapitalBolsillos t = context.tc.bolsillos;
  final String m = monedaPrincipal;
  final Map<int?, String> opciones = <int?, String>{
    null: t.sinAsignar,
    for (final BolsilloConUso b in v)
      b.fila.id: '${b.fila.name} · ${dinero(b.fila.balanceMinor, m)}',
  };
  int? de, a = hacia, monto;
  return mostrarFormulario(
    context,
    titulo: t.mover,
    textoGuardar: t.mover,
    listo: () => (monto ?? 0) > 0 && de != a,
    campos: (BuildContext context, StateSetter cambiar) => <Widget>[
      CampoDinero(
        etiqueta: context.tc.comun.monto,
        valor: monto,
        moneda: m,
        foco: true,
        alCambiar: (int? x) => cambiar(() => monto = x),
      ),
      CampoOpcion<int?>(
        etiqueta: t.desde,
        opciones: opciones,
        valor: de,
        alElegir: (int? x) => cambiar(() => de = x),
      ),
      CampoOpcion<int?>(
        etiqueta: t.hacia,
        opciones: opciones,
        valor: a,
        alElegir: (int? x) => cambiar(() => a = x),
      ),
    ],
    alGuardar: () => db.moverDinero(de, a, monto!),
  );
}

/// Repartir lo recibido con las reglas de la persona, viendo antes cómo queda.
Future<void> _nomina(BuildContext context, WidgetRef ref, List<BolsilloConUso> v) async {
  final AppDatabase db = ref.read(appDatabaseProvider);
  final TextosCapitalBolsillos t = context.tc.bolsillos;
  final String m = monedaPrincipal;
  final List<_ReglaEditable> reglas = <_ReglaEditable>[
    for (final Regla r in await db.reglasDeNomina()) _ReglaEditable(r.bolsillo, r.modo, r.valor),
  ];
  if (!context.mounted) return;
  int? recibido;
  String nombre(int id) =>
      v.where((BolsilloConUso b) => b.fila.id == id).firstOrNull?.fila.name ?? '—';
  List<Regla> listas() => <Regla>[
    for (final _ReglaEditable r in reglas)
      Regla(r.bolsillo, r.modo, r.modo == 'remainder' ? 0 : r.valor),
  ];
  final bool hecho = await mostrarFormulario(
    context,
    titulo: t.reparto,
    textoGuardar: t.repartir,
    listo: () => (recibido ?? 0) > 0 && reglas.isNotEmpty,
    campos: (BuildContext context, StateSetter cambiar) {
      final List<ParteDeNomina> partes = repartir(recibido ?? 0, listas());
      return <Widget>[
        Text(t.repartoSub, style: context.type.body),
        CampoDinero(
          etiqueta: t.recibido,
          valor: recibido,
          moneda: m,
          alCambiar: (int? x) => cambiar(() => recibido = x),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(t.reglas, style: context.type.label),
            const SizedBox(height: 2),
            Text(t.reglasSub, style: context.type.caption),
          ],
        ),
        for (final _ReglaEditable r in reglas)
          Container(
            key: ObjectKey(r),
            padding: const EdgeInsets.only(bottom: 6),
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: CampoOpcion<int>(
                        etiqueta: context.tc.comun.bolsillo,
                        opciones: <int, String>{
                          for (final BolsilloConUso b in v) b.fila.id: b.fila.name,
                        },
                        valor: r.bolsillo,
                        alElegir: (int x) => cambiar(() => r.bolsillo = x),
                      ),
                    ),
                    IconButton(
                      tooltip: context.l10n.capQuitar,
                      onPressed: () => cambiar(() => reglas.remove(r)),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                EnLinea(
                  CampoOpcion<String>(
                    etiqueta: context.tc.movimientos.tipo,
                    opciones: t.modos,
                    valor: r.modo,
                    alElegir: (String x) => cambiar(() {
                      r
                        ..modo = x
                        ..valor = 0;
                    }),
                  ),
                  switch (r.modo) {
                    'fixed' => CampoDinero(
                      etiqueta: t.valor,
                      valor: r.valor == 0 ? null : r.valor,
                      moneda: m,
                      alCambiar: (int? x) => cambiar(() => r.valor = x ?? 0),
                    ),
                    'percent' => CampoTasa(
                      etiqueta: '%',
                      bp: r.valor == 0 ? null : r.valor,
                      alCambiar: (int? x) => cambiar(() => r.valor = x ?? 0),
                    ),
                    _ => const SizedBox.shrink(),
                  },
                ),
              ],
            ),
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: () => cambiar(
              () => reglas.add(
                _ReglaEditable(v[math.min(reglas.length, v.length - 1)].fila.id, 'percent', 1000),
              ),
            ),
            icon: const Icon(Icons.add_rounded, size: 20),
            label: Text(t.agregarRegla),
          ),
        ),
        if (partes.isNotEmpty && (recibido ?? 0) > 0)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(t.vistaPrevia, style: context.type.label),
              const SizedBox(height: 6),
              for (final ParteDeNomina p in partes)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Extremos(
                    texto: nombre(p.bolsillo),
                    cifra: dinero(p.monto, m),
                    estilo: context.type.body,
                    estiloCifra: context.type.label,
                  ),
                ),
            ],
          ),
      ];
    },
    alGuardar: () async {
      await db.guardarReglas(listas());
      await db.distribuirNomina(recibido!);
    },
  );
  if (hecho) unawaited(HapticFeedback.mediumImpact());
}

class _ReglaEditable {
  _ReglaEditable(this.bolsillo, this.modo, this.valor);

  int bolsillo;
  String modo;
  int valor;
}
