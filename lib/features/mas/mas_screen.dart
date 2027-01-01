import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router/app_router.dart';
import '../../app/widgets/profile_button.dart';
import '../../core/datos.dart';
import '../../core/dominio/bolsillos.dart';
import '../../core/dominio/cuentas.dart';
import '../../core/dominio/deudas.dart';
import '../../core/dominio/fechas.dart';
import '../../core/dominio/grupos.dart';
import '../../core/dominio/metas.dart';
import '../../core/dominio/suscripciones.dart';
import '../../core/l10n/l10n.dart';
import '../../core/navegacion/persistencia.dart';
import '../../shared/capital/piezas.dart';
import '../../shared/theme/sc_tokens.dart';
import '../../shared/widgets/auto_fit_text.dart';
import '../../shared/widgets/section_head.dart';
import '../../shared/widgets/tarjeta_base.dart';
import '../../shared/widgets/top_bar.dart';

/// Más: el resto de los módulos, con lo que hay en cada uno.
class MasScreen extends ConsumerWidget {
  const MasScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextosCapital tc = context.tc;
    final AppLocalizations l10n = context.l10n;
    final int cuentas = (ref.watch(cuentasProvider).value ?? const <CuentaConSaldo>[])
        .where((CuentaConSaldo c) => !c.fila.archived)
        .length;
    final int bolsillos = (ref.watch(bolsillosProvider).value ?? const <BolsilloConUso>[])
        .where((BolsilloConUso b) => !b.fila.archived)
        .length;
    final int metas = (ref.watch(metasProvider).value ?? const <MetaConAvance>[])
        .where((MetaConAvance m) => m.fila.achievedAt == null)
        .length;
    final int deudas = (ref.watch(deudasProvider).value ?? const <DeudaConAvance>[])
        .where((DeudaConAvance d) => !d.cerrada)
        .length;
    final int subs = (ref.watch(suscripcionesProvider).value ?? const <SuscripcionConCosto>[])
        .where((SuscripcionConCosto s) => !s.cancelada)
        .length;
    final int grupos = (ref.watch(gruposProvider).value ?? const <GrupoConCuentas>[])
        .where((GrupoConCuentas g) => !g.cerrado)
        .length;

    final TextStyle rotulo = context.type.label.copyWith(fontSize: 15);
    Widget losa((String, IconData, String, String) m) => TarjetaBase(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(14),
      onTap: () => context.abrirModulo(m.$1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          InsigniaIcono(icono: m.$2),
          const SizedBox(height: 12),
          Text(m.$3, maxLines: 2, overflow: TextOverflow.ellipsis, style: rotulo),
          const SizedBox(height: 3),
          Text(m.$4, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.type.caption),
        ],
      ),
    );

    final List<(String, IconData, String, String)> v = <(String, IconData, String, String)>[
      ('cuentas', Icons.account_balance_outlined, l10n.capModCuentas, l10n.capNCuentas(cuentas)),
      ('bolsillos', Icons.savings_outlined, tc.bolsillos.titulo, l10n.capNBolsillos(bolsillos)),
      ('metas', Icons.track_changes_rounded, tc.metas.titulo, l10n.capNMetas(metas)),
      ('deudas', Icons.request_quote_outlined, tc.deudas.titulo, l10n.capNDeudas(deudas)),
      (
        'suscripciones',
        Icons.repeat_rounded,
        l10n.capModSuscripciones,
        l10n.capNSuscripciones(subs),
      ),
      ('inversiones', Icons.trending_up_rounded, l10n.capModInversiones, l10n.capModInversionesSub),
      ('grupos', Icons.group_outlined, tc.grupos.titulo, l10n.capNGrupos(grupos)),
      ('laboratorio', Icons.calculate_outlined, l10n.capModLaboratorio, l10n.capModLaboratorioSub),
    ];

    final TextosExperiencias tx = context.tx;
    final List<(String, IconData, String, String)> experiencias =
        <(String, IconData, String, String)>[
          ('futuro', Icons.timeline_rounded, tx.futuro.titulo, l10n.capFuturoSub),
          ('rio', Icons.water_rounded, tx.rio.titulo, l10n.capRioSub),
          ('cierre', Icons.event_available_rounded, tx.cierre.titulo, l10n.capCierreSub),
          ('mostrador', Icons.storefront_outlined, tx.mostrador.titulo, l10n.capMostradorSub),
        ];
    Widget rejilla(List<(String, IconData, String, String)> v) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: ScSpace.gutter),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints b) {
          final int columnas = b.maxWidth > 640 ? 4 : 2;
          final double losaAncho = (b.maxWidth - ScSpace.cardGap * (columnas - 1)) / columnas - 30;
          // Si una palabra no cabe en su losa, los módulos pasan a filas.
          if (v.any(
            ((String, IconData, String, String) m) =>
                anchoDePalabra(context, m.$3, rotulo) > losaAncho,
          )) {
            return TarjetaFilas(
              margen: const EdgeInsets.only(bottom: ScSpace.cardGap),
              filas: <Widget>[
                for (final (String, IconData, String, String) m in v)
                  FilaDinero(
                    icono: m.$2,
                    titulo: m.$3,
                    detalle: m.$4,
                    alTocar: () => context.abrirModulo(m.$1),
                  ),
              ],
            );
          }
          return Column(
            children: <Widget>[
              for (int i = 0; i < v.length; i += columnas)
                Padding(
                  padding: const EdgeInsets.only(bottom: ScSpace.cardGap),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        for (int j = i; j < i + columnas; j++) ...<Widget>[
                          if (j > i) const SizedBox(width: ScSpace.cardGap),
                          Expanded(child: j < v.length ? losa(v[j]) : const SizedBox()),
                        ],
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );

    return ScrollPersistido(
      clave: 'mas',
      builder: (BuildContext context, ScrollController control) => ListView(
        controller: control,
        padding: const EdgeInsets.only(bottom: 32),
        children: <Widget>[
          TopBar(
            title: l10n.capNavMas,
            large: true,
            leading: const ProfileButton(),
            trailing: TopBarAction(
              icon: Icons.tune_rounded,
              tooltip: l10n.perfilSettings,
              onPressed: () => unawaited(context.push<void>('/ajustes')),
            ),
          ),
          SectionHead(title: l10n.capExperiencias),
          rejilla(experiencias),
          SectionHead(title: l10n.capTuDinero),
          rejilla(v),
          TarjetaFilas(
            filas: <Widget>[
              FilaDinero(
                icono: Icons.auto_awesome_rounded,
                titulo: tc.wrapped.titulo,
                detalle: '${hoy().year} · ${tc.wrapped.sub}',
                alTocar: () => context.abrirModulo('ano'),
              ),
            ],
          ),
          SectionHead(title: l10n.capTraerDatos),
          TarjetaFilas(
            filas: <Widget>[
              FilaDinero(
                icono: Icons.file_download_outlined,
                titulo: tc.movimientos.importar,
                detalle: l10n.capImportarSub,
                alTocar: () => unawaited(context.push<void>('/importar')),
              ),
              FilaDinero(
                icono: Icons.qr_code_scanner_rounded,
                titulo: tc.movimientos.factura,
                detalle: l10n.capFacturaSub,
                alTocar: () => unawaited(context.push<void>('/factura')),
              ),
              FilaDinero(
                icono: Icons.computer_rounded,
                titulo: l10n.pcTitulo,
                detalle: l10n.pcSubtitulo,
                alTocar: () => unawaited(context.push<void>('/ajustes/hub')),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
