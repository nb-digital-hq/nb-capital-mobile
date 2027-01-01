import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import '../../core/datos.dart';
import '../../core/dominio/bolsillos.dart';
import '../../core/dominio/deseos.dart';
import '../../core/dominio/dinero.dart';
import '../../core/dominio/metas.dart';
import '../../core/dominio/mostrador.dart';
import '../../core/l10n/l10n.dart';
import '../../shared/capital/escena_meta.dart';
import '../../shared/capital/fechas_texto.dart';
import '../../shared/capital/formulario.dart';
import '../../shared/capital/imagen_pequena.dart';
import '../../shared/capital/piezas.dart';
import '../../shared/theme/sc_colors.dart';
import '../../shared/theme/sc_tokens.dart';
import '../../shared/widgets/extremos.dart';
import '../../shared/widgets/progress_ring.dart';
import '../../shared/widgets/tarjeta_base.dart';
import '../../shared/widgets/top_bar.dart';

/// El tablero de metas y el semáforo de deseos.
class MetasScreen extends ConsumerStatefulWidget {
  const MetasScreen({super.key});

  @override
  ConsumerState<MetasScreen> createState() => _MetasScreenState();
}

class _MetasScreenState extends ConsumerState<MetasScreen> {
  String? _vista;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _vista ??= GoRouterState.of(context).uri.queryParameters['vista'] ?? 'tablero';
  }

  @override
  Widget build(BuildContext context) {
    final TextosCapital tc = context.tc;
    final AppDatabase db = ref.read(appDatabaseProvider);
    // A mano para los formularios.
    final List<BolsilloConUso> bolsillos =
        ref.watch(bolsillosProvider).value ?? const <BolsilloConUso>[];
    final bool deseos = _vista == 'deseos';
    void nuevo() =>
        unawaited(deseos ? _formDeseo(context, db, bolsillos) : _formMeta(context, db, bolsillos));
    return PantallaModulo(
      titulo: tc.metas.titulo,
      clave: 'metas-$_vista',
      accion: TopBarAction(
        icon: Icons.add_rounded,
        tooltip: deseos ? tc.deseos.nuevo : tc.metas.nueva,
        onPressed: nuevo,
      ),
      pestanas: Segmentos<String>(
        opciones: tc.metas.pestanas,
        valor: _vista!,
        alElegir: (String v) => setState(() => _vista = v),
      ),
      children: <Widget>[
        if (deseos)
          Leido<List<DeseoConLuz>>(
            deseosProvider,
            builder: (BuildContext context, List<DeseoConLuz> v) => v.isEmpty
                ? Vacio(
                    icono: Icons.traffic_rounded,
                    texto: tc.deseos.vacio,
                    accion: tc.deseos.nuevo,
                    alTocar: nuevo,
                  )
                : Column(
                    children: <Widget>[
                      Nota(tc.deseos.explicacion),
                      for (final DeseoConLuz d in v) _Deseo(d, bolsillos),
                    ],
                  ),
          )
        else
          Leido<List<MetaConAvance>>(
            metasProvider,
            builder: (BuildContext context, List<MetaConAvance> v) => v.isEmpty
                ? Vacio(
                    icono: Icons.track_changes_rounded,
                    texto: tc.metas.vacio,
                    accion: tc.metas.nueva,
                    alTocar: nuevo,
                  )
                : Column(children: <Widget>[for (final MetaConAvance m in v) _Meta(m, bolsillos)]),
          ),
      ],
    );
  }
}

class _Meta extends ConsumerWidget {
  const _Meta(this.m, this.bolsillos);

