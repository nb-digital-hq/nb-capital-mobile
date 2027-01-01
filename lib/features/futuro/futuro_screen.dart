import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import '../../core/datos.dart';
import '../../core/dominio/dinero.dart';
import '../../core/dominio/error.dart';
import '../../core/dominio/futuro.dart';
import '../../core/dominio/partida_futuro.dart';
import '../../core/dominio/plantillas_futuro.dart';
import '../../core/l10n/l10n.dart';
import '../../shared/capital/fechas_texto.dart';
import '../../shared/capital/formulario.dart';
import '../../shared/capital/iconos.dart';
import '../../shared/capital/lienzo.dart';
import '../../shared/capital/piezas.dart';
import '../../shared/theme/sc_colors.dart';
import '../../shared/theme/sc_tokens.dart';
import '../../shared/widgets/chip_pill.dart';
import '../../shared/widgets/section_head.dart';
import '../../shared/widgets/sheet.dart';
import '../../shared/widgets/tarjeta_base.dart';
import '../../shared/widgets/undo_snackbar.dart';
import 'cerca_futuro.dart';
import 'editor_decision.dart';
import 'linea_futuro.dart';

const Map<String, int> _mesesDeVista = <String, int>{'m12': 12, 'm36': 36, 'm60': 60, 'm120': 120};

/// «Tu futuro»: la historia de la persona sigue hacia delante y se le sueltan decisiones. La
/// línea se calcula aquí mismo para que se mueva mientras se arrastra.
class FuturoScreen extends ConsumerStatefulWidget {
  const FuturoScreen({super.key});

  @override
  ConsumerState<FuturoScreen> createState() => _FuturoScreenState();
}

class _FuturoScreenState extends ConsumerState<FuturoScreen> {
  // Se recuerda mientras la app está abierta, como la pestaña de un módulo.
  static String _ultimaVista = 'm36';
  static int _ultimoPlan = 1;

  late final AppDatabase _db = ref.read(appDatabaseProvider);
  final GlobalKey<LineaFuturoState> _linea = GlobalKey<LineaFuturoState>();
  String? _vista;
  int _plan = _ultimoPlan;
  bool _comparar = false;
  int? _mirando;
  int? _soltando;

