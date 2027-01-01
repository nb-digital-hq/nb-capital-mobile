import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import '../../core/datos.dart';
import '../../core/dominio/calculadoras.dart';
import '../../core/dominio/cuentas.dart';
import '../../core/dominio/dinero.dart';
import '../../core/dominio/fechas.dart';
import '../../core/dominio/movimientos.dart';
import '../../core/dominio/productos.dart';
import '../../core/l10n/l10n.dart';
import '../../shared/capital/fechas_texto.dart';
import '../../shared/capital/formulario.dart';
import '../../shared/capital/iconos.dart';
import '../../shared/capital/piezas.dart';
import '../../shared/theme/sc_colors.dart';
import '../../shared/theme/sc_tokens.dart';
import '../../shared/widgets/extremos.dart';
import '../../shared/widgets/progress_bar.dart';
import '../../shared/widgets/section_head.dart';
import '../../shared/widgets/sheet.dart';
import '../../shared/widgets/tarjeta_base.dart';
import '../../shared/widgets/top_bar.dart';
import '../movimientos/filtro.dart';

/// Cuentas, tarjetas de crédito y CDT.
class CuentasScreen extends ConsumerStatefulWidget {
  const CuentasScreen({super.key});

  @override
  ConsumerState<CuentasScreen> createState() => _CuentasScreenState();
}

