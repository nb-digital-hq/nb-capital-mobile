import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router/app_router.dart';
import '../../app/widgets/profile_button.dart';
import '../../core/clock/clock.dart';
import '../../core/database/app_database.dart';
import '../../core/datos.dart';
import '../../core/dominio/agenda.dart';
import '../../core/dominio/cierre.dart';
import '../../core/dominio/dinero.dart';
import '../../core/dominio/fechas.dart';
import '../../core/dominio/futuro.dart';
import '../../core/dominio/movimientos.dart';
import '../../core/dominio/panel.dart';
import '../../core/dominio/partida_futuro.dart';
import '../../core/l10n/l10n.dart';
import '../../core/navegacion/persistencia.dart';
import '../../core/privacidad.dart';
import '../../shared/capital/fechas_texto.dart';
import '../../shared/capital/graficos.dart';
import '../../shared/capital/iconos.dart';
import '../../shared/capital/piezas.dart';
import '../../shared/theme/sc_colors.dart';
import '../../shared/theme/sc_tokens.dart';
import '../../shared/utils/current_date_provider.dart';
import '../../shared/widgets/auto_fit_text.dart';
import '../../shared/widgets/entrance.dart';
import '../../shared/widgets/extremos.dart';
import '../../shared/widgets/progress_bar.dart';
import '../../shared/widgets/section_head.dart';
import '../../shared/widgets/sheet.dart';
import '../../shared/widgets/tarjeta_base.dart';
import '../../shared/widgets/top_bar.dart';
import '../futuro/cerca_futuro.dart';
import '../movimientos/filtro.dart';

/// Hoy: cuánto tienes, cómo va el mes, qué viene y lo que conviene mirar.
class HoyScreen extends ConsumerWidget {
  const HoyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DateTime dia = ref.watch(currentDateProvider);
    final UserProfile? perfil = ref.watch(perfilProvider).value;
    final int h = ref.read(clockProvider).now().hour;
    final TextosCapital tc = context.tc;
    final String saludo = h >= 5 && h < 12
        ? tc.panel.saludoManana
        : h >= 12 && h < 19
        ? tc.panel.saludoTarde
        : tc.panel.saludoNoche;
    final String nombre = perfil?.name.trim().split(' ').first ?? '';
    final String fecha = DateFormat.MMMMEEEEd(context.l10n.localeName).format(dia);
    return ScrollPersistido(
      clave: 'hoy',
      builder: (BuildContext context, ScrollController control) => ListView(
        controller: control,
        padding: const EdgeInsets.only(bottom: 32),
        children: <Widget>[
          TopBar(
            title: nombre.isEmpty ? saludo : '$saludo, $nombre',
            subtitle: fecha[0].toUpperCase() + fecha.substring(1),
            large: true,
            leading: const ProfileButton(),
            trailing: TopBarAction(
              icon: Icons.event_note_rounded,
              tooltip: tc.panel.verAgenda,
              onPressed: () => unawaited(_verAgenda(context)),
            ),
          ),
          Leido<ResumenPanel>(
            panelProvider,
            builder: (BuildContext context, ResumenPanel p) => _Panel(p, perfil),
          ),
        ],
      ),
    );
  }
}

/// Ocultar o mostrar todos los montos de la app.
class _Ojo extends ConsumerWidget {
  const _Ojo();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool ocultos = ref.watch(montosOcultosProvider);
    return Semantics(
      toggled: ocultos,
      child: IconButton(
        icon: Icon(
          ocultos ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          size: 22,
          color: context.sc.text2,
        ),
        tooltip: ocultos ? context.l10n.capMostrarMontos : context.l10n.capOcultarMontos,
        onPressed: () => unawaited(ref.read(montosOcultosProvider.notifier).alternar()),
      ),
    );
  }
}

