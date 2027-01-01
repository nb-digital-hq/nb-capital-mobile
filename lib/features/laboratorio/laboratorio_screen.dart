import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import '../../core/datos.dart';
import '../../core/dominio/calculadoras.dart';
import '../../core/dominio/dinero.dart';
import '../../core/dominio/tasas.dart';
import '../../core/l10n/l10n.dart';
import '../../core/network/precios_service.dart';
import '../../shared/capital/fechas_texto.dart';
import '../../shared/capital/formulario.dart';
import '../../shared/capital/graficos.dart';
import '../../shared/capital/piezas.dart';
import '../../shared/theme/sc_colors.dart';
import '../../shared/theme/sc_tokens.dart';
import '../../shared/widgets/section_head.dart';
import '../../shared/widgets/tarjeta_base.dart';

/// Un importe de ejemplo en cualquier moneda: 5.000 dólares o sus veinte millones de pesos.
int _ejemplo(int dolares) =>
    dolares *
    (const <String, int>{
          'COP': 4000, 'CLP': 900, 'ARS': 1000, 'MXN': 18, 'CRC': 500, 'DOP': 60, 'UYU': 40, //
        }[monedaPrincipal] ??
        1) *
    100;

/// Calculadoras para decidir con números.
class LaboratorioScreen extends ConsumerStatefulWidget {
  const LaboratorioScreen({super.key});

  @override
  ConsumerState<LaboratorioScreen> createState() => _LaboratorioScreenState();
}

class _LaboratorioScreenState extends ConsumerState<LaboratorioScreen> {
  String? _vista;