class _CuentasScreenState extends ConsumerState<CuentasScreen> {
  String? _vista;
  bool _archivadas = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _vista ??= GoRouterState.of(context).uri.queryParameters['vista'] ?? 'cuentas';
  }

  @override
  Widget build(BuildContext context) {
    final TextosCapital tc = context.tc;
    final AppDatabase db = ref.read(appDatabaseProvider);
    return PantallaModulo(
      titulo: context.l10n.capModCuentas,
      clave: 'cuentas-$_vista',
      accion: TopBarAction(
        icon: Icons.add_rounded,
        tooltip: _vista == 'cdts' ? tc.cdts.nuevo : tc.cuentas.nueva,
        onPressed: () => unawaited(
          _vista == 'cdts'
              ? formCdt(context, db)
              : formCuenta(context, db, tipo: _vista == 'tarjetas' ? 'credit_card' : null),
        ),
      ),
      pestanas: Segmentos<String>(
        opciones: tc.cuentas.pestanas,
        valor: _vista!,
        alElegir: (String v) => setState(() => _vista = v),
      ),
      children: switch (_vista) {
        'tarjetas' => <Widget>[
          Leido<List<EstadoTarjeta>>(
            tarjetasProvider,
            builder: (BuildContext context, List<EstadoTarjeta> v) => v.isEmpty
                ? Vacio(
                    icono: Icons.credit_card_rounded,
                    texto: tc.tarjetas.vacio,
                    accion: tc.cuentas.nueva,
                    alTocar: () => unawaited(formCuenta(context, db, tipo: 'credit_card')),
                  )
                : Column(children: <Widget>[for (final EstadoTarjeta t in v) _Tarjeta(t)]),
          ),
          const _Simuladores(),
        ],
        'cdts' => <Widget>[
          Leido<List<CdtConRendimiento>>(
            cdtsProvider,
            builder: (BuildContext context, List<CdtConRendimiento> v) => v.isEmpty
                ? Vacio(
                    icono: Icons.account_balance_outlined,
                    texto: tc.cdts.vacio,
                    accion: tc.cdts.nuevo,
                    alTocar: () => unawaited(formCdt(context, db)),
                  )
                : Column(children: <Widget>[for (final CdtConRendimiento c in v) _Cdt(c)]),
          ),
        ],
        _ => <Widget>[
          Leido<List<CuentaConSaldo>>(
            cuentasProvider,
            builder: (BuildContext context, List<CuentaConSaldo> todas) {
              final List<CuentaConSaldo> v = <CuentaConSaldo>[
                for (final CuentaConSaldo c in todas)
                  if (_archivadas || !c.fila.archived) c,
              ];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (v.isEmpty)
                    Vacio(
                      icono: Icons.account_balance_outlined,
                      texto: tc.cuentas.vacio,
                      accion: tc.cuentas.nueva,
                      alTocar: () => unawaited(formCuenta(context, db)),
                    )
                  else
                    TarjetaFilas(
                      filas: <Widget>[
                        for (final CuentaConSaldo c in v)
                          FilaDinero(
                            icono: iconoDeCuenta(c.fila.kind),
                            titulo: c.fila.name,
                            detalle: <String?>[
                              if (c.fila.archived) tc.perfil.archivadas,
                              tc.cuentas.tipos[c.fila.kind],
                              c.fila.institution,
                              if (c.fila.lastFour != null) '••\u00a0${c.fila.lastFour}',
                            ].nonNulls.join(' · '),
                            cifra: dinero(c.saldo, c.fila.currency),
                            tonoCifra: c.saldo < 0 ? context.sc.danger : null,
                            alTocar: () => unawaited(_verCuenta(context, ref, c)),
                          ),
                      ],
                    ),
                  if (todas.any((CuentaConSaldo c) => c.fila.archived))
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: CampoInterruptor(
                        etiqueta: tc.cuentas.archivadas,
                        valor: _archivadas,
                        alCambiar: (bool x) => setState(() => _archivadas = x),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      },
    );
  }
}

/// Una cuenta de cerca: su saldo, sus últimos movimientos y lo que se puede hacer con ella.
Future<void> _verCuenta(BuildContext pantalla, WidgetRef ref, CuentaConSaldo inicial) {
  final AppDatabase db = ref.read(appDatabaseProvider);
  return mostrarHojaMenu<void>(
    pantalla,
    builder: (BuildContext hoja) => Consumer(
      builder: (BuildContext context, WidgetRef ref, _) {
        final TextosCapital tc = context.tc;
        final CuentaConSaldo c =
            (ref.watch(cuentasProvider).value ?? const <CuentaConSaldo>[])
                .where((CuentaConSaldo x) => x.fila.id == inicial.fila.id)
                .firstOrNull ??
            inicial;
        final List<Movimiento> v =
            ref
                .watch(
                  movimientosProvider((filtro: FiltroMovimientos(cuenta: c.fila.id), limite: 5)),
                )
                .value
                ?.filas ??
            const <Movimiento>[];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, ScSpace.m),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(c.fila.name, style: context.text.titleLarge),
                  const SizedBox(height: ScSpace.m),
                  Cifra(
                    rotulo: tc.comun.saldo,
                    valor: dinero(c.saldo, c.fila.currency),
                    grande: true,
                  ),
                ],
              ),
            ),
            for (final Movimiento m in v)
              FilaMovimiento(
                m,
                alTocar: () {
                  Navigator.of(hoja).pop();
                  unawaited(pantalla.push<void>('/nuevo?id=${m.id}'));
                },
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, ScSpace.m, 20, ScSpace.l),
              child: Wrap(
                spacing: 10,
                runSpacing: 8,
                children: <Widget>[
                  FilledButton.tonal(
                    onPressed: () {
                      Navigator.of(hoja).pop();
                      ref.read(filtroProvider.notifier).poner(FiltroMovimientos(cuenta: c.fila.id));
                      pantalla.go('/movimientos');
                    },
                    child: Text(tc.panel.verMovimientos),
                  ),
                  OutlinedButton(
                    onPressed: () => unawaited(formCuenta(context, db, cuenta: c.fila)),
                    child: Text(tc.comun.editar),
                  ),
                  OutlinedButton(
                    onPressed: () async {
                      Navigator.of(hoja).pop();
                      await intentar(
                        pantalla,
                        () => db.archivarCuenta(c.fila.id, !c.fila.archived),
                      );
                    },
                    child: Text(c.fila.archived ? tc.comun.desarchivar : tc.comun.archivar),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );
}

Future<bool> formCuenta(
  BuildContext context,
  AppDatabase db, {
  Cuenta? cuenta,
  String? tipo,
}) async {
  final TextosCapital tc = context.tc;
  final bool enUso = cuenta != null && await db.cuentaConMovimientos(cuenta.id);
  if (!context.mounted) return false;
  String nombre = cuenta?.name ?? '', entidad = cuenta?.institution ?? '';
  String clase = cuenta?.kind ?? tipo ?? 'bank';
  String moneda = cuenta?.currency ?? monedaPrincipal;
  String cuatro = cuenta?.lastFour ?? '';
  int? saldo = cuenta?.openingBalanceMinor;
  int? cupo = cuenta?.creditLimitMinor, manejo = cuenta?.handlingFeeMinor;
  int? corte = cuenta?.statementDay, pago = cuenta?.dueDay, tasa = cuenta?.annualRateBp;
  bool patrimonio = cuenta?.includeInNetWorth ?? true;
  return mostrarFormulario(
    context,
    titulo: cuenta == null ? tc.cuentas.nueva : tc.cuentas.editar,
    listo: () => nombre.trim().isNotEmpty,
    campos: (BuildContext context, StateSetter cambiar) {
      final bool tarjeta = clase == 'credit_card';
      return <Widget>[
        CampoTexto(
          etiqueta: tc.comun.nombre,
          valor: nombre,
          maximo: 60,
          foco: cuenta == null,
          alCambiar: (String v) => cambiar(() => nombre = v),
        ),
        CampoOpcion<String>(
          etiqueta: tc.movimientos.tipo,
          opciones: tc.cuentas.tipos,
          valor: clase,
          iconos: iconoDeCuenta,
          alElegir: (String v) => cambiar(() => clase = v),
        ),
        if (!enUso) CampoMoneda(valor: moneda, alElegir: (String v) => cambiar(() => moneda = v)),
        CampoDinero(
          etiqueta: tc.cuentas.saldoInicial,
          valor: saldo,
          moneda: moneda,
          conSigno: true,
          ayuda: tarjeta || clase == 'loan' ? context.l10n.capSaldoDeudaAyuda : null,
          alCambiar: (int? v) => saldo = v,
        ),
        if (clase != 'cash')
          CampoTexto(
            etiqueta: tc.cuentas.entidad,
            valor: entidad,
            maximo: 60,
            mayusculas: TextCapitalization.words,
            alCambiar: (String v) => entidad = v,
          ),
        if (tarjeta) ...<Widget>[
          CampoDinero(
            etiqueta: tc.cuentas.cupo,
            valor: cupo,
            moneda: moneda,
            alCambiar: (int? v) => cupo = v,
          ),
          EnLinea(
            CampoNumero(
              etiqueta: tc.cuentas.diaCorte,
              valor: corte,
              cifras: 2,
              alCambiar: (int? v) => corte = v,
            ),
            CampoNumero(
              etiqueta: tc.cuentas.diaPago,
              valor: pago,
              cifras: 2,
              alCambiar: (int? v) => pago = v,
            ),
          ),
          CampoDinero(
            etiqueta: tc.cuentas.cuotaManejo,
            valor: manejo,
            moneda: moneda,
            alCambiar: (int? v) => manejo = v,
          ),
        ],
        if (clase != 'cash')
          EnLinea(
            CampoTasa(etiqueta: tc.comun.tasaEa, bp: tasa, alCambiar: (int? v) => tasa = v),
            CampoTexto(
              etiqueta: tc.cuentas.ultimosCuatro,
              valor: cuatro,
              maximo: 4,
              teclado: TextInputType.number,
              alCambiar: (String v) => cuatro = v,
            ),
          ),
        CampoInterruptor(
          etiqueta: tc.cuentas.enPatrimonio,
          valor: patrimonio,
          alCambiar: (bool v) => cambiar(() => patrimonio = v),
        ),
      ];
    },
    alGuardar: () => db.guardarCuenta(
      AccountsCompanion(
        name: Value<String>(nombre.trim()),
        kind: Value<String>(clase),
        institution: Value<String?>(entidad.trim().isEmpty ? null : entidad.trim()),
        currency: Value<String>(moneda),
        openingBalanceMinor: Value<int>(saldo ?? 0),
        creditLimitMinor: Value<int?>(clase == 'credit_card' ? cupo : null),
        statementDay: Value<int?>(clase == 'credit_card' ? corte : null),
        dueDay: Value<int?>(clase == 'credit_card' ? pago : null),
        handlingFeeMinor: Value<int?>(clase == 'credit_card' ? manejo : null),
        annualRateBp: Value<int?>(tasa),
        lastFour: Value<String?>(cuatro.isEmpty ? null : cuatro),
        includeInNetWorth: Value<bool>(patrimonio),
      ),
      id: cuenta?.id,
    ),
    avisoEliminar: tc.cuentas.borrarMensaje,
    alEliminar: cuenta == null || enUso ? null : () => db.borrarCuenta(cuenta.id),
  );
}

class _Tarjeta extends ConsumerWidget {
  const _Tarjeta(this.t);

  final EstadoTarjeta t;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ScColors c = context.sc;
    final TextosCapital tc = context.tc;
    final String m = t.cuenta.currency;
    final int? uso = t.usoPct;
    return TarjetaBase(
      onTap: () => unawaited(formCuenta(context, ref.read(appDatabaseProvider), cuenta: t.cuenta)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const InsigniaIcono(icono: Icons.credit_card_rounded),
              const SizedBox(width: ScSpace.m),
              Expanded(child: Text(t.cuenta.name, style: context.text.titleMedium)),
            ],
          ),
          const SizedBox(height: ScSpace.l),
          Cifra(rotulo: tc.tarjetas.deuda, valor: dinero(t.deuda, m), grande: true),
          if (uso != null) ...<Widget>[
            const SizedBox(height: ScSpace.m),
            ScProgressBar(
              value: (uso / 100).clamp(0, 1).toDouble(),
              color: uso >= 80
                  ? c.danger
                  : uso >= 50
                  ? c.warning
                  : c.success,
              semanticsLabel: tc.tarjetas.uso,
            ),
            const SizedBox(height: 6),
            Text(
              '${tc.tarjetas.uso}: ${enPorciento(uso)} · ${tc.cuentas.cupo} ${dinero(t.cuenta.creditLimitMinor, m)}',
              style: context.type.caption,
            ),
          ],
          const SizedBox(height: ScSpace.l),
          RejillaCifras(<Widget>[
            if (t.proximoCorte != null)
              Cifra(
                rotulo: tc.tarjetas.proximoCorte,
                valor: context.fechaCorta(clave(t.proximoCorte!)),
              ),
            if (t.proximoPago != null)
              Cifra(
                rotulo: tc.tarjetas.proximoPago,
                valor: context.fechaCorta(clave(t.proximoPago!)),
              ),
            if (t.diaOptimo != null)
              Cifra(
                rotulo: tc.tarjetas.diaOptimo,
                valor: context.fechaCorta(clave(t.diaOptimo!)),
                tono: c.success,
              ),
            if (t.manejoAnual != null)
              Cifra(rotulo: tc.tarjetas.manejoAnual, valor: dinero(t.manejoAnual, m)),
          ]),
          if (t.diasDeGracia != null)
            Nota(
              tc.tarjetas.graciaHoy(t.diasDeGracia!),
              margen: const EdgeInsets.only(top: ScSpace.m),
            ),
        ],
      ),
    );
  }
}