  /// Lo que se está cambiando: la línea lo sigue antes de que llegue a la base.
  final Map<int, DecisionFutura> _vivas = <int, DecisionFutura>{};
  final Map<int, Timer> _relojes = <int, Timer>{};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final String? pedida = GoRouterState.of(context).uri.queryParameters['vista'];
    _vista ??= context.tx.futuro.vistas.containsKey(pedida) ? pedida : _ultimaVista;
  }

  @override
  void dispose() {
    for (final int id in _relojes.keys.toList()) {
      unawaited(_guardar(id));
    }
    super.dispose();
  }

  void _cambiar(DecisionFutura d) {
    final int id = d.id!;
    setState(() => _vivas[id] = d);
    _relojes.remove(id)?.cancel();
    _relojes[id] = Timer(const Duration(milliseconds: 450), () => unawaited(_guardar(id)));
  }

  Future<void> _guardar(int id) async {
    _relojes.remove(id)?.cancel();
    final DecisionFutura? d = _vivas[id];
    if (d == null) return;
    try {
      await _db.guardarDecision(d);
    } on ErrorCapital {
      // A medio escribir (un precio en blanco): se queda lo último que valía.
    }
  }

  List<DecisionFutura> _del(int plan, List<DecisionFutura> guardadas) => <DecisionFutura>[
    for (final DecisionFutura d in guardadas)
      if (d.plan == plan) _vivas[d.id] ?? d,
  ];

  Future<void> _soltar(PartidaFuturo p, String plantilla, int mes, int cuantas) async {
    final TextosExperienciasFuturo t = context.tx.futuro;
    if (cuantas >= decisionesPorPlan) return avisar(context, t.lleno);
    final DeudaFutura? deuda = p.deudas.firstOrNull;
    if (plantilla == 'prepay' && deuda == null) return avisar(context, t.sinDeudas);
    unawaited(HapticFeedback.mediumImpact());
    final DecisionFutura d = decisionNueva(
      plantilla,
      plan: _plan,
      empieza: sumarMeses(p.hoy, mes),
      ingreso: p.paraElMotor.ingreso,
      deuda: deuda == null ? null : (id: deuda.id, cuota: deuda.cuota),
    );
    int? id;
    if (!await intentar(context, () async => id = await _db.guardarDecision(d)) || !mounted) return;
    await _editar(p, d.con(id: () => id), deEjemplo: true);
  }

  Future<void> _editar(PartidaFuturo p, DecisionFutura d, {bool deEjemplo = false}) async {
    final int meses = _mesesDeVista[_vista] ?? 36;
    final bool quitar =
        await mostrarHojaMenu<bool>(
          context,
          builder: (_) => EditorDecision(
            decision: d,
            partida: p,
            deEjemplo: deEjemplo,
            alCambiar: _cambiar,
            alCalcular: (DecisionFutura x) {
              final List<DecisionFutura> todas = _del(
                _plan,
                ref.read(decisionesProvider).value ?? const <DecisionFutura>[],
              );
              return _resumen(p, <DecisionFutura>[
                ...todas.where((DecisionFutura o) => o.id != x.id),
                x,
              ], meses);
            },
          ),
        ) ??
        false;
    if (!quitar) return;
    final DecisionFutura antes = _vivas[d.id] ?? d;
    _relojes.remove(d.id)?.cancel();
    _vivas.remove(d.id);
    if (!mounted || !await intentar(context, () => _db.borrarDecision(d.id!)) || !mounted) return;
    showUndoSnackBar(
      context,
      message: context.tx.futuro.quitada,
      onUndo: () => unawaited(_db.guardarDecision(antes.con(id: () => null))),
    );
  }

  Futuro _proyectar(PartidaFuturo p, List<DecisionFutura> d, int meses) => proyectar(
    p.paraElMotor,
    <Decision>[for (final DecisionFutura x in d) ?x.paraElMotor(p.hoy)],
    meses,
  );

  /// La frase del final y lo que cambia frente a no hacer nada, para la hoja de una decisión.
  ({String frase, String cambio, bool malo}) _resumen(
    PartidaFuturo p,
    List<DecisionFutura> d,
    int meses,
  ) {
    final TextosExperienciasFuturo t = context.tx.futuro;
    final Futuro f = _proyectar(p, d, meses);
    return (
      frase: t.resumen(
        context.mesYAno(sumarMeses(p.hoy, meses)),
        dinero(estimado(f.puntos.last.aMano), p.moneda),
      ),
      cambio: _diferencia(
        t,
        f.puntos.last.aMano - _proyectar(p, const <DecisionFutura>[], meses).puntos.last.aMano,
        p.moneda,
      ),
      malo: f.hitos.any((HitoFuturo h) => h.tipo == TipoHito.faltaDinero),
    );
  }

  static String _diferencia(TextosExperienciasFuturo t, int exacto, String moneda) {
    final int n = aproximado(exacto);
    return n == 0
        ? t.diferenciaIgual
        : n > 0
        ? t.diferenciaMas(dinero(n, moneda))
        : t.diferenciaMenos(dinero(-n, moneda));
  }

  Future<void> _copiarAlOtro(List<DecisionFutura> guardadas) async {
    final int hacia = _plan == 1 ? 2 : 1;
    final List<DecisionFutura> suyas = _del(_plan, guardadas);
    final int caben = decisionesPorPlan - _del(hacia, guardadas).length;
    final String lleno = context.tx.futuro.lleno;
    final bool bien = await intentar(context, () async {
      for (final DecisionFutura d in suyas.take(caben)) {
        await _db.guardarDecision(d.con(id: () => null, plan: hacia));
      }
    });
    if (!mounted || !bien) return;
    if (suyas.length > caben) avisar(context, lleno);
    setState(() => _comparar = true);
  }

  Future<void> _supuestos(PartidaFuturo p) async {
    final TextosExperienciasFuturo t = context.tx.futuro;
    final SupuestosFuturo s = p.supuestos;
    int? ingreso = s.ingreso ?? p.ingreso, gasto = s.gasto ?? p.gasto;
    int? variacion = s.variacion ?? estimado(p.variacion), rinde = s.rendimientoBp;
    final int cuotas = p.deudas.fold(0, (int n, DeudaFutura d) => n + d.cuota);
    // Lo que coincide con la historia no se fija: seguirá cambiando con ella.
    int? propio(int? v, int historia) => v == historia ? null : v;
    await mostrarFormulario(
      context,
      titulo: t.supuestos,
      campos: (BuildContext context, StateSetter cambiar) => <Widget>[
        Text(
          p.mesesVistos > 0
              ? '${t.supuestosDe(p.mesesVistos)} ${t.supuestosSub}'
              : t.sinHistoriaDetalle,
          style: context.type.body,
        ),
        CampoDinero(
          etiqueta: t.ingreso,
          valor: ingreso,
          moneda: p.moneda,
          ayuda: propio(ingreso, p.ingreso) == null || p.mesesVistos == 0
              ? null
              : t.tuHistoria(dinero(p.ingreso, p.moneda)),
          alCambiar: (int? v) => cambiar(() => ingreso = v),
        ),
        CampoDinero(
          etiqueta: t.gasto,
          valor: gasto,
          moneda: p.moneda,
          ayuda: propio(gasto, p.gasto) == null || p.mesesVistos == 0
              ? null
              : t.tuHistoria(dinero(p.gasto, p.moneda)),
          alCambiar: (int? v) => cambiar(() => gasto = v),
        ),
        CampoDinero(
          etiqueta: t.variacion,
          valor: variacion,
          moneda: p.moneda,
          ayuda: propio(variacion, estimado(p.variacion)) == null || p.mesesVistos == 0
              ? null
              : t.tuHistoria(dinero(estimado(p.variacion), p.moneda)),
          alCambiar: (int? v) => cambiar(() => variacion = v),
        ),
        CampoTasa(etiqueta: t.rendimiento, bp: rinde, alCambiar: (int? v) => rinde = v),
        Text(
          <String>[
            if (cuotas > 0) t.cuotasAparte(dinero(cuotas, p.moneda)),
            t.enDineroDeHoy,
          ].join(' '),
          style: context.type.caption,
        ),
      ],
      alGuardar: () => _db.guardarSupuestos(
        SupuestosFuturo(
          ingreso: propio(ingreso, p.ingreso),
          gasto: propio(gasto, p.gasto),
          variacion: propio(variacion, estimado(p.variacion)),
          rendimientoBp: rinde ?? 0,
        ),
      ),
      textoEliminar: t.volverHistoria,
      alEliminar: s.deFabrica || p.mesesVistos == 0
          ? null
          : () => _db.guardarSupuestos(const SupuestosFuturo()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final TextosExperienciasFuturo t = context.tx.futuro;
    ref.listen(decisionesProvider, (_, AsyncValue<List<DecisionFutura>> v) {
      if (!v.hasValue) return;
      // Lo ya guardado vuelve a mandar desde la base.
      setState(() => _vivas.removeWhere((int id, _) => !_relojes.containsKey(id)));
    });
    final PartidaFuturo? p = ref.watch(partidaProvider).value;
    final bool vacia =
        p != null && p.mesesVistos == 0 && p.supuestos.ingreso == null && p.supuestos.gasto == null;
    return PantallaModulo(
      titulo: t.titulo,
      clave: 'futuro-${_vista == 'cerca' ? 'cerca' : 'linea'}',
      pestanas: vacia
          ? null
          : Segmentos<String>(
              opciones: t.vistas,
              valor: _vista!,
              alElegir: (String v) => setState(() => _vista = _ultimaVista = v),
            ),
      children: <Widget>[
        Leido<PartidaFuturo>(
          partidaProvider,
          builder: (BuildContext context, PartidaFuturo p) => vacia
              ? Vacio(
                  icono: Icons.timeline_rounded,
                  texto: '${t.sinHistoria}.\n${t.sinHistoriaDetalle}',
                  accion: t.escribirSupuestos,
                  alTocar: () => unawaited(_supuestos(p)),
                )
              : _vista == 'cerca'
              ? CercaFuturo(p)
              : _linear(context, p),
        ),
      ],
    );
  }

  Widget _linear(BuildContext context, PartidaFuturo p) {
    final ScColors c = context.sc;
    final TextosExperienciasFuturo t = context.tx.futuro;
    final List<DecisionFutura> guardadas =
        ref.watch(decisionesProvider).value ?? const <DecisionFutura>[];
    final int meses = _mesesDeVista[_vista]!;
    final List<DecisionFutura> lista = _del(_plan, guardadas);
    final Futuro elegido = _proyectar(p, lista, meses);
    final Futuro? igual = lista.any((DecisionFutura d) => d.activa)
        ? _proyectar(p, const <DecisionFutura>[], meses)
        : null;
    final Futuro? otro = _comparar
        ? _proyectar(p, _del(_plan == 1 ? 2 : 1, guardadas), meses)
        : null;
    final int? mirando = _soltando ?? _mirando;
    final PuntoFuturo punto = elegido.puntos[(mirando ?? meses).clamp(0, meses)];
    final HitoFuturo? falta = elegido.hitos
        .where((HitoFuturo h) => h.tipo == TipoHito.faltaDinero)
        .firstOrNull;
    String fecha(int mes) => context.mesYAno(sumarMeses(p.hoy, mes));
    String monto(int n) => dinero(estimado(n), p.moneda);
    String cerca(int n) => dinero(aproximado(n), p.moneda);

    final String frase = _soltando == null
        ? t.resumen(fecha(punto.mes), cerca(punto.aMano))
        : t.soltarAqui(fecha(_soltando!));
    final bool enFalta = mirando == null && falta != null;
    final String detalle = enFalta
        ? t.faltaria(fecha(falta.mes), cerca(elegido.puntos[falta.mes].aMano))
        : punto.alto > punto.bajo
        ? t.entre(cerca(punto.bajo), cerca(punto.alto))
        : '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (p.monedasSinTasa.isNotEmpty)
          Nota(t.monedasSinTasa(p.monedasSinTasa.join(', ')), icono: Icons.warning_amber_rounded),
        TarjetaBase(
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Semantics(
                liveRegion: mirando == null,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(frase, style: context.text.titleLarge),
                    const SizedBox(height: 6),
                    // Alto fijo de dos renglones: la gráfica no salta mientras se mira.
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: MediaQuery.textScalerOf(context).scale(36),
                      ),
                      child: Text(
                        detalle,
                        style: context.type.body.copyWith(color: enFalta ? c.danger : null),
                      ),
                    ),
                    if (igual != null)
                      Text(
                        _diferencia(t, punto.aMano - igual.puntos[punto.mes].aMano, p.moneda),
                        style: context.type.label,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: ScSpace.m),
              Wrap(
                spacing: ScSpace.s,
                runSpacing: ScSpace.s,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  for (final int n in const <int>[1, 2])
                    ChipPill(
                      label: t.planes['$n']!,
                      active: _plan == n,
                      onTap: () => setState(() => _plan = _ultimoPlan = n),
                    ),
                  ChipPill(
                    label: t.comparar,
                    icon: Icons.compare_arrows_rounded,
                    active: _comparar,
                    onTap: () => setState(() => _comparar = !_comparar),
                  ),
                ],
              ),
              const SizedBox(height: ScSpace.m),
              DragTarget<String>(
                onMove: (DragTargetDetails<String> d) {
                  final int? mes = _linea.currentState?.mesBajo(d.offset + const Offset(28, 28));
                  if (mes == _soltando) return;
                  unawaited(HapticFeedback.selectionClick());
                  setState(() => _soltando = mes);
                },
                onLeave: (_) => setState(() => _soltando = null),
                onAcceptWithDetails: (DragTargetDetails<String> d) {
                  final int mes = _soltando ?? 6;
                  setState(() => _soltando = null);
                  unawaited(_soltar(p, d.data, mes, lista.length));
                },
                builder: (_, _, _) => LineaFuturo(
                  key: _linea,
                  historia: p.historia,
                  hoy: p.hoy,
                  elegido: elegido,
                  igual: igual,
                  otro: otro,
                  moneda: p.moneda,
                  mirando: mirando,
                  alMirar: (int? m) => setState(() => _mirando = m),
                  alMover: (int id, int mes) => _cambiar(
                    lista
                        .firstWhere((DecisionFutura d) => d.id == id)
                        .con(empieza: sumarMeses(p.hoy, mes)),
                  ),
                  alTocar: (int id) =>
                      unawaited(_editar(p, lista.firstWhere((DecisionFutura d) => d.id == id))),
                  marcadores: <Marcador>[
                    for (final DecisionFutura d in lista)
                      if (d.activa)
                        (
                          id: d.id!,
                          mes: mesesEntre(p.hoy, d.empieza).clamp(1, mesesMaximos),
                          icono: iconoDePlantilla(plantillaDe(d)),
                          nombre: _nombrar(t, d),
                        ),
                  ],
                ),
              ),
              const SizedBox(height: ScSpace.s),
              _Leyenda(<(String, Color, _Trazo)>[
                if (p.historia.isNotEmpty) (t.leyenda['pasado']!, c.text2, _Trazo.linea),
                (t.leyenda['elegido']!, c.isFlat ? c.text : c.accent, _Trazo.linea),
                if (elegido.puntos.last.alto > elegido.puntos.last.bajo)
                  (
                    t.leyenda['franja']!,
                    (c.isFlat ? c.text : c.accent).withValues(alpha: 0.28),
                    _Trazo.franja,
                  ),
                if (igual != null) (t.leyenda['igual']!, c.text2, _Trazo.puntos),
                if (otro != null) (t.leyenda['otro']!, seriesDe(c)[c.isFlat ? 1 : 2], _Trazo.linea),
              ]),
            ],
          ),
        ),
        SectionHead(title: t.soltar, subtitle: t.soltarAyuda),
        _Paleta(alTocar: (String id) => unawaited(_soltar(p, id, 6, lista.length))),
        SectionHead(
          title: t.decisiones,
          actionLabel: lista.isEmpty ? null : t.copiarAlOtro,
          onAction: () => unawaited(_copiarAlOtro(guardadas)),
        ),
        if (lista.isEmpty)
          Nota('${t.sinDecisiones}. ${t.sinDecisionesDetalle}')
        else
          TarjetaFilas(
            filas: <Widget>[
              for (final DecisionFutura d in lista)
                _FilaDecision(
                  d,
                  nombre: _nombrar(t, d),
                  detalle: _resumenDe(t, d, monto),
                  cuando: fecha(mesesEntre(p.hoy, d.empieza)),
                  alTocar: () => unawaited(_editar(p, d)),
                  alEncender: (bool v) => _cambiar(d.con(activa: v)),
                ),
            ],
          ),
        TarjetaFilas(
          filas: <Widget>[
            FilaDinero(
              icono: Icons.tune_rounded,
              titulo: t.supuestos,
              detalle: t.supuestosResumen(monto(p.paraElMotor.ingreso), monto(p.paraElMotor.gasto)),
              alTocar: () => unawaited(_supuestos(p)),
            ),
          ],
        ),
        if (elegido.hitos.isNotEmpty) ...<Widget>[
          SectionHead(title: t.hitos),
          TarjetaFilas(
            filas: <Widget>[
              for (final HitoFuturo h in elegido.hitos)
                FilaDinero(
                  icono: switch (h.tipo) {
                    TipoHito.deudaPagada => Icons.task_alt_rounded,
                    TipoHito.sinDeudas => Icons.celebration_outlined,
                    TipoHito.faltaDinero => Icons.warning_amber_rounded,
                    TipoHito.seRecupera => Icons.trending_up_rounded,
                  },
                  tono: h.tipo == TipoHito.faltaDinero ? c.danger : c.success,
                  titulo: switch (h.tipo) {
                    TipoHito.deudaPagada => t.hito.deudaPagada(h.nombre ?? ''),
                    TipoHito.sinDeudas => t.hito.sinDeudas,
                    TipoHito.faltaDinero => t.hito.faltaDinero,
                    TipoHito.seRecupera => t.hito.seRecupera,
                  },
                  detalle: fecha(h.mes),
                ),
            ],
          ),
        ],
        const SizedBox(height: ScSpace.s),
        if (p.mesesVistos == 1) Nota(t.pocaHistoria),
        for (final String n in elegido.noBajan)
          Nota(t.noBajan(n), icono: Icons.warning_amber_rounded),
        if (elegido.intereses > 0) Nota(t.intereses(cerca(elegido.intereses))),
        Nota('${t.estimacion} ${t.enDineroDeHoy}'),
      ],
    );
  }
}