  // Amortización.
  int? _aCapital = _ejemplo(5000), _aTasa = 1800, _aPlazo = 36, _aExtra;
  // Interés compuesto.
  int? _iInicial = _ejemplo(1000), _iAporte = _ejemplo(100), _iTasa = 1000, _iAnos = 10;
  // Abono a capital.
  int? _bSaldo = _ejemplo(8000), _bTasa = 1800, _bMeses = 48, _bAbono = _ejemplo(1000);
  // CDT.
  int? _dCapital = _ejemplo(2500), _dTasa = 1000, _dDias = 360, _dRet = 400;
  // Conversor.
  int? _xMonto = 10000;
  String _xDe = monedaPrincipal == 'USD' ? 'EUR' : 'USD', _xA = monedaPrincipal;
  bool _buscando = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _vista ??= GoRouterState.of(context).uri.queryParameters['vista'] ?? 'amortizacion';
  }

  @override
  Widget build(BuildContext context) {
    final TextosCapitalLaboratorio t = context.tc.laboratorio;
    return PantallaModulo(
      titulo: t.titulo,
      clave: 'laboratorio-$_vista',
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
          child: CampoOpcion<String>(
            etiqueta: context.l10n.capCalculadora,
            opciones: t.pestanas,
            valor: _vista!,
            iconos: (String v) => switch (v) {
              'amortizacion' => Icons.table_rows_outlined,
              'compuesto' => Icons.trending_up_rounded,
              'abono' => Icons.content_cut_rounded,
              'cdt' => Icons.account_balance_outlined,
              _ => Icons.currency_exchange_rounded,
            },
            alElegir: (String v) => setState(() => _vista = v),
          ),
        ),
        ...switch (_vista) {
          'compuesto' => _compuesto(context),
          'abono' => _abono(context),
          'cdt' => _cdt(context),
          'divisas' => _divisas(context),
          _ => _amortizacion(context),
        },
      ],
    );
  }

  Widget _tarjeta(List<Widget> campos) => TarjetaBase(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final (int i, Widget c) in campos.indexed) ...<Widget>[
          if (i > 0) const SizedBox(height: 14),
          c,
        ],
      ],
    ),
  );

  Widget _dinero(String etiqueta, int? valor, ValueChanged<int?> fijar, {String? moneda}) =>
      CampoDinero(
        etiqueta: etiqueta,
        valor: valor,
        moneda: moneda ?? monedaPrincipal,
        alCambiar: (int? v) => setState(() => fijar(v)),
      );

  Widget _tasa(int? bp, ValueChanged<int?> fijar, {String? etiqueta}) => CampoTasa(
    etiqueta: etiqueta ?? context.tc.comun.tasaEa,
    bp: bp,
    alCambiar: (int? v) => setState(() => fijar(v)),
  );

  Widget _numero(String etiqueta, int? valor, ValueChanged<int?> fijar) => CampoNumero(
    etiqueta: etiqueta,
    valor: valor,
    alCambiar: (int? v) => setState(() => fijar(v)),
  );

  List<Widget> _amortizacion(BuildContext context) {
    final TextosCapitalLaboratorio t = context.tc.laboratorio;
    final String m = monedaPrincipal;
    final bool listo = (_aCapital ?? 0) > 0 && _aTasa != null && (_aPlazo ?? 0) > 0;
    final Amortizacion? a = listo
        ? amortizar(_aCapital!, _aTasa!, _aPlazo!.clamp(1, 600), extra: _aExtra ?? 0)
        : null;
    return <Widget>[
      _tarjeta(<Widget>[
        _dinero(t.capital, _aCapital, (int? v) => _aCapital = v),
        EnLinea(
          _tasa(_aTasa, (int? v) => _aTasa = v),
          _numero(t.plazo, _aPlazo, (int? v) => _aPlazo = v),
        ),
        _dinero(t.extraMensual, _aExtra, (int? v) => _aExtra = v),
      ]),
      if (a != null) ...<Widget>[
        _tarjeta(<Widget>[
          Cifra(rotulo: t.cuota, valor: dinero(a.cuota, m), grande: true),
          RejillaCifras(<Widget>[
            Cifra(rotulo: t.totalIntereses, valor: dinero(a.totalIntereses, m)),
            Cifra(rotulo: t.plazoResultado, valor: context.tc.comun.meses(a.meses)),
          ]),
          if (a.tabla.length > 12) ...<Widget>[
            GraficoBarras(
              valores: <int>[
                _aCapital!,
                for (int i = 11; i < a.tabla.length; i += 12) a.tabla[i].saldo,
              ],
              primera: 0,
              descripcion: t.saldoPorAno,
            ),
            Text(t.saldoPorAno, style: context.type.caption),
          ],
        ]),
        TarjetaBase(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 4),
          child: ExpansionTile(
            tilePadding: EdgeInsets.zero,
            shape: const Border(),
            title: Text(context.l10n.capMesAMes, style: context.type.label),
            children: <Widget>[
              for (final FilaAmortizacion f in a.tabla)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: <Widget>[
                      SizedBox(width: 34, child: Text('${f.mes}', style: context.type.label)),
                      Expanded(
                        child: Text(
                          '${t.interes} ${dinero(f.interes, m)}\n'
                          '${t.abonoCapital} ${dinero(f.capital, m)}',
                          style: context.type.caption,
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          Text(dinero(f.saldo, m), style: context.type.label),
                          Text(t.saldo, style: context.type.caption),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    ];
  }

  List<Widget> _compuesto(BuildContext context) {
    final TextosCapitalLaboratorio t = context.tc.laboratorio;
    final String m = monedaPrincipal;
    final Crecimiento? g = _iTasa != null && (_iAnos ?? 0) > 0
        ? interesCompuesto(_iInicial ?? 0, _iAporte ?? 0, _iTasa!, _iAnos!.clamp(1, 60))
        : null;
    return <Widget>[
      _tarjeta(<Widget>[
        _dinero(t.inicial, _iInicial, (int? v) => _iInicial = v),
        _dinero(t.aporte, _iAporte, (int? v) => _iAporte = v),
        EnLinea(
          _tasa(_iTasa, (int? v) => _iTasa = v),
          _numero(t.anos, _iAnos, (int? v) => _iAnos = v),
        ),
      ]),
      if (g != null)
        _tarjeta(<Widget>[
          Cifra(rotulo: t.final_, valor: dinero(g.total, m), grande: true),
          RejillaCifras(<Widget>[
            Cifra(rotulo: t.aportado, valor: dinero(g.aportado, m)),
            Cifra(rotulo: t.rendimiento, valor: dinero(g.rendimiento, m), tono: context.sc.success),
          ]),
          GraficoBarras(valores: g.porAno, descripcion: t.anos),
        ]),
    ];
  }

  List<Widget> _abono(BuildContext context) {
    final TextosCapitalLaboratorio t = context.tc.laboratorio;
    final String m = monedaPrincipal;
    final bool listo =
        (_bSaldo ?? 0) > 0 && _bTasa != null && (_bMeses ?? 0) > 0 && (_bAbono ?? 0) > 0;
    final ImpactoAbonoCapital? i = listo
        ? abonoACapital(_bSaldo!, _bTasa!, _bMeses!.clamp(1, 600), _bAbono!)
        : null;
    Widget opcion(String titulo, String detalle, int ahorro) => _tarjeta(<Widget>[
      Text(titulo, style: context.text.titleMedium),
      Text(detalle, style: context.type.body),
      Text(
        t.ahorro(dinero(ahorro, m)),
        style: context.type.label.copyWith(color: context.sc.success, fontSize: 15),
      ),
    ]);
    return <Widget>[
      _tarjeta(<Widget>[
        _dinero(t.saldoActual, _bSaldo, (int? v) => _bSaldo = v),
        EnLinea(
          _tasa(_bTasa, (int? v) => _bTasa = v),
          _numero(t.mesesRestantes, _bMeses, (int? v) => _bMeses = v),
        ),
        _dinero(t.abono, _bAbono, (int? v) => _bAbono = v),
      ]),
      if (i != null) ...<Widget>[
        opcion(t.reducirPlazo, t.mesesMenos(i.mesesAntes, i.mesesDespues), i.ahorroPlazo),
        opcion(t.reducirCuota, t.cuotaNueva(dinero(i.cuotaNueva, m)), i.ahorroCuota),
      ],
    ];
  }

  List<Widget> _cdt(BuildContext context) {
    final TextosCapital tc = context.tc;
    final TextosCapitalLaboratorio t = tc.laboratorio;
    final String m = monedaPrincipal;
    final RendimientoCdt? r = (_dCapital ?? 0) > 0 && _dTasa != null && (_dDias ?? 0) > 0
        ? rendimientoCdt(_dCapital!, _dTasa!, _dDias!.clamp(1, 3650), _dRet ?? 0)
        : null;
    return <Widget>[
      _tarjeta(<Widget>[
        _dinero(t.capital, _dCapital, (int? v) => _dCapital = v),
        EnLinea(
          _tasa(_dTasa, (int? v) => _dTasa = v),
          _numero(t.dias, _dDias, (int? v) => _dDias = v),
        ),
        _tasa(_dRet, (int? v) => _dRet = v, etiqueta: tc.cdts.retencion),
      ]),
      if (r != null)
        _tarjeta(<Widget>[
          Cifra(
            rotulo: tc.cdts.neto,
            valor: dinero(r.neto, m, signo: true),
            tono: context.sc.success,
            grande: true,
          ),
          RejillaCifras(<Widget>[
            Cifra(rotulo: t.rendimientoBruto, valor: dinero(r.bruto, m)),
            Cifra(rotulo: tc.cdts.retenido, valor: dinero(r.retencion, m)),
            Cifra(rotulo: tc.comun.total, valor: dinero(_dCapital! + r.neto, m)),
          ]),
        ]),
    ];
  }

  Future<void> _actualizar() async {
    setState(() => _buscando = true);
    try {
      final int n = await ref.read(preciosServiceProvider).actualizarTasas();
      if (mounted) avisar(context, context.tc.comun.actualizadas(n));
    } on Object {
      if (mounted) avisar(context, context.l10n.capSinConexion);
    } finally {
      if (mounted) setState(() => _buscando = false);
    }
  }

  List<Widget> _divisas(BuildContext context) {
    final TextosCapital tc = context.tc;
    final TextosCapitalLaboratorio t = tc.laboratorio;
    final List<Tasa> tasas = ref.watch(tasasProvider).value ?? const <Tasa>[];
    final int? r = _xMonto == null ? null : Cambio(tasas).convertir(_xMonto!, _xDe, _xA);
    return <Widget>[
      _tarjeta(<Widget>[
        _dinero(tc.comun.monto, _xMonto, (int? v) => _xMonto = v, moneda: _xDe),
        CampoOpcion<String>(
          etiqueta: t.de,
          opciones: tc.monedas,
          valor: _xDe,
          alElegir: (String v) => setState(() => _xDe = v),
        ),
        CampoOpcion<String>(
          etiqueta: t.a,
          opciones: tc.monedas,
          valor: _xA,
          alElegir: (String v) => setState(() => _xA = v),
        ),
        if (r != null)
          Cifra(rotulo: t.resultado, valor: dinero(r, _xA), grande: true)
        else if (_xMonto != null)
          Nota(t.sinTasa, margen: EdgeInsets.zero),
      ]),
      SectionHead(title: t.tasas),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: ScSpace.gutter),
        child: Wrap(
          spacing: 10,
          runSpacing: 8,
          children: <Widget>[
            FilledButton.tonalIcon(
              onPressed: _buscando ? null : () => unawaited(_actualizar()),
              icon: const Icon(Icons.refresh_rounded, size: 20),
              label: Text(tc.comun.enLinea),
            ),
            OutlinedButton(
              onPressed: () => unawaited(_formTasa(context, ref.read(appDatabaseProvider), _xDe)),
              child: Text(t.fijar),
            ),
          ],
        ),
      ),
      Nota(context.l10n.capTasasPrivacidad, icono: Icons.lock_outline_rounded),
      if (tasas.isNotEmpty)
        TarjetaFilas(
          filas: <Widget>[
            for (final Tasa x in tasas)
              FilaDinero(
                icono: Icons.currency_exchange_rounded,
                titulo: t.tasa(x.currency, x.base),
                detalle: '${t.origen[x.source] ?? ''} · ${context.fechaCorta(x.asOf)}',
                cifra: precioUnitario((x.rate * 100000000).round(), x.base),
                alTocar: () => unawaited(
                  _formTasa(context, ref.read(appDatabaseProvider), x.currency, actual: x),
                ),
              ),
          ],
        ),
    ];
  }
}

Future<bool> _formTasa(BuildContext context, AppDatabase db, String de, {Tasa? actual}) {
  final TextosCapitalLaboratorio t = context.tc.laboratorio;
  String moneda = de == monedaPrincipal && actual == null ? (de == 'USD' ? 'EUR' : 'USD') : de;
  final String base = actual?.base ?? monedaPrincipal;
  String escrito = actual == null ? '' : '${actual.rate}'.replaceAll('.', separadorDecimal);
  double valor() => double.tryParse(escrito.replaceAll(',', '.')) ?? 0;
  return mostrarFormulario(
    context,
    titulo: t.fijar,
    listo: () => valor() > 0 && moneda != base,
    campos: (BuildContext context, StateSetter cambiar) => <Widget>[
      if (actual == null)
        CampoMoneda(valor: moneda, alElegir: (String v) => cambiar(() => moneda = v)),
      CampoTexto(
        etiqueta: t.tasa(moneda, base),
        valor: escrito,
        foco: true,
        teclado: const TextInputType.numberWithOptions(decimal: true),
        formato: formatoDecimal,
        alCambiar: (String v) => cambiar(() => escrito = v),
      ),
    ],
    alGuardar: () => db.fijarTasa(moneda, base, valor()),
  );
}
