import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router/app_router.dart';
import '../../core/database/app_database.dart';
import '../../core/datos.dart';
import '../../core/dominio/bolsillos.dart';
import '../../core/dominio/categorias.dart';
import '../../core/dominio/cierre.dart';
import '../../core/dominio/dinero.dart';
import '../../core/dominio/futuro.dart';
import '../../core/dominio/movimientos.dart';
import '../../core/dominio/partida_futuro.dart';
import '../../core/dominio/suscripciones.dart';
import '../../core/l10n/l10n.dart';
import '../../shared/capital/fechas_texto.dart';
import '../../shared/capital/formulario.dart';
import '../../shared/capital/iconos.dart';
import '../../shared/capital/piezas.dart';
import '../../shared/theme/sc_colors.dart';
import '../../shared/theme/sc_tokens.dart';
import '../../shared/widgets/entrance.dart';
import '../../shared/widgets/extremos.dart';
import '../../shared/widgets/progress_bar.dart';
import '../../shared/widgets/tarjeta_base.dart';
import '../../shared/widgets/undo_snackbar.dart';

const Map<String, IconData> _iconos = <String, IconData>{
  'summary': Icons.insights_rounded,
  'categories': Icons.sell_outlined,
  'duplicates': Icons.content_copy_rounded,
  'subscriptions': Icons.repeat_rounded,
  'pockets': Icons.savings_outlined,
  'next': Icons.event_available_rounded,
};

/// El cierre del mes: seis pasos cortos y cada uno se resuelve ahí mismo. Se guarda por dónde
/// iba, no lleva rachas ni notas, y cerrar un mes no bloquea nada.
class CierreScreen extends ConsumerStatefulWidget {
  const CierreScreen({super.key});

  @override
  ConsumerState<CierreScreen> createState() => _CierreScreenState();
}

class _CierreScreenState extends ConsumerState<CierreScreen> {
  /// `null` es el mes que toca.
  String? _mes;
  String? _paso;
  bool _ocupado = false;

  AppDatabase get _db => ref.read(appDatabaseProvider);

  Future<void> _hacer(Future<void> Function() f) async {
    if (_ocupado) return;
    setState(() => _ocupado = true);
    await intentar(context, f);
    if (mounted) setState(() => _ocupado = false);
  }

  Future<void> _avanzar(Cierre d, String paso) async {
    final int i = pasosDelCierre.indexOf(paso);
    final bool ultimo = i == pasosDelCierre.length - 1;
    unawaited(ultimo ? HapticFeedback.mediumImpact() : HapticFeedback.selectionClick());
    // Al cerrarlo, «el mes que toca» pasa a ser otro: se queda en este para decir que quedó.
    if (ultimo) setState(() => _mes = d.mes);
    await _hacer(() async {
      await _db.marcarPasoDelCierre(d.mes, paso, true);
      if (ultimo) await _db.cerrarMes(d.mes, true);
      if (mounted) setState(() => _paso = ultimo ? null : pasosDelCierre[i + 1]);
    });
  }

  @override
  Widget build(BuildContext context) {
    final TextosExperienciasCierre t = context.tx.cierre;
    final Cierre? d = ref.watch(cierreProvider(_mes)).value;
    final String? paso = d == null || d.cerrado ? null : _pasoDe(d);
    return PantallaModulo(
      titulo: t.titulo,
      clave: 'cierre-${paso ?? ''}',
      accion: d == null || d.meses.length < 2
          ? null
          : TextButton.icon(
              onPressed: () => unawaited(_elegirMes(d)),
              icon: const Icon(Icons.expand_more_rounded, size: 20),
              iconAlignment: IconAlignment.end,
              label: Text(context.mesCorto(d.mes)),
            ),
      pestanas: paso == null || _vacio(d!)
          ? null
          : _Pasos(d, actual: paso, alElegir: (String p) => setState(() => _paso = p)),
      children: <Widget>[
        Leido<Cierre>(
          cierreProvider(_mes),
          builder: (BuildContext context, Cierre d) => d.cerrado
              ? _cerrado(context, d)
              : _vacio(d)
              ? Vacio(icono: Icons.event_available_rounded, texto: '${t.vacio}.\n${t.vacioDetalle}')
              : _contenido(context, d, _pasoDe(d)),
        ),
      ],
    );
  }

  static bool _vacio(Cierre d) => d.ingresos == 0 && d.gastos == 0 && d.sinCategoria.isEmpty;