String _nombrar(TextosExperienciasFuturo t, DecisionFutura d) =>
    (d.titulo ?? '').isNotEmpty ? d.titulo! : t.plantillas[plantillaDe(d)]!;

String _resumenDe(TextosExperienciasFuturo t, DecisionFutura d, String Function(int) monto) {
  final TextosExperienciasFuturoResumenDecision r = t.resumenDecision;
  return switch (d.tipo) {
    'purchase' => r.compra(monto(d.precio)),
    'job' => r.trabajo(monto(d.ingreso)),
    'pause' => r.pausa(d.meses, porcentaje(d.parteBp, maximo: 0)),
    'cut' => r.menos(monto(d.mensual)),
    _ => <String>[
      if (d.unico > 0) r.unico(monto(d.unico)),
      if (d.mensual > 0) r.mensual(monto(d.mensual)),
    ].join(' · '),
  };
}

class _FilaDecision extends StatelessWidget {
  const _FilaDecision(
    this.d, {
    required this.nombre,
    required this.detalle,
    required this.cuando,
    required this.alTocar,
    required this.alEncender,
  });

  final DecisionFutura d;
  final String nombre;
  final String detalle;
  final String cuando;
  final VoidCallback alTocar;
  final ValueChanged<bool> alEncender;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: alTocar,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(ScSpace.l, 11, ScSpace.s, 11),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Opacity(
              opacity: d.activa ? 1 : 0.55,
              child: Row(
                children: <Widget>[
                  InsigniaIcono(icono: iconoDePlantilla(plantillaDe(d))),
                  const SizedBox(width: ScSpace.m),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(nombre, style: context.type.label.copyWith(fontSize: 14.5)),
                        const SizedBox(height: 3),
                        Text(detalle, style: context.type.caption.copyWith(color: context.sc.text)),
                        Text(cuando, style: context.type.caption),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Semantics(
            label: '${context.tx.futuro.activa}: $nombre',
            child: Switch(value: d.activa, onChanged: alEncender),
          ),
        ],
      ),
    ),
  );
}