/// Lo que las experiencias tienen que decir hoy: si alcanza y si hay un mes por cerrar.
class _Adelante extends ConsumerWidget {
  const _Adelante();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextosExperiencias tx = context.tx;
    final ScColors c = context.sc;
    final PartidaFuturo? p = ref.watch(partidaProvider).value;
    final Cierre? mes = ref.watch(cierreProvider(null)).value;
    final Cerca? d = p == null || p.mesesVistos == 0 ? null : cercaDe(p, tx);
    final List<Widget> filas = <Widget>[
      if (d != null)
        FilaDinero(
          icono: d.corto == null ? Icons.check_rounded : Icons.warning_amber_rounded,
          tono: d.corto == null ? c.success : c.danger,
          titulo: d.corto == null
              ? tx.futuro.cerca.alcanza
              : tx.futuro.cerca.corto(
                  context.diaDeLaSemana(d.corto!.fecha),
                  dinero(estimado(-d.corto!.saldo), p!.moneda),
                ),
          detalle: tx.futuro.cerca.masJusto(
            context.diaDeLaSemana(d.minimo.fecha),
            dinero(estimado(d.minimo.saldo), p!.moneda),
          ),
          alTocar: () => context.abrirModulo('futuro', vista: 'cerca'),
        ),
      if (mes != null && !mes.cerrado && (mes.ingresos > 0 || mes.gastos > 0))
        FilaDinero(
          icono: Icons.event_available_rounded,
          titulo: tx.cierre.titulo,
          detalle:
              '${context.mesLargo(mes.mes)} · ${tx.cierre.paso((mes.pasosHechos.length + 1).clamp(1, pasosDelCierre.length), pasosDelCierre.length)}',
          alTocar: () => context.abrirModulo('cierre'),
        ),
    ];
    return filas.isEmpty ? const SizedBox.shrink() : TarjetaFilas(filas: filas);
  }
}

class _Panel extends ConsumerWidget {
  const _Panel(this.p, this.perfil);

  final ResumenPanel p;
  final UserProfile? perfil;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextosCapital tc = context.tc;
    final bool sinNada = p.meses.isEmpty && p.patrimonio == 0 && p.vencimientos.isEmpty;
    final List<Movimiento> ultimos =
        ref
            .watch(movimientosProvider((filtro: const FiltroMovimientos(), limite: 5)))
            .value
            ?.filas ??
        const <Movimiento>[];
    final List<Widget> v = <Widget>[
      _Patrimonio(p),
      if (sinNada) const _Primero() else _EsteMes(p),
      if (!sinNada) const _Adelante(),
      _Bolsillos(p, metaColchon: perfil?.emergencyMonthsGoal ?? 3),
      if (p.vencimientos.isNotEmpty || !sinNada) ...<Widget>[
        SectionHead(
          title: tc.panel.vencimientos,
          actionLabel: tc.comun.verTodo,
          onAction: () => unawaited(_verAgenda(context)),
        ),
        if (p.vencimientos.isEmpty)
          Nota(tc.panel.sinVencimientos, icono: Icons.check_circle_outline_rounded)
        else
          TarjetaFilas(
            filas: <Widget>[for (final Vencimiento x in p.vencimientos.take(4)) FilaVencimiento(x)],
          ),
      ],
      if (p.hallazgos.isNotEmpty) ...<Widget>[
        SectionHead(title: tc.panel.hallazgos),
        TarjetaFilas(
          filas: <Widget>[for (final Hallazgo x in p.hallazgos.take(5)) _FilaHallazgo(x)],
        ),
      ],
      if (p.porCategoria.isNotEmpty) ...<Widget>[
        SectionHead(title: tc.panel.porCategoria),
        _PorCategoria(p),
      ],
      if (p.meses.length > 1) ...<Widget>[
        SectionHead(title: tc.panel.tendencia),
        TarjetaBase(
          child: GraficoMeses(meses: p.meses, moneda: p.moneda),
        ),
      ],
      if (ultimos.isNotEmpty) ...<Widget>[
        SectionHead(
          title: context.l10n.capUltimos,
          actionLabel: tc.comun.verTodo,
          onAction: () => context.go('/movimientos'),
        ),
        TarjetaFilas(filas: <Widget>[for (final Movimiento m in ultimos) FilaMovimiento(m)]),
      ],
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[for (final (int i, Widget w) in v.indexed) Entrance(index: i, child: w)],
    );
  }
}