/// Cuotas o contado, y lo que cuesta un adelanto en efectivo.
class _Simuladores extends StatefulWidget {
  const _Simuladores();

  @override
  State<_Simuladores> createState() => _SimuladoresState();
}

class _SimuladoresState extends State<_Simuladores> {
  int? _compra, _avance, _comision;
  int? _cuotas = 12, _tasa = 2500, _cuotasAvance = 12;

  @override
  Widget build(BuildContext context) {
    final TextosCapital tc = context.tc;
    final TextosCapitalTarjetas t = tc.tarjetas;
    final String m = monedaPrincipal;
    final CostoCuotas? c = (_compra ?? 0) > 0 && (_cuotas ?? 0) > 0 && _tasa != null
        ? costoCuotas(_compra!, _cuotas!.clamp(1, 120), _tasa!)
        : null;
    final CostoAvance? a = (_avance ?? 0) > 0 && (_cuotasAvance ?? 0) > 0 && _tasa != null
        ? costoAvance(_avance!, _cuotasAvance!.clamp(1, 120), _tasa!, _comision ?? 0)
        : null;
    Widget tasa() => CampoTasa(
      etiqueta: tc.comun.tasaEa,
      bp: _tasa,
      alCambiar: (int? v) => setState(() => _tasa = v),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SectionHead(title: t.simulador, subtitle: t.simuladorSub),
        TarjetaBase(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              CampoDinero(
                etiqueta: t.compra,
                valor: _compra,
                moneda: m,
                alCambiar: (int? v) => setState(() => _compra = v),
              ),
              const SizedBox(height: 14),
              EnLinea(
                CampoNumero(
                  etiqueta: t.numeroCuotas,
                  valor: _cuotas,
                  cifras: 3,
                  alCambiar: (int? v) => setState(() => _cuotas = v),
                ),
                tasa(),
              ),
              if (c != null) ...<Widget>[
                const SizedBox(height: ScSpace.l),
                RejillaCifras(<Widget>[
                  Cifra(rotulo: t.cuotaMensual, valor: dinero(c.cuota, m)),
                  Cifra(rotulo: t.totalPagado, valor: dinero(c.total, m)),
                  Cifra(
                    rotulo: t.intereses,
                    valor: dinero(c.intereses, m),
                    tono: c.intereses > 0 ? context.sc.warning : null,
                  ),
                ]),
              ],
            ],
          ),
        ),
        SectionHead(title: t.avance, subtitle: t.avanceSub),
        TarjetaBase(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              CampoDinero(
                etiqueta: t.montoAvance,
                valor: _avance,
                moneda: m,
                alCambiar: (int? v) => setState(() => _avance = v),
              ),
              const SizedBox(height: 14),
              CampoDinero(
                etiqueta: t.comision,
                valor: _comision,
                moneda: m,
                alCambiar: (int? v) => setState(() => _comision = v),
              ),
              const SizedBox(height: 14),
              EnLinea(
                CampoNumero(
                  etiqueta: t.numeroCuotas,
                  valor: _cuotasAvance,
                  cifras: 3,
                  alCambiar: (int? v) => setState(() => _cuotasAvance = v),
                ),
                tasa(),
              ),
              if (a != null) ...<Widget>[
                const SizedBox(height: ScSpace.l),
                RejillaCifras(<Widget>[
                  Cifra(rotulo: t.cuotaMensual, valor: dinero(a.cuota, m)),
                  Cifra(rotulo: t.totalPagado, valor: dinero(a.total, m)),
                ]),
                Nota(
                  t.sobrecosto(porcentaje(a.sobrecostoBp, maximo: 1)),
                  icono: Icons.warning_amber_rounded,
                  margen: const EdgeInsets.only(top: ScSpace.m),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Cdt extends ConsumerWidget {
  const _Cdt(this.c);

  final CdtConRendimiento c;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextosCapital tc = context.tc;
    final AppDatabase db = ref.read(appDatabaseProvider);
    final Cdt f = c.fila;
    final bool cerrado = f.closedAt != null;
    return TarjetaBase(
      onTap: () => unawaited(formCdt(context, db, cdt: f)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Extremos(
            texto: f.institution,
            cifra: cerrado ? tc.cdts.cerrado : context.cuando(clave(c.vence)),
            estilo: context.text.titleMedium,
            estiloCifra: context.type.caption,
          ),
          const SizedBox(height: ScSpace.m),
          Cifra(rotulo: tc.cdts.capital, valor: dinero(f.principalMinor, f.currency), grande: true),
          const SizedBox(height: ScSpace.m),
          ScProgressBar(
            value: cerrado ? 1 : (1 - c.diasRestantes / f.termDays).clamp(0, 1).toDouble(),
            semanticsLabel: tc.cdts.vence,
          ),
          const SizedBox(height: ScSpace.l),
          RejillaCifras(<Widget>[
            Cifra(
              rotulo: tc.cdts.neto,
              valor: dinero(c.rendimiento.neto, f.currency, signo: true),
              tono: context.sc.success,
            ),
            Cifra(rotulo: tc.cdts.vence, valor: context.fechaCorta(clave(c.vence))),
            Cifra(rotulo: tc.cdts.bruto, valor: dinero(c.rendimiento.bruto, f.currency)),
            Cifra(rotulo: tc.cdts.retenido, valor: dinero(c.rendimiento.retencion, f.currency)),
          ]),
          const SizedBox(height: ScSpace.m),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton(
              onPressed: () => unawaited(intentar(context, () => db.cerrarCdt(f.id, !cerrado))),
              child: Text(cerrado ? tc.cdts.reabrir : tc.cdts.cerrar),
            ),
          ),
        ],
      ),
    );
  }
}

Future<bool> formCdt(BuildContext context, AppDatabase db, {Cdt? cdt}) {
  final TextosCapital tc = context.tc;
  String entidad = cdt?.institution ?? '', moneda = cdt?.currency ?? monedaPrincipal;
  String apertura = cdt?.openedOn ?? clave(hoy());
  int? capital = cdt?.principalMinor, tasa = cdt?.annualRateBp, plazo = cdt?.termDays ?? 90;
  int? retencion = cdt?.withholdingBp ?? 400;
  bool renovar = cdt?.autoRenew ?? false;
  return mostrarFormulario(
    context,
    titulo: cdt == null ? tc.cdts.nuevo : tc.comun.editar,
    listo: () =>
        entidad.trim().isNotEmpty && (capital ?? 0) > 0 && tasa != null && (plazo ?? 0) > 0,
    campos: (BuildContext context, StateSetter cambiar) => <Widget>[
      CampoTexto(
        etiqueta: tc.cdts.entidad,
        valor: entidad,
        maximo: 60,
        foco: cdt == null,
        mayusculas: TextCapitalization.words,
        alCambiar: (String v) => cambiar(() => entidad = v),
      ),
      CampoMoneda(valor: moneda, alElegir: (String v) => cambiar(() => moneda = v)),
      CampoDinero(
        etiqueta: tc.cdts.capital,
        valor: capital,
        moneda: moneda,
        alCambiar: (int? v) => cambiar(() => capital = v),
      ),
      EnLinea(
        CampoTasa(
          etiqueta: tc.comun.tasaEa,
          bp: tasa,
          alCambiar: (int? v) => cambiar(() => tasa = v),
        ),
        CampoNumero(
          etiqueta: tc.cdts.plazo,
          valor: plazo,
          alCambiar: (int? v) => cambiar(() => plazo = v),
        ),
      ),
      EnLinea(
        CampoTasa(
          etiqueta: tc.cdts.retencion,
          bp: retencion,
          alCambiar: (int? v) => cambiar(() => retencion = v),
        ),
        CampoFecha(
          etiqueta: tc.cdts.apertura,
          valor: apertura,
          alElegir: (String? v) => cambiar(() => apertura = v ?? apertura),
        ),
      ),
      if ((capital ?? 0) > 0 && tasa != null && (plazo ?? 0) > 0)
        Cifra(
          rotulo: tc.cdts.neto,
          valor: dinero(rendimientoCdt(capital!, tasa!, plazo!, retencion ?? 0).neto, moneda),
          tono: context.sc.success,
        ),
      CampoInterruptor(
        etiqueta: tc.cdts.renovacion,
        valor: renovar,
        alCambiar: (bool v) => cambiar(() => renovar = v),
      ),
    ],
    alGuardar: () => db.guardarCdt(
      TermDepositsCompanion(
        institution: Value<String>(entidad.trim()),
        principalMinor: Value<int>(capital!),
        currency: Value<String>(moneda),
        annualRateBp: Value<int>(tasa!),
        termDays: Value<int>(plazo!),
        withholdingBp: Value<int>(retencion ?? 0),
        openedOn: Value<String>(apertura),
        autoRenew: Value<bool>(renovar),
      ),
      id: cdt?.id,
    ),
    avisoEliminar: context.l10n.capBorrarConfirmar(cdt?.institution ?? ''),
    alEliminar: cdt == null ? null : () => db.borrarCdt(cdt.id),
  );
}