  /// Al llegar a un mes se sigue por el primer paso sin ver.
  String _pasoDe(Cierre d) =>
      _paso ??
      pasosDelCierre.firstWhere(
        (String p) => !d.pasosHechos.contains(p),
        orElse: () => pasosDelCierre.first,
      );

  Future<void> _elegirMes(Cierre d) async {
    final (String,)? m = await elegirDe<String>(
      context,
      titulo: context.tx.cierre.mes,
      opciones: <String, String>{for (final String m in d.meses) m: _mayuscula(context.mesYAno(m))},
      valor: d.mes,
    );
    if (m == null || !mounted) return;
    setState(() {
      _mes = m.$1;
      _paso = null;
    });
  }

  Widget _cerrado(BuildContext context, Cierre d) {
    final TextosExperienciasCierre t = context.tx.cierre;
    final ScColors c = context.sc;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Entrance(
          index: 0,
          child: TarjetaBase(
            child: Column(
              children: <Widget>[
                const SizedBox(height: ScSpace.s),
                InsigniaIcono(icono: Icons.check_rounded, tono: c.success, tamano: 72),
                const SizedBox(height: ScSpace.l),
                Semantics(
                  header: true,
                  child: Text(
                    t.cerradoTitulo(_mayuscula(context.mesYAno(d.mes))),
                    textAlign: TextAlign.center,
                    style: context.text.headlineSmall,
                  ),
                ),
                const SizedBox(height: ScSpace.l),
                _Cifras(d),
                const SizedBox(height: ScSpace.l),
                Text(t.cerradoDetalle, textAlign: TextAlign.center, style: context.type.body),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(ScSpace.gutter, ScSpace.m, ScSpace.gutter, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              FilledButton.icon(
                onPressed: () => context.abrirModulo('futuro', vista: 'cerca'),
                icon: const Icon(Icons.timeline_rounded, size: 20),
                label: Text(t.verFuturo),
              ),
              TextButton(
                onPressed: _ocupado
                    ? null
                    : () => unawaited(_hacer(() => _db.cerrarMes(d.mes, false))),
                child: Text(t.reabrir),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _contenido(BuildContext context, Cierre d, String paso) {
    final TextosExperienciasCierre t = context.tx.cierre;
    final int i = pasosDelCierre.indexOf(paso);
    final bool ultimo = i == pasosDelCierre.length - 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(20, ScSpace.s, 20, ScSpace.s),
          child: Row(
            children: <Widget>[
              InsigniaIcono(icono: _iconos[paso]!, tamano: 48),
              const SizedBox(width: ScSpace.m),
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '${t.paso(i + 1, pasosDelCierre.length)} · '
                        '${_mayuscula(context.mesYAno(d.mes))}',
                        style: context.type.caption,
                      ),
                      Text(t.nombres[paso]!, style: context.text.titleLarge),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        AnimatedSwitcher(
          duration: ScMotion.of(context, ScMotion.standard),
          layoutBuilder: (Widget? actual, List<Widget> antes) =>
              Stack(alignment: Alignment.topCenter, children: <Widget>[...antes, ?actual]),
          child: Column(
            key: ValueKey<String>('${d.mes}$paso'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: switch (paso) {
              'categories' => _categorias(context, d),
              'duplicates' => _repetidos(context, d),
              'subscriptions' => _suscripciones(context, d),
              'pockets' => _bolsillos(context, d),
              'next' => _siguiente(context, d),
              _ => _comoTeFue(context, d),
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(ScSpace.gutter, ScSpace.l, ScSpace.gutter, 0),
          child: Row(
            children: <Widget>[
              if (i > 0) ...<Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => setState(() => _paso = pasosDelCierre[i - 1]),
                    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                    child: Text(t.anterior, textAlign: TextAlign.center),
                  ),
                ),
                const SizedBox(width: ScSpace.m),
              ],
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: _ocupado ? null : () => unawaited(_avanzar(d, paso)),
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                  child: Text(ultimo ? t.cerrar : t.siguiente, textAlign: TextAlign.center),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _nada(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: ScSpace.xl),
    child: Column(
      children: <Widget>[
        InsigniaIcono(icono: Icons.check_rounded, tono: context.sc.success, tamano: 56),
        const SizedBox(height: ScSpace.m),
        Text(context.tx.cierre.nadaPendiente, style: context.type.body),
      ],
    ),
  );

  Widget _texto(String t) => Padding(
    padding: const EdgeInsets.fromLTRB(20, ScSpace.xs, 20, ScSpace.s),
    child: Text(t, style: context.type.body),
  );

  List<Widget> _comoTeFue(BuildContext context, Cierre d) {
    final TextosExperienciasCierre t = context.tx.cierre;
    final int? dif = d.gastosAntes == null ? null : d.gastos - d.gastosAntes!;
    return <Widget>[
      TarjetaBase(child: _Cifras(d)),
      if (dif != null)
        _texto(
          dif == 0
              ? t.igualQueAntes
              : dif > 0
              ? t.masQueAntes(dinero(dif, d.moneda))
              : t.menosQueAntes(dinero(-dif, d.moneda)),
        ),
      TarjetaFilas(
        filas: <Widget>[
          FilaDinero(
            icono: Icons.water_rounded,
            titulo: t.verRio,
            detalle: context.tx.rio.titulo,
            alTocar: () => context.abrirModulo('rio', vista: d.mes.substring(0, 4)),
          ),
        ],
      ),
    ];
  }

  List<Widget> _categorias(BuildContext context, Cierre d) {
    final TextosExperienciasCierre t = context.tx.cierre;
    if (d.sinCategoria.isEmpty) return <Widget>[_nada(context)];
    final List<CategoriaConUso> todas =
        ref.watch(categoriasProvider).value ?? const <CategoriaConUso>[];
    Future<void> poner(SinCategoria g, int categoria) =>
        _hacer(() => _db.recategorizar(g.movimientos, categoria));
    return <Widget>[
      _texto(t.sinCategoriaDetalle),
      for (final SinCategoria g in d.sinCategoria)
        _Asunto(
          titulo: g.nombre.isEmpty ? t.sinNombre : g.nombre,
          detalle:
              '${dinero(g.tipo == 'income' ? g.monto : -g.monto, g.moneda, signo: true)} · '
              '${g.movimientos.length > 1 ? t.juntos(g.movimientos.length) : context.fechaCorta(g.fecha)}',
          acciones: <Widget>[
            if (todas.where((CategoriaConUso c) => c.fila.id == g.sugerida).firstOrNull
                case final CategoriaConUso s)
              FilledButton.tonalIcon(
                onPressed: _ocupado ? null : () => unawaited(poner(g, s.fila.id)),
                icon: Icon(iconoDe(s.fila.icon), size: 18),
                label: Text(t.sugerida(s.fila.name)),
              ),
            OutlinedButton(
              onPressed: _ocupado
                  ? null
                  : () async {
                      final List<CategoriaConUso> suyas =
                          todas
                              .where(
                                (CategoriaConUso c) => c.fila.kind == g.tipo && !c.fila.archived,
                              )
                              .toList()
                            ..sort(
                              (CategoriaConUso a, CategoriaConUso b) => b.usos.compareTo(a.usos),
                            );
                      final (int,)? v = await elegirDe<int>(
                        context,
                        titulo: g.nombre.isEmpty ? t.otraCategoria : g.nombre,
                        opciones: <int, String>{
                          for (final CategoriaConUso c in suyas) c.fila.id: c.fila.name,
                        },
                        valor: null,
                        iconos: (int id) => iconoDe(
                          suyas.firstWhere((CategoriaConUso c) => c.fila.id == id).fila.icon,
                        ),
                      );
                      if (v != null) await poner(g, v.$1);
                    },
              child: Text(t.otraCategoria),
            ),
          ],
        ),
    ];
  }

  List<Widget> _repetidos(BuildContext context, Cierre d) {
    final TextosExperienciasCierre t = context.tx.cierre;
    if (d.repetidos.isEmpty) return <Widget>[_nada(context)];
    return <Widget>[
      _texto(t.repetidosDetalle),
      for (final Repetido r in d.repetidos)
        _Asunto(
          titulo: r.nombre.isEmpty ? t.sinNombre : r.nombre,
          detalle:
              '${dinero(r.monto, r.moneda)} · ${context.fechaCorta(r.fechaPrimero)} · '
              '${context.fechaCorta(r.fechaSegundo)}',
          acciones: <Widget>[
            FilledButton.tonal(
              onPressed: _ocupado
                  ? null
                  : () => unawaited(_hacer(() => _db.marcarRevisado(r.huella))),
              child: Text(t.estaBien),
            ),
            TextButton(
              onPressed: _ocupado ? null : () => unawaited(_quitarRepetido(r)),
              style: TextButton.styleFrom(foregroundColor: context.sc.danger),
              child: Text(t.quitarUno),
            ),
          ],
        ),
    ];
  }

  Future<void> _quitarRepetido(Repetido r) async {
    final TextosExperienciasCierre t = context.tx.cierre;
    final Movimiento? m = await _db.movimiento(r.segundo);
    if (m == null || !mounted) return;
    await _hacer(() => _db.borrarMovimientos(<int>[r.segundo]));
    if (!mounted) return;
    showUndoSnackBar(
      context,
      message: t.quitarDetalle(
        r.nombre.isEmpty ? t.sinNombre : r.nombre,
        dinero(r.monto, r.moneda),
        context.fechaCorta(r.fechaSegundo),
      ),
      onUndo: () => unawaited(_db.restaurarMovimientos(<Movimiento>[m])),
    );
  }

  List<Widget> _suscripciones(BuildContext context, Cierre d) {
    final TextosExperienciasCierre t = context.tx.cierre;
    final List<Candidata> nuevas = (ref.watch(candidatasProvider).value ?? const <Candidata>[])
        .take(5)
        .toList();
    if (d.suscripciones.isEmpty && nuevas.isEmpty) return <Widget>[_nada(context)];
    return <Widget>[
      if (d.suscripciones.isNotEmpty) _texto(t.suscripcionesDetalle),
      for (final SuscripcionDistinta s in d.suscripciones)
        _Asunto(
          titulo: s.nombre,
          detalle: (s.cobrado > s.anotado ? t.subio : t.bajo)(
            dinero(s.anotado, s.moneda),
            dinero(s.cobrado, s.moneda),
          ),
          acciones: <Widget>[
            FilledButton.tonal(
              onPressed: _ocupado ? null : () => unawaited(_hacer(() => _nuevoPrecio(s))),
              child: Text(t.actualizar),
            ),
            TextButton(
              onPressed: _ocupado
                  ? null
                  : () => unawaited(_hacer(() => _db.marcarRevisado(s.huella))),
              child: Text(t.soloEstaVez),
            ),
          ],
        ),
      if (nuevas.isNotEmpty) ...<Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(20, ScSpace.l, 20, ScSpace.xs),
          child: Text(t.parecenSuscripcion, style: context.text.titleMedium),
        ),
        for (final Candidata c in nuevas)
          _Asunto(
            titulo: c.comercio,
            detalle: t.cadaMes(dinero(c.monto, c.moneda)),
            acciones: <Widget>[
              FilledButton.tonal(
                onPressed: _ocupado
                    ? null
                    : () => unawaited(
                        _hacer(
                          () => _db.guardarSuscripcion(
                            nombre: c.comercio,
                            monto: c.monto,
                            moneda: c.moneda,
                            ciclo: 'monthly',
                            proximoCobro: c.proximo,
                            avisarDiasAntes: 2,
                            cuenta: c.cuenta,
                          ),
                        ),
                      ),
                child: Text(t.seguirla),
              ),
            ],
          ),
      ],
    ];
  }

  Future<void> _nuevoPrecio(SuscripcionDistinta s) async {
    final Suscripcion? f = (await _db.suscripciones())
        .where((SuscripcionConCosto o) => o.fila.id == s.id)
        .firstOrNull
        ?.fila;
    if (f == null) return;
    await _db.guardarSuscripcion(
      id: f.id,
      nombre: f.name,
      monto: s.cobrado,
      moneda: f.currency,
      ciclo: f.cycle,
      proximoCobro: f.nextChargeOn,
      avisarDiasAntes: f.remindDaysBefore,
      finPrueba: f.trialEndsOn,
      cuenta: f.accountId,
      categoria: f.categoryId,
    );
  }

  List<Widget> _bolsillos(BuildContext context, Cierre d) {
    final TextosExperienciasCierre t = context.tx.cierre;
    final ScColors c = context.sc;
    if (d.bolsillos.isEmpty) {
      return <Widget>[
        Vacio(
          icono: Icons.savings_outlined,
          texto: '${t.sinBolsillos}.\n${t.sinBolsillosDetalle}',
          accion: t.irBolsillos,
          alTocar: () => context.abrirModulo('bolsillos'),
        ),
      ];
    }
    String monto(int n) => dinero(n, d.moneda);
    return <Widget>[
      _texto(t.bolsillosDetalle),
      TarjetaFilas(
        filas: <Widget>[
          for (final BolsilloDelMes b in d.bolsillos)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                FilaDinero(
                  icono: iconoDe(b.icono),
                  titulo: b.nombre,
                  detalle: b.meta > 0
                      ? t.deMeta(monto(b.gastado), monto(b.meta))
                      : t.sinMeta(monto(b.gastado)),
                  debajo: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      if (b.meta > 0)
                        ScProgressBar(
                          value: b.gastado / b.meta,
                          height: 6,
                          color: b.gastado > b.meta ? c.warning : null,
                          semanticsLabel: b.nombre,
                        ),
                      const SizedBox(height: 6),
                      Text(
                        b.saldo < 0 ? t.enRojo(monto(-b.saldo)) : t.quedan(monto(b.saldo)),
                        style: context.type.caption.copyWith(color: b.saldo < 0 ? c.danger : null),
                      ),
                      if (b.saldo < 0 && d.porAsignar >= -b.saldo)
                        TextButton(
                          onPressed: _ocupado
                              ? null
                              : () =>
                                    unawaited(_hacer(() => _db.moverDinero(null, b.id, -b.saldo))),
                          child: Text(t.cubrir),
                        ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    ];
  }

  List<Widget> _siguiente(BuildContext context, Cierre d) {
    final TextosExperienciasCierre t = context.tx.cierre;
    final int salidas = -d.loQueViene
        .where((EventoDia e) => e.monto < 0)
        .fold<int>(0, (int s, EventoDia e) => s + e.monto);
    String monto(int n) => dinero(n, d.moneda);
    final String que = <String>[
      if (d.ingresoNormal > 0) t.esperas(monto(d.ingresoNormal)),
      if (salidas > 0) t.comprometido(monto(salidas)),
    ].join(' ');
    return <Widget>[
      Padding(
        padding: const EdgeInsets.fromLTRB(20, ScSpace.xs, 20, ScSpace.xs),
        child: Text(
          t.loQueViene(context.mesLargo(sumarMeses(d.mes, 1)).toLowerCase()),
          style: context.text.titleMedium,
        ),
      ),
      if (d.loQueViene.isEmpty)
        Nota(t.sinFecha)
      else
        TarjetaFilas(
          filas: <Widget>[
            for (final EventoDia e in d.loQueViene)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: ScSpace.l, vertical: 11),
                child: Row(
                  children: <Widget>[
                    SizedBox(
                      width: MediaQuery.textScalerOf(context).scale(58),
                      child: Text(context.fechaCorta(e.fecha), style: context.type.caption),
                    ),
                    Expanded(
                      child: Extremos(
                        texto: e.nombre.isEmpty ? context.tx.futuro.cerca.ingreso : e.nombre,
                        cifra: dinero(e.monto, d.moneda, signo: true),
                        estilo: context.type.label,
                        estiloCifra: context.type.label.copyWith(
                          color: e.monto > 0 ? context.sc.success : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      if (que.isNotEmpty) _texto(que),
      if (d.bolsillos.isNotEmpty && d.porAsignar > 0) _Libre(d, hacer: _hacer, ocupado: _ocupado),
    ];
  }
}

String _mayuscula(String t) => t.isEmpty ? t : t[0].toUpperCase() + t.substring(1);

/// Los seis pasos, con el que se está viendo y los que ya están.
class _Pasos extends StatelessWidget {
  const _Pasos(this.d, {required this.actual, required this.alElegir});

  final Cierre d;
  final String actual;
  final ValueChanged<String> alElegir;

  @override
  Widget build(BuildContext context) {
    final ScColors c = context.sc;
    final TextosExperienciasCierre t = context.tx.cierre;
    final Map<String, int> pendientes = <String, int>{
      'categories': d.sinCategoria.length,
      'duplicates': d.repetidos.length,
      'subscriptions': d.suscripciones.length,
      'pockets': d.bolsillos.where((BolsilloDelMes b) => b.saldo < 0).length,
    };
    final Color tinta = c.isFlat ? c.text : c.accent;
    return Row(
      children: <Widget>[
        for (final (int i, String p) in pasosDelCierre.indexed) ...<Widget>[
          if (i > 0)
            Expanded(
              child: Container(
                height: 2,
                color: d.pasosHechos.contains(pasosDelCierre[i - 1]) ? tinta : c.line2,
              ),
            ),
          Semantics(
            button: true,
            selected: p == actual,
            label:
                '${t.paso(i + 1, pasosDelCierre.length)}: ${t.nombres[p]}'
                '${d.pasosHechos.contains(p) ? ', ${t.listo}' : ''}'
                '${(pendientes[p] ?? 0) > 0 ? ', ${pendientes[p]}' : ''}',
            excludeSemantics: true,
            child: InkResponse(
              onTap: () => alElegir(p),
              radius: 26,
              child: SizedBox(
                width: 44,
                height: 48,
                child: Center(
                  child: Badge(
                    isLabelVisible: (pendientes[p] ?? 0) > 0 && !d.pasosHechos.contains(p),
                    label: Text('${pendientes[p]}'),
                    backgroundColor: c.isFlat ? c.text : c.warning,
                    textColor: c.bg,
                    child: AnimatedContainer(
                      duration: ScMotion.of(context, ScMotion.quick),
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: p == actual ? tinta : Colors.transparent,
                        border: Border.all(
                          color: p == actual || d.pasosHechos.contains(p) ? tinta : c.line2,
                          width: 1.6,
                        ),
                      ),
                      child: Icon(
                        d.pasosHechos.contains(p) && p != actual ? Icons.check_rounded : _iconos[p],
                        size: 18,
                        color: p == actual
                            ? (c.isFlat ? c.bg : c.ink)
                            : d.pasosHechos.contains(p)
                            ? tinta
                            : c.text2,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Cifras extends StatelessWidget {
  const _Cifras(this.d);

  final Cierre d;

  @override
  Widget build(BuildContext context) {
    final TextosExperienciasCierre t = context.tx.cierre;
    final int queda = d.ingresos - d.gastos;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Cifra(
          rotulo: queda >= 0 ? t.quedaron : t.faltaron,
          valor: dinero(queda.abs(), d.moneda),
          tono: queda >= 0 ? context.sc.success : context.sc.warning,
          grande: true,
        ),
        const SizedBox(height: ScSpace.l),
        RejillaCifras(<Widget>[
          Cifra(rotulo: t.entraron, valor: dinero(d.ingresos, d.moneda)),
          Cifra(rotulo: t.salieron, valor: dinero(d.gastos, d.moneda)),
        ]),
      ],
    );
  }
}

/// Algo por resolver, con sus botones al lado.
class _Asunto extends StatelessWidget {
  const _Asunto({required this.titulo, required this.detalle, required this.acciones});

  final String titulo;
  final String detalle;
  final List<Widget> acciones;

  @override
  Widget build(BuildContext context) => TarjetaBase(
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(titulo, style: context.text.titleMedium),
        const SizedBox(height: 3),
        Text(detalle, style: context.type.body),
        const SizedBox(height: ScSpace.s),
        Wrap(spacing: ScSpace.s, runSpacing: 2, children: acciones),
      ],
    ),
  );
}

/// Lo que está sin asignar y cómo quedaría repartido con las reglas de la persona.
class _Libre extends ConsumerWidget {
  const _Libre(this.d, {required this.hacer, required this.ocupado});

  final Cierre d;
  final Future<void> Function(Future<void> Function() f) hacer;
  final bool ocupado;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextosExperienciasCierre t = context.tx.cierre;
    final List<ParteDeNomina> partes = repartir(
      d.porAsignar,
      ref.watch(reglasProvider).value ?? const <Regla>[],
    );
    return TarjetaBase(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(t.libre(dinero(d.porAsignar, d.moneda)), style: context.text.titleMedium),
          const SizedBox(height: 4),
          Text(partes.isEmpty ? t.sinReglas : t.repartoAsi, style: context.type.body),
          const SizedBox(height: ScSpace.s),
          for (final ParteDeNomina p in partes)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Extremos(
                texto:
                    d.bolsillos
                        .where((BolsilloDelMes b) => b.id == p.bolsillo)
                        .firstOrNull
                        ?.nombre ??
                    '',
                cifra: dinero(p.monto, d.moneda),
                estilo: context.type.body,
                estiloCifra: context.type.label,
              ),
            ),
          const SizedBox(height: ScSpace.s),
          FilledButton.tonal(
            onPressed: ocupado
                ? null
                : partes.isEmpty
                ? () => context.abrirModulo('bolsillos')
                : () => unawaited(
                    hacer(() => ref.read(appDatabaseProvider).distribuirNomina(d.porAsignar)),
                  ),
            child: Text(partes.isEmpty ? t.irBolsillos : t.repartir),
          ),
        ],
      ),
    );
  }
}