class _Patrimonio extends StatelessWidget {
  const _Patrimonio(this.p);

  final ResumenPanel p;

  @override
  Widget build(BuildContext context) {
    final ScColors c = context.sc;
    final TextosCapitalPanel t = context.tc.panel;
    return TarjetaBase(
      onTap: () => context.abrirModulo('cuentas'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(t.patrimonio, style: context.type.label.copyWith(color: c.text2)),
              ),
              const _Ojo(),
            ],
          ),
          const SizedBox(height: 2),
          AutoFitText(dinero(p.patrimonio, p.moneda), style: context.type.metricXL),
          const SizedBox(height: ScSpace.l),
          BarraPartida(
            parte: p.activos / (p.activos + p.pasivos == 0 ? 1 : p.activos + p.pasivos),
            a: c.isFlat ? c.text : c.accent,
            b: c.isFlat ? c.text3 : (p.pasivos == 0 ? c.bg3 : c.danger),
          ),
          const SizedBox(height: ScSpace.m),
          RejillaCifras(<Widget>[
            Cifra(rotulo: t.activos, valor: dinero(p.activos, p.moneda)),
            Cifra(rotulo: t.pasivos, valor: dinero(p.pasivos, p.moneda)),
          ]),
          if (p.sinTasa.isNotEmpty)
            Nota(
              context.tc.comun.sinTasa(p.sinTasa.join(', ')),
              margen: const EdgeInsets.only(top: ScSpace.m),
            ),
        ],
      ),
    );
  }
}

class _Primero extends StatelessWidget {
  const _Primero();

  @override
  Widget build(BuildContext context) => TarjetaBase(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(context.tc.panel.primerMovimiento, style: context.text.titleMedium),
        const SizedBox(height: 6),
        Text(context.l10n.capPrimeroTexto, style: context.type.body),
        const SizedBox(height: ScSpace.l),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: <Widget>[
            FilledButton.icon(
              onPressed: () => unawaited(context.push<void>('/nuevo')),
              icon: const Icon(Icons.add_rounded, size: 20),
              label: Text(context.tc.movimientos.nuevo),
            ),
            OutlinedButton(
              onPressed: () => unawaited(context.push<void>('/importar')),
              child: Text(context.tc.movimientos.importar),
            ),
          ],
        ),
      ],
    ),
  );
}

class _EsteMes extends ConsumerWidget {
  const _EsteMes(this.p);

  final ResumenPanel p;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ScColors c = context.sc;
    final TextosCapitalPanel t = context.tc.panel;
    final Mes m = p.esteMes;
    final int ahorro = m.ingresos - m.gastos;
    return TarjetaBase(
      onTap: () {
        ref.read(filtroProvider.notifier).poner(filtroDelMes(m.mes));
        context.go('/movimientos');
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Extremos(
            texto: t.flujoMes,
            cifra: m.ingresos > 0
                ? '${porcentaje((ahorro < 0 ? 0 : ahorro) * 10000 ~/ m.ingresos, maximo: 0)} ${t.ahorrado}'
                : '',
            estilo: context.type.label,
            estiloCifra: context.type.caption,
          ),
          const SizedBox(height: ScSpace.m),
          ScProgressBar(
            value: m.ingresos <= 0
                ? (m.gastos > 0 ? 1 : 0)
                : (m.gastos / m.ingresos).clamp(0, 1).toDouble(),
            color: m.gastos > m.ingresos ? c.warning : c.accent,
            semanticsLabel: t.gastos,
          ),
          const SizedBox(height: ScSpace.l),
          RejillaCifras(<Widget>[
            Cifra(rotulo: t.ingresos, valor: dinero(m.ingresos, p.moneda), tono: c.success),
            Cifra(rotulo: t.gastos, valor: dinero(m.gastos, p.moneda)),
          ]),
        ],
      ),
    );
  }
}