  final MetaConAvance m;
  final List<BolsilloConUso> bolsillos;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ScColors c = context.sc;
    final TextosCapital tc = context.tc;
    final AppDatabase db = ref.read(appDatabaseProvider);
    final Meta f = m.fila;
    final bool lograda = f.achievedAt != null;
    final String? foto = f.imagePath;
    final int? aportar = m.aporteSugerido;
    return TarjetaBase(
      padding: EdgeInsets.zero,
      onTap: () => unawaited(_formMeta(context, db, bolsillos, meta: f)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (f.photo case final String x when imagenPequenaOk(x))
            SizedBox(height: 150, child: FotoPequena(x))
          else if (f.scene case final String x)
            SizedBox(height: 150, child: EscenaMeta(x, avance: lograda ? 1 : m.avance))
          else if (foto != null && File(foto).existsSync())
            Image.file(File(foto), height: 150, fit: BoxFit.cover, cacheWidth: 1080),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    ScProgressRing(
                      value: lograda ? 1 : m.avance,
                      size: 66,
                      stroke: 7,
                      color: lograda ? c.success : null,
                      semanticsLabel: tc.metas.ahorrado,
                      child: Text(
                        enPorciento(((lograda ? 1 : m.avance) * 100).floor()),
                        style: context.type.label,
                      ),
                    ),
                    const SizedBox(width: ScSpace.l),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(f.title, style: context.text.titleMedium),
                          const SizedBox(height: 4),
                          Text(
                            '${m.ahorrado == null ? '—' : dinero(m.ahorrado, f.currency)}'
                            ' / ${dinero(f.targetMinor, f.currency)}',
                            style: context.type.caption,
                          ),
                          if (f.deadlineOn != null && !lograda)
                            Text(
                              '${context.fechaCorta(f.deadlineOn)} · ${context.cuando(f.deadlineOn!)}',
                              style: context.type.caption,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (f.story != null)
                  Padding(
                    padding: const EdgeInsets.only(top: ScSpace.m),
                    child: Text(f.story!, style: context.type.body),
                  ),
                if (m.sinTasa)
                  Nota(tc.comun.faltaTasa, margen: const EdgeInsets.only(top: ScSpace.m))
                else if (!lograda && aportar != null && aportar > 0)
                  Nota(
                    tc.metas.aporte(
                      dinero(estimado(aportar), f.currency),
                      tc.metas.ritmoTexto[f.cadence] ?? '',
                    ),
                    icono: Icons.trending_up_rounded,
                    margen: const EdgeInsets.only(top: ScSpace.m),
                  ),
                for (final Hito h in m.hitos)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    value: h.doneAt != null,
                    title: Text(h.title),
                    subtitle: h.amountMinor > 0 || h.dueOn != null
                        ? Text(
                            <String>[
                              if (h.amountMinor > 0) dinero(h.amountMinor, f.currency),
                              if (h.dueOn != null) context.fechaCorta(h.dueOn),
                            ].join(' · '),
                          )
                        : null,
                    secondary: IconButton(
                      tooltip: tc.comun.eliminar,
                      icon: Icon(Icons.close_rounded, size: 18, color: c.text3),
                      onPressed: () => unawaited(intentar(context, () => db.borrarHito(h.id))),
                    ),
                    controlAffinity: ListTileControlAffinity.leading,
                    onChanged: (bool? v) =>
                        unawaited(intentar(context, () => db.marcarHito(h.id, v ?? false))),
                  ),
                const SizedBox(height: ScSpace.m),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: <Widget>[
                    OutlinedButton(
                      onPressed: () =>
                          unawaited(intentar(context, () => db.lograrMeta(f.id, !lograda))),
                      child: Text(lograda ? tc.cdts.reabrir : tc.metas.marcarLograda),
                    ),
                    if (!lograda)
                      TextButton.icon(
                        onPressed: () => unawaited(_formHito(context, db, f)),
                        icon: const Icon(Icons.add_rounded, size: 20),
                        label: Text(tc.metas.nuevoHito),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Map<int?, String> _opcionesDeBolsillo(TextosCapital tc, List<BolsilloConUso> v, int? actual) =>
    <int?, String>{
      null: tc.comun.ninguno,
      for (final BolsilloConUso b in v)
        if (!b.fila.archived || b.fila.id == actual)
          b.fila.id: '${b.fila.name} · ${dinero(b.fila.balanceMinor, monedaPrincipal)}',
    };

Future<bool> _formMeta(
  BuildContext context,
  AppDatabase db,
  List<BolsilloConUso> bolsillos, {
  Meta? meta,
}) {
  final TextosCapital tc = context.tc;
  String titulo = meta?.title ?? '', historia = meta?.story ?? '';
  String moneda = meta?.currency ?? monedaPrincipal, ritmo = meta?.cadence ?? 'monthly';
  int? objetivo = meta?.targetMinor, bolsillo = meta?.pocketId;
  String? limite = meta?.deadlineOn, foto = meta?.photo, escena = meta?.scene;
  return mostrarFormulario(
    context,
    titulo: meta == null ? tc.metas.nueva : tc.metas.editar,
    listo: () => titulo.trim().isNotEmpty && (objetivo ?? 0) > 0,
    campos: (BuildContext context, StateSetter cambiar) => <Widget>[
      CampoTexto(
        etiqueta: tc.metas.titulo_,
        valor: titulo,
        maximo: 80,
        foco: meta == null,
        alCambiar: (String v) => cambiar(() => titulo = v),
      ),
      CampoMoneda(valor: moneda, alElegir: (String v) => cambiar(() => moneda = v)),
      CampoDinero(
        etiqueta: tc.metas.objetivo,
        valor: objetivo,
        moneda: moneda,
        alCambiar: (int? v) => cambiar(() => objetivo = v),
      ),
      CampoOpcion<int?>(
        etiqueta: context.l10n.capBolsilloDeMeta,
        opciones: _opcionesDeBolsillo(tc, bolsillos, bolsillo),
        valor: bolsillo,
        alElegir: (int? v) => cambiar(() => bolsillo = v),
      ),
      CampoFecha(
        etiqueta: tc.metas.fechaLimite,
        valor: limite,
        opcional: true,
        alElegir: (String? v) => cambiar(() => limite = v),
      ),
      Segmentos<String>(
        opciones: tc.metas.ritmos,
        valor: ritmo,
        alElegir: (String v) => cambiar(() => ritmo = v),
      ),
      CampoTexto(
        etiqueta: tc.metas.historia,
        valor: historia,
        maximo: 1000,
        lineas: 4,
        alCambiar: (String v) => historia = v,
      ),
      CampoFoto(
        etiqueta: context.tx.metas.foto,
        valor: foto,
        icono: Icons.image_outlined,
        alCambiar: (String? v) => cambiar(() => foto = v),
      ),
      if (foto == null)
        CampoEscena(valor: escena, alElegir: (String? v) => cambiar(() => escena = v)),
    ],
    alGuardar: () => db.guardarMeta(
      titulo: titulo,
      objetivo: objetivo!,
      moneda: moneda,
      ritmo: ritmo,
      historia: historia,
      fechaLimite: limite,
      bolsillo: bolsillo,
      foto: foto,
      escena: escena,
      id: meta?.id,
    ),
    avisoEliminar: context.l10n.capBorrarConfirmar(meta?.title ?? ''),
    alEliminar: meta == null ? null : () => db.borrarMeta(meta.id),
  );
}

Future<bool> _formHito(BuildContext context, AppDatabase db, Meta meta) {
  final TextosCapital tc = context.tc;
  String titulo = '';
  int? monto;
  String? fecha;
  return mostrarFormulario(
    context,
    titulo: tc.metas.nuevoHito,
    listo: () => titulo.trim().isNotEmpty,
    campos: (BuildContext context, StateSetter cambiar) => <Widget>[
      CampoTexto(
        etiqueta: tc.comun.nombre,
        valor: titulo,
        maximo: 80,
        foco: true,
        alCambiar: (String v) => cambiar(() => titulo = v),
      ),
      CampoDinero(
        etiqueta: tc.comun.monto,
        valor: monto,
        moneda: meta.currency,
        alCambiar: (int? v) => monto = v,
      ),
      CampoFecha(
        etiqueta: tc.comun.fecha,
        valor: fecha,
        opcional: true,
        alElegir: (String? v) => cambiar(() => fecha = v),
      ),
    ],
    alGuardar: () => db.guardarHito(meta.id, titulo, monto ?? 0, fecha: fecha),
  );
}

class _Deseo extends ConsumerWidget {
  const _Deseo(this.d, this.bolsillos);

  final DeseoConLuz d;
  final List<BolsilloConUso> bolsillos;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ScColors c = context.sc;
    final TextosCapitalDeseos t = context.tc.deseos;
    final AppDatabase db = ref.read(appDatabaseProvider);
    final Deseo f = d.fila;
    final bool comprado = f.boughtAt != null;
    final (Color tono, IconData icono) = switch (d.luz) {
      Luz.verde => (c.success, Icons.check_circle_rounded),
      Luz.amarillo => (c.warning, Icons.error_rounded),
      Luz.rojo => (c.danger, Icons.remove_circle_rounded),
      Luz.sinTasa => (c.text3, Icons.help_rounded),
    };
    return TarjetaBase(
      onTap: () => unawaited(_formDeseo(context, db, bolsillos, deseo: f)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Extremos(
            texto: f.title,
            cifra: dinero(f.priceMinor, f.currency),
            estilo: context.text.titleMedium,
            estiloCifra: context.type.label,
          ),
          const SizedBox(height: 4),
          Text(
            <String>[
              t.niveles[f.needLevel] ?? '',
              if (f.wantedBy != null) context.fechaCorta(f.wantedBy),
            ].join(' · '),
            style: context.type.caption,
          ),
          const SizedBox(height: ScSpace.m),
          if (comprado)
            Text(t.comprado, style: context.type.label.copyWith(color: c.success))
          else ...<Widget>[
            // El color nunca va solo: el icono y la frase dicen lo mismo.
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(icono, size: 20, color: c.isFlat ? c.text : tono),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    <String>[
                      t.luces[d.luz.name] ?? '',
                      if (d.meses != null) t.mesesPara(d.meses!),
                    ].join('. '),
                    style: context.type.body.copyWith(color: c.text),
                  ),
                ),
              ],
            ),
            const SizedBox(height: ScSpace.m),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: <Widget>[
                FilledButton.tonal(
                  onPressed: () =>
                      unawaited(intentar(context, () => db.cerrarDeseo(f.id, comprado: true))),
                  child: Text(t.comprado),
                ),
                TextButton(
                  onPressed: () =>
                      unawaited(intentar(context, () => db.cerrarDeseo(f.id, descartado: true))),
                  child: Text(t.descartado),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

Future<bool> _formDeseo(
  BuildContext context,
  AppDatabase db,
  List<BolsilloConUso> bolsillos, {
  Deseo? deseo,
}) {
  final TextosCapital tc = context.tc;
  String titulo = deseo?.title ?? '', nivel = deseo?.needLevel ?? 'want';
  String moneda = deseo?.currency ?? monedaPrincipal;
  int? precio = deseo?.priceMinor, bolsillo = deseo?.pocketId;
  int prioridad = deseo?.priority ?? 2;
  String? para = deseo?.wantedBy;
  return mostrarFormulario(
    context,
    titulo: deseo == null ? tc.deseos.nuevo : tc.deseos.editar,
    listo: () => titulo.trim().isNotEmpty && (precio ?? 0) > 0,
    campos: (BuildContext context, StateSetter cambiar) => <Widget>[
      CampoTexto(
        etiqueta: tc.deseos.titulo,
        valor: titulo,
        maximo: 80,
        foco: deseo == null,
        alCambiar: (String v) => cambiar(() => titulo = v),
      ),
      CampoMoneda(valor: moneda, alElegir: (String v) => cambiar(() => moneda = v)),
      CampoDinero(
        etiqueta: tc.deseos.precio,
        valor: precio,
        moneda: moneda,
        alCambiar: (int? v) => cambiar(() => precio = v),
      ),
      Segmentos<String>(
        opciones: tc.deseos.niveles,
        valor: nivel,
        alElegir: (String v) => cambiar(() => nivel = v),
      ),
      CampoOpcion<int>(
        etiqueta: tc.deseos.prioridad,
        opciones: <int, String>{
          1: context.l10n.capPrioridadAlta,
          2: context.l10n.capPrioridadMedia,
          3: context.l10n.capPrioridadBaja,
        },
        valor: prioridad,
        alElegir: (int v) => cambiar(() => prioridad = v),
      ),
      CampoOpcion<int?>(
        etiqueta: tc.comun.bolsillo,
        opciones: _opcionesDeBolsillo(tc, bolsillos, bolsillo),
        valor: bolsillo,
        alElegir: (int? v) => cambiar(() => bolsillo = v),
      ),
      CampoFecha(
        etiqueta: tc.deseos.paraCuando,
        valor: para,
        opcional: true,
        alElegir: (String? v) => cambiar(() => para = v),
      ),
    ],
    alGuardar: () => db.guardarDeseo(
      titulo: titulo,
      precio: precio!,
      moneda: moneda,
      prioridad: prioridad,
      nivel: nivel,
      bolsillo: bolsillo,
      paraCuando: para,
      id: deseo?.id,
    ),
    avisoEliminar: context.l10n.capBorrarConfirmar(deseo?.title ?? ''),
    alEliminar: deseo == null ? null : () => db.borrarDeseo(deseo.id),
  );
}
