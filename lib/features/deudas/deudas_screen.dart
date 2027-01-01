import 'dart:async';
import 'dart:math' as math;

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import '../../core/datos.dart';
import '../../core/dominio/calculadoras.dart';
import '../../core/dominio/cuentas.dart';
import '../../core/dominio/deudas.dart';
import '../../core/dominio/dinero.dart';
import '../../core/dominio/fechas.dart';
import '../../core/l10n/l10n.dart';
import '../../shared/capital/fechas_texto.dart';
import '../../shared/capital/formulario.dart';
import '../../shared/capital/graficos.dart';
import '../../shared/capital/piezas.dart';
import '../../shared/theme/sc_colors.dart';
import '../../shared/theme/sc_tokens.dart';
import '../../shared/widgets/extremos.dart';
import '../../shared/widgets/progress_bar.dart';
import '../../shared/widgets/section_head.dart';
import '../../shared/widgets/tarjeta_base.dart';
import '../../shared/widgets/top_bar.dart';

/// Lo que se debe y el camino más corto para salir.
class DeudasScreen extends ConsumerWidget {
  const DeudasScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextosCapitalDeudas t = context.tc.deudas;
    final AppDatabase db = ref.read(appDatabaseProvider);
    // A mano para los formularios.
    final List<CuentaConSaldo> cuentas =
        ref.watch(cuentasProvider).value ?? const <CuentaConSaldo>[];
    return PantallaModulo(
      titulo: t.titulo,
      clave: 'deudas',
      accion: TopBarAction(
        icon: Icons.add_rounded,
        tooltip: t.nueva,
        onPressed: () => unawaited(_formDeuda(context, db)),
      ),
      children: <Widget>[
        Leido<List<DeudaConAvance>>(
          deudasProvider,
          builder: (BuildContext context, List<DeudaConAvance> v) {
            if (v.isEmpty) {
              return Vacio(
                icono: Icons.request_quote_outlined,
                texto: t.vacio,
                accion: t.nueva,
                alTocar: () => unawaited(_formDeuda(context, db)),
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (final DeudaConAvance d in v) _Deuda(d, cuentas),
                if (v.any((DeudaConAvance d) => !d.cerrada && d.fila.balanceMinor > 0))
                  _Descompresor(v),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _Deuda extends ConsumerWidget {
  const _Deuda(this.d, this.cuentas);

  final DeudaConAvance d;
  final List<CuentaConSaldo> cuentas;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ScColors c = context.sc;
    final TextosCapital tc = context.tc;
    final AppDatabase db = ref.read(appDatabaseProvider);
    final Deuda f = d.fila;
    return TarjetaBase(
      onTap: () => unawaited(_formDeuda(context, db, deuda: f)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(f.name, style: context.text.titleMedium),
          const SizedBox(height: 2),
          Text(
            <String?>[tc.deudas.tipos[f.kind], f.lender].nonNulls.join(' · '),
            style: context.type.caption,
          ),
          const SizedBox(height: ScSpace.m),
          if (d.cerrada)
            Text(tc.deudas.cerrada, style: context.type.metricM.copyWith(color: c.success))
          else
            Cifra(
              rotulo: tc.deudas.saldoActual,
              valor: dinero(f.balanceMinor, f.currency),
              grande: true,
            ),
          const SizedBox(height: ScSpace.m),
          ScProgressBar(
            value: d.avancePct / 100,
            color: c.success,
            semanticsLabel: tc.deudas.avance(enPorciento(d.avancePct)),
          ),
          const SizedBox(height: 6),
          Text(tc.deudas.avance(enPorciento(d.avancePct)), style: context.type.caption),
          const SizedBox(height: ScSpace.l),
          RejillaCifras(<Widget>[
            Cifra(rotulo: tc.deudas.cuotaMinima, valor: dinero(f.minPaymentMinor, f.currency)),
            Cifra(
              rotulo: context.l10n.capTasa,
              valor: '${porcentaje(f.annualRateBp)} ${tc.comun.ea}',
            ),
            if (d.interesesPagados > 0)
              Cifra(
                rotulo: tc.deudas.interesesPagados,
                valor: dinero(d.interesesPagados, f.currency),
              ),
            if (f.dueDay != null && !d.cerrada)
              Cifra(
                rotulo: tc.cuentas.diaPago,
                valor: context.fechaCorta(clave(proximoDiaDelMes(hoy(), f.dueDay!))),
              ),
          ]),
          const SizedBox(height: ScSpace.l),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: <Widget>[
              if (!d.cerrada)
                FilledButton(
                  onPressed: () => unawaited(_formPago(context, db, d, cuentas)),
                  child: Text(tc.deudas.abonar),
                ),
              if (d.ultimoPago != null)
                TextButton(
                  onPressed: () async {
                    if (await confirmar(
                          context,
                          titulo: tc.deudas.deshacer,
                          mensaje: tc.deudas.deshacerMensaje,
                          accion: tc.deudas.deshacer,
                        ) &&
                        context.mounted) {
                      await intentar(context, () => db.deshacerPagoDeuda(f.id));
                    }
                  },
                  child: Text(tc.deudas.deshacer),
                ),
            ],
          ),
          if (d.ultimoPago != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                tc.deudas.ultimoPago(context.fechaCorta(d.ultimoPago)),
                style: context.type.caption,
              ),
            ),
        ],
      ),
    );
  }
}

Future<bool> _formPago(
  BuildContext context,
  AppDatabase db,
  DeudaConAvance d,
  List<CuentaConSaldo> cuentas,
) {
  final TextosCapital tc = context.tc;
  final Deuda f = d.fila;
  int? monto = f.minPaymentMinor > 0 ? math.min(f.minPaymentMinor, f.balanceMinor) : null;
  int? extra;
  String fecha = clave(hoy());
  final Map<int?, String> opciones = <int?, String>{
    null: tc.comun.ninguna,
    for (final CuentaConSaldo c in cuentas)
      if (!c.fila.archived) c.fila.id: '${c.fila.name} · ${dinero(c.saldo, c.fila.currency)}',
  };
  int? cuenta = opciones.containsKey(f.accountId) ? f.accountId : null;
  return mostrarFormulario(
    context,
    titulo: tc.deudas.abonar,
    listo: () => (monto ?? 0) > 0 && (extra ?? 0) <= (monto ?? 0),
    campos: (BuildContext context, StateSetter cambiar) => <Widget>[
      Text(
        '${f.name} · ${tc.deudas.saldoActual}: ${dinero(f.balanceMinor, f.currency)}',
        style: context.type.body,
      ),
      CampoDinero(
        etiqueta: tc.comun.monto,
        valor: monto,
        moneda: f.currency,
        foco: true,
        alCambiar: (int? v) => cambiar(() => monto = v),
      ),
      CampoDinero(
        etiqueta: tc.deudas.extra,
        valor: extra,
        moneda: f.currency,
        alCambiar: (int? v) => cambiar(() => extra = v),
      ),
      CampoOpcion<int?>(
        etiqueta: tc.deudas.desdeCuenta,
        opciones: opciones,
        valor: cuenta,
        alElegir: (int? v) => cambiar(() => cuenta = v),
      ),
      CampoFecha(
        etiqueta: tc.comun.fecha,
        valor: fecha,
        alElegir: (String? v) => cambiar(() => fecha = v ?? fecha),
      ),
    ],
    alGuardar: () => db.pagarDeuda(f.id, monto!, extra: extra ?? 0, fecha: fecha, cuenta: cuenta),
  );
}

Future<bool> _formDeuda(BuildContext context, AppDatabase db, {Deuda? deuda}) {
  final TextosCapital tc = context.tc;
  final TextosCapitalDeudas t = tc.deudas;
  String nombre = deuda?.name ?? '', acreedor = deuda?.lender ?? '';
  String tipo = deuda?.kind ?? 'loan', moneda = deuda?.currency ?? monedaPrincipal;
  String inicio = deuda?.startedOn ?? clave(hoy());
  int? capital = deuda?.principalMinor, saldo = deuda?.balanceMinor;
  int? tasa = deuda?.annualRateBp, minima = deuda?.minPaymentMinor;
  int? dia = deuda?.dueDay, plazo = deuda?.termMonths;
  return mostrarFormulario(
    context,
    titulo: deuda == null ? t.nueva : t.editar,
    listo: () => nombre.trim().isNotEmpty && (capital ?? 0) > 0 && tasa != null,
    campos: (BuildContext context, StateSetter cambiar) => <Widget>[
      CampoTexto(
        etiqueta: tc.comun.nombre,
        valor: nombre,
        maximo: 60,
        foco: deuda == null,
        alCambiar: (String v) => cambiar(() => nombre = v),
      ),
      CampoOpcion<String>(
        etiqueta: tc.movimientos.tipo,
        opciones: t.tipos,
        valor: tipo,
        alElegir: (String v) => cambiar(() => tipo = v),
      ),
      CampoMoneda(valor: moneda, alElegir: (String v) => cambiar(() => moneda = v)),
      CampoDinero(
        etiqueta: t.capitalInicial,
        valor: capital,
        moneda: moneda,
        alCambiar: (int? v) => cambiar(() => capital = v),
      ),
      CampoDinero(
        etiqueta: t.saldoActual,
        valor: saldo,
        moneda: moneda,
        ayuda: context.l10n.capSaldoIgualAyuda,
        alCambiar: (int? v) => saldo = v,
      ),
      CampoTasa(
        etiqueta: tc.comun.tasaEa,
        bp: tasa,
        alCambiar: (int? v) => cambiar(() => tasa = v),
      ),
      CampoDinero(
        etiqueta: t.cuotaMinima,
        valor: minima,
        moneda: moneda,
        alCambiar: (int? v) => minima = v,
      ),
      EnLinea(
        CampoNumero(
          etiqueta: tc.cuentas.diaPago,
          valor: dia,
          cifras: 2,
          alCambiar: (int? v) => dia = v,
        ),
        CampoNumero(etiqueta: t.plazo, valor: plazo, cifras: 3, alCambiar: (int? v) => plazo = v),
      ),
      CampoFecha(
        etiqueta: t.inicio,
        valor: inicio,
        alElegir: (String? v) => cambiar(() => inicio = v ?? inicio),
      ),
      CampoTexto(
        etiqueta: t.acreedor,
        valor: acreedor,
        maximo: 60,
        mayusculas: TextCapitalization.words,
        alCambiar: (String v) => acreedor = v,
      ),
    ],
    alGuardar: () => db.guardarDeuda(
      DebtsCompanion(
        name: Value<String>(nombre.trim()),
        lender: Value<String?>(acreedor.trim().isEmpty ? null : acreedor.trim()),
        kind: Value<String>(tipo),
        principalMinor: Value<int>(capital!),
        balanceMinor: Value<int>(saldo ?? capital!),
        currency: Value<String>(moneda),
        annualRateBp: Value<int>(tasa!),
        minPaymentMinor: Value<int>(minima ?? 0),
        dueDay: Value<int?>(dia),
        termMonths: Value<int?>(plazo),
        startedOn: Value<String>(inicio),
      ),
      id: deuda?.id,
    ),
    avisoEliminar: context.l10n.capBorrarConfirmar(deuda?.name ?? ''),
    alEliminar: deuda == null ? null : () => db.borrarDeuda(deuda.id),
  );
}

/// Cuánto destinar cada mes y en qué orden pagar: bola de nieve o avalancha.
class _Descompresor extends StatefulWidget {
  const _Descompresor(this.deudas);

  final List<DeudaConAvance> deudas;

  @override
  State<_Descompresor> createState() => _DescompresorState();
}

class _DescompresorState extends State<_Descompresor> {
  int? _presupuesto, _extra;
  Estrategia _estrategia = Estrategia.avalancha;

  int get _minimo => widget.deudas
      .where((DeudaConAvance d) => !d.cerrada)
      .fold(0, (int s, DeudaConAvance d) => s + (d.cuotaBase ?? 0));

  @override
  void initState() {
    super.initState();
    _presupuesto = _minimo == 0 ? null : _minimo;
  }

  @override
  Widget build(BuildContext context) {
    final TextosCapital tc = context.tc;
    final TextosCapitalDeudas t = tc.deudas;
    final String m = monedaPrincipal;
    final int p = _presupuesto ?? 0;
    PlanDeDeudas plan(Estrategia e, [int mas = 0]) => planDeDeudas(widget.deudas, p + mas, e);
    final PlanDeDeudas? elegido = p > 0 ? plan(_estrategia) : null;
    final PlanDeDeudas? bola = p > 0 ? plan(Estrategia.bolaDeNieve) : null;
    final PlanDeDeudas? avalancha = p > 0 ? plan(Estrategia.avalancha) : null;
    final PlanDeDeudas? conExtra = p > 0 && (_extra ?? 0) > 0 ? plan(_estrategia, _extra!) : null;
    // Lo que se debe hoy y al cerrar cada año del plan.
    final List<int> anual = <int>[
      widget.deudas.fold(0, (int s, DeudaConAvance d) => s + (d.cerrada ? 0 : d.saldoBase ?? 0)),
      if (elegido != null)
        for (int i = 11; i < elegido.saldos.length; i += 12) elegido.saldos[i],
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SectionHead(title: t.estrategia, subtitle: t.estrategiaSub),
        TarjetaBase(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              CampoDinero(
                etiqueta: t.presupuesto,
                valor: _presupuesto,
                moneda: m,
                alCambiar: (int? v) => setState(() => _presupuesto = v),
              ),
              const SizedBox(height: 14),
              Segmentos<Estrategia>(
                opciones: <Estrategia, String>{
                  Estrategia.bolaDeNieve: t.bolaDeNieve,
                  Estrategia.avalancha: t.avalancha,
                },
                valor: _estrategia,
                alElegir: (Estrategia e) => setState(() => _estrategia = e),
              ),
              const SizedBox(height: 8),
              Text(
                _estrategia == Estrategia.avalancha ? t.avalanchaSub : t.bolaDeNieveSub,
                style: context.type.caption,
              ),
              if (elegido != null && !elegido.alcanza)
                Nota(
                  t.noAlcanza,
                  icono: Icons.warning_amber_rounded,
                  margen: const EdgeInsets.only(top: ScSpace.l),
                )
              else if (elegido != null) ...<Widget>[
                const SizedBox(height: ScSpace.l),
                Text(t.libreEn(tc.comun.meses(elegido.meses)), style: context.text.titleMedium),
                const SizedBox(height: 4),
                Text(
                  '${t.interesesTotales}: ${dinero(elegido.intereses, m)}',
                  style: context.type.body,
                ),
                if (anual.length > 1) ...<Widget>[
                  const SizedBox(height: ScSpace.l),
                  GraficoBarras(
                    valores: anual,
                    primera: hoy().year,
                    descripcion: tc.laboratorio.saldoPorAno,
                  ),
                  Text(tc.laboratorio.saldoPorAno, style: context.type.caption),
                ],
                const SizedBox(height: ScSpace.l),
                Text(t.orden, style: context.type.label),
                const SizedBox(height: 6),
                for (final (int i, Liquidacion l) in elegido.orden.indexed)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: <Widget>[
                        SizedBox(width: 24, child: Text('${i + 1}', style: context.type.label)),
                        Expanded(
                          child: Extremos(
                            texto: l.nombre,
                            cifra: t.liquidadaEn(l.mes),
                            estilo: context.type.body,
                            estiloCifra: context.type.caption,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (bola != null &&
                    avalancha != null &&
                    bola.alcanza &&
                    avalancha.alcanza &&
                    bola.intereses > avalancha.intereses)
                  Nota(
                    t.comparar(
                      math.max(0, bola.meses - avalancha.meses),
                      dinero(bola.intereses - avalancha.intereses, m),
                    ),
                    margen: const EdgeInsets.only(top: ScSpace.m),
                  ),
                const SizedBox(height: ScSpace.l),
                Text(t.impacto, style: context.type.label),
                const SizedBox(height: 10),
                CampoDinero(
                  etiqueta: t.extraMensual,
                  valor: _extra,
                  moneda: m,
                  alCambiar: (int? v) => setState(() => _extra = v),
                ),
                if (conExtra != null)
                  Nota(
                    t.ahorras(
                      elegido.meses - conExtra.meses,
                      dinero(elegido.intereses - conExtra.intereses, m),
                    ),
                    icono: Icons.trending_down_rounded,
                    margen: const EdgeInsets.only(top: ScSpace.m),
                  ),
              ],
              if (elegido != null && elegido.sinTasa.isNotEmpty)
                Nota(
                  tc.comun.sinTasa(elegido.sinTasa.join(', ')),
                  margen: const EdgeInsets.only(top: ScSpace.m),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