class _Bolsillos extends StatelessWidget {
  const _Bolsillos(this.p, {required this.metaColchon});

  final ResumenPanel p;
  final int metaColchon;

  @override
  Widget build(BuildContext context) {
    final TextosCapitalPanel t = context.tc.panel;
    final double meses = p.mesesDeColchon;
    final String texto = meses.toStringAsFixed(1).replaceFirst('.', separadorDecimal);
    return TarjetaBase(
      onTap: () => context.abrirModulo('bolsillos'),
      child: RejillaCifras(<Widget>[
        Cifra(
          rotulo: t.porAsignar,
          valor: dinero(p.porAsignar, p.moneda),
          tono: p.porAsignar < 0 ? context.sc.danger : null,
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(t.colchon, style: context.type.caption),
            const SizedBox(height: 4),
            Text(
              t.colchonMeses(
                texto.endsWith('${separadorDecimal}0')
                    ? texto.split(separadorDecimal).first
                    : texto,
              ),
              style: context.type.label,
            ),
            const SizedBox(height: 8),
            ScProgressBar(
              value: (meses / metaColchon).clamp(0, 1).toDouble(),
              height: 6,
              semanticsLabel: t.colchonMeta(metaColchon),
            ),
          ],
        ),
      ]),
    );
  }
}

class _PorCategoria extends ConsumerWidget {
  const _PorCategoria(this.p);

  final ResumenPanel p;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int total = p.porCategoria.fold(0, (int s, GastoPorCategoria g) => s + g.monto);
    final List<GastoPorCategoria> resto = p.porCategoria.skip(6).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        TarjetaFilas(
          filas: <Widget>[
            for (final GastoPorCategoria g in p.porCategoria.take(6))
              FilaDinero(
                icono: iconoDe(g.icono),
                titulo: g.categoria == null ? context.tc.comun.sinCategoria : g.nombre,
                cifra: dinero(g.monto, p.moneda),
                alTocar: g.categoria == null
                    ? null
                    : () {
                        ref
                            .read(filtroProvider.notifier)
                            .poner(filtroDelMes(p.mesActual, categoria: g.categoria));
                        context.go('/movimientos');
                      },
                debajo: ScProgressBar(
                  value: total == 0 ? 0 : g.monto / total,
                  height: 5,
                  semanticsLabel: g.nombre,
                ),
              ),
          ],
        ),
        if (resto.isNotEmpty)
          Nota(
            context.tc.panel.otrasCategorias(
              resto.length,
              dinero(resto.fold<int>(0, (int s, GastoPorCategoria g) => s + g.monto), p.moneda),
            ),
          ),
      ],
    );
  }
}

class _FilaHallazgo extends ConsumerWidget {
  const _FilaHallazgo(this.h);

  final Hallazgo h;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextosCapitalPanel t = context.tc.panel;
    void ver(FiltroMovimientos f) {
      ref.read(filtroProvider.notifier).poner(f);
      context.go('/movimientos');
    }