/// Las decisiones que se pueden soltar: se tocan, o se mantienen y se llevan a la línea.
class _Paleta extends StatelessWidget {
  const _Paleta({required this.alTocar});

  final ValueChanged<String> alTocar;

  @override
  Widget build(BuildContext context) {
    final ScColors c = context.sc;
    final Map<String, String> nombres = context.tx.futuro.plantillas;
    return SizedBox(
      height: altoDePildoras(context),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: ScSpace.gutter),
        itemCount: plantillas.length,
        separatorBuilder: (_, _) => const SizedBox(width: ScSpace.s),
        itemBuilder: (BuildContext context, int i) {
          final String id = plantillas[i].id;
          return LongPressDraggable<String>(
            data: id,
            delay: const Duration(milliseconds: 260),
            dragAnchorStrategy: (_, _, _) => const Offset(28, 28),
            feedback: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: c.isFlat ? c.bg : c.accent,
                border: c.isFlat ? Border.all(color: c.text, width: 2) : null,
              ),
              child: Icon(iconoDePlantilla(id), color: c.isFlat ? c.text : c.ink),
            ),
            child: Center(
              child: ChipPill(
                label: nombres[id]!,
                icon: iconoDePlantilla(id),
                onTap: () => alTocar(id),
              ),
            ),
          );
        },
      ),
    );
  }
}

enum _Trazo { linea, puntos, franja }

class _Leyenda extends StatelessWidget {
  const _Leyenda(this.entradas);

  final List<(String, Color, _Trazo)> entradas;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 14,
    runSpacing: 4,
    children: <Widget>[
      for (final (String texto, Color color, _Trazo trazo) in entradas)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox(
              width: 18,
              height: 10,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  for (int i = 0; i < (trazo == _Trazo.puntos ? 3 : 1); i++)
                    Container(
                      width: trazo == _Trazo.puntos ? 4 : 18,
                      height: trazo == _Trazo.franja ? 10 : 3,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Flexible(child: Text(texto, style: context.type.caption)),
          ],
        ),
    ],
  );
}