    final (IconData icono, String titulo, String detalle, VoidCallback alTocar) = switch (h) {
      Fuga(:final String comercio, :final int veces, :final int anual, :final String moneda) => (
        Icons.water_drop_outlined,
        t.fuga(comercio, veces),
        t.fugaAnual(dinero(anual, moneda)),
        () => ver(FiltroMovimientos(texto: comercio)),
      ),
      Duplicado(
        :final String comercio,
        :final int monto,
        :final String moneda,
        :final String fecha,
      ) =>
        (
          Icons.content_copy_rounded,
          t.duplicado(comercio),
          t.duplicadoDetalle(dinero(monto, moneda), context.fechaCorta(fecha)),
          () => ver(FiltroMovimientos(texto: comercio)),
        ),
      Inflacion(:final String categoria, :final int variacionBp) => (
        Icons.trending_up_rounded,
        t.inflacion(categoria),
        t.inflacionDetalle(porcentaje(variacionBp, maximo: 0)),
        () => ver(
          FiltroMovimientos(
            categoria: ref
                .read(categoriasProvider)
                .value
                ?.where((c) => c.fila.name == categoria)
                .firstOrNull
                ?.fila
                .id,
          ),
        ),
      ),
    };
    return InkWell(
      onTap: alTocar,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: ScSpace.l, vertical: 13),
        child: Row(
          children: <Widget>[
            InsigniaIcono(icono: icono, tono: context.sc.warning),
            const SizedBox(width: ScSpace.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(titulo, style: context.type.label.copyWith(fontSize: 14.5)),
                  const SizedBox(height: 3),
                  Text(detalle, style: context.type.caption),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lo que vence, con el camino a donde se resuelve.
class FilaVencimiento extends StatelessWidget {
  const FilaVencimiento(this.v, {super.key, this.alAbrir});

  final Vencimiento v;

  /// Antes de abrir (cerrar la hoja de la agenda).
  final VoidCallback? alAbrir;

  @override
  Widget build(BuildContext context) {
    final bool tarde = v.fecha.compareTo(clave(hoy())) < 0;
    return FilaDinero(
      icono: iconoDeVencimiento(v.tipo),
      titulo: v.nombre,
      detalle: '${context.tc.vencimientos[v.tipo.name]} · ${context.cuando(v.fecha)}',
      tonoDetalle: tarde ? context.sc.danger : null,
      cifra: v.monto == null ? null : dinero(v.monto, v.moneda!),
      detalleCifra: context.fechaCorta(v.fecha),
      alTocar: () {
        final (String modulo, String? vista) = switch (v.tipo) {
          TipoVencimiento.suscripcion || TipoVencimiento.pruebaGratis => ('suscripciones', null),
          TipoVencimiento.corteTarjeta || TipoVencimiento.pagoTarjeta => ('cuentas', 'tarjetas'),
          TipoVencimiento.cuotaDeuda => ('deudas', null),
          TipoVencimiento.vencimientoCdt => ('cuentas', 'cdts'),
          TipoVencimiento.cobroCuaderno => ('', null),
        };
        alAbrir?.call();
        if (modulo.isEmpty) {
          context.go('/cuaderno');
        } else {
          context.abrirModulo(modulo, vista: vista);
        }
      },
    );
  }
}

Future<void> _verAgenda(BuildContext pantalla) => mostrarHojaMenu<void>(
  pantalla,
  builder: (BuildContext hoja) => Consumer(
    builder: (BuildContext context, WidgetRef ref, _) {
      final List<Vencimiento> v = ref.watch(agendaProvider).value ?? const <Vencimiento>[];
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, ScSpace.m),
            child: Text(context.tc.panel.agenda, style: context.text.titleLarge),
          ),
          if (v.isEmpty)
            Vacio(icono: Icons.event_available_rounded, texto: context.l10n.capAgendaVacia),
          for (final Vencimiento x in v)
            // Los caminos se abren desde la pantalla: la hoja ya se habrá cerrado.
            _FilaAgenda(x, pantalla: pantalla),
          const SizedBox(height: ScSpace.m),
        ],
      );
    },
  ),
);

class _FilaAgenda extends StatelessWidget {
  const _FilaAgenda(this.v, {required this.pantalla});

  final Vencimiento v;
  final BuildContext pantalla;

  @override
  Widget build(BuildContext context) =>
      FilaVencimiento(v, alAbrir: () => Navigator.of(context).pop());
}
