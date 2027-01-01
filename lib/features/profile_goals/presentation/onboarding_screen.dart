import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/app_database.dart';
import '../../../core/dominio/perfil.dart';
import '../../../core/l10n/idioma.dart';
import '../../../core/l10n/l10n.dart';
import '../../../shared/capital/dias_de_pago.dart';
import '../../../shared/capital/formulario.dart';
import '../../../shared/capital/iconos.dart';
import '../../../shared/capital/piezas.dart';
import '../../../shared/theme/sc_colors.dart';
import '../../../shared/theme/sc_estilo.dart';
import '../../../shared/theme/sc_tokens.dart';
import '../../../shared/theme/theme_controller.dart';
import '../../../shared/widgets/sheet.dart';
import '../../../shared/widgets/tarjeta_base.dart';
import 'widgets/app_logo.dart';
import 'widgets/restaurar_copia.dart';
import 'widgets/settings/pc_link_section.dart';

/// La moneda con la que se vive en cada país; donde no hay una propia aquí, el dólar.
const Map<String, String> monedaDePais = <String, String>{
  'CO': 'COP',
  'MX': 'MXN',
  'AR': 'ARS',
  'CL': 'CLP',
  'PE': 'PEN',
  'UY': 'UYU',
  'GT': 'GTQ',
  'CR': 'CRC',
  'DO': 'DOP',
  'BR': 'BRL',
  'ES': 'EUR',
};

class _CuentaNueva {
  _CuentaNueva(this.nombre, this.tipo);

  String nombre;
  String tipo;
  int? saldo;
}

/// Primera vez: una portada con tres caminos (empezar, traer lo del PC o restaurar una
/// copia) y tres pasos cortos: tú, cuándo te pagan y tus cuentas.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const int _total = 3;

  int _paso = 0;
  bool _guardando = false;
  String _nombre = '';
  late String _pais;
  late String _moneda;
  Set<int> _dias = <int>{30};
  List<_CuentaNueva>? _cuentas;

  @override
  void initState() {
    super.initState();
    final String region = WidgetsBinding.instance.platformDispatcher.locale.countryCode ?? 'CO';
    _pais = textosEs.paises.containsKey(region) ? region : 'ZZ';
    _moneda = monedaDePais[_pais] ?? 'USD';
  }

  bool get _listo => switch (_paso) {
    1 => _nombre.trim().isNotEmpty,
    3 => _cuentas!.isNotEmpty && _cuentas!.every((_CuentaNueva c) => c.nombre.trim().isNotEmpty),
    _ => true,
  };

  void _ir(int paso) {
    unawaited(HapticFeedback.selectionClick());
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      // Las cuentas de partida se nombran al llegar, en el idioma que haya entonces.
      _cuentas ??= <_CuentaNueva>[
        _CuentaNueva(context.tc.bienvenida.cuentaBancaria, 'bank'),
        _CuentaNueva(context.tc.bienvenida.efectivo, 'cash'),
      ];
      _paso = paso;
    });
  }

  Future<void> _terminar() async {
    setState(() => _guardando = true);
    final AppDatabase db = ref.read(appDatabaseProvider);
    final String tema = ref.read(themeControllerProvider);
    final bool bien = await intentar(context, () async {
      await db.completarBienvenida(
        nombre: _nombre,
        moneda: _moneda,
        pais: _pais,
        dias: _dias.toList(),
        idioma: ref.read(localeActivoProvider).languageCode,
        cuentas: <AccountsCompanion>[
          for (final _CuentaNueva c in _cuentas!)
            AccountsCompanion(
              name: Value(c.nombre.trim()),
              kind: Value(c.tipo),
              currency: Value(_moneda),
              openingBalanceMinor: Value(c.saldo ?? 0),
            ),
        ],
      );
      await db.elegirTema(tema);
    });
    // Con perfil, el enrutador lleva a Hoy.
    if (mounted && !bien) setState(() => _guardando = false);
  }

  Future<void> _traerDelOrdenador() => mostrarHojaMenu<void>(
    context,
    builder: (_) => const Padding(
      padding: EdgeInsets.fromLTRB(ScSpace.gutter, 0, ScSpace.gutter, ScSpace.l),
      child: PcLinkSection(),
    ),
  );

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
    canPop: _paso == 0,
    onPopInvokedWithResult: (bool salio, _) {
      if (!salio && !_guardando) _ir(_paso - 1);
    },
    child: FondoApp(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(child: _paso == 0 ? _portada(context) : _asistente(context)),
      ),
    ),
  );

  Widget _portada(BuildContext context) {
    final TextosCapitalBienvenida t = context.tc.bienvenida;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints b) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: ScSpace.xl),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: b.maxHeight - ScSpace.xl * 2),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const AppLogo(size: 104),
              const SizedBox(height: ScSpace.l),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: ScSpace.xl),
                child: Column(
                  children: <Widget>[
                    Text(
                      context.l10n.onbWelcomeTitle,
                      textAlign: TextAlign.center,
                      style: context.text.displaySmall,
                    ),
                    const SizedBox(height: ScSpace.s),
                    Text(
                      context.l10n.onbWelcomeBody,
                      textAlign: TextAlign.center,
                      style: context.type.body,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: ScSpace.xl),
              for (final (IconData icono, String titulo, String texto, VoidCallback accion)
                  in <(IconData, String, String, VoidCallback)>[
                    (Icons.arrow_forward_rounded, t.empezar, t.empezarSub, () => _ir(1)),
                    (
                      Icons.computer_rounded,
                      context.l10n.capTraerDelOrdenador,
                      context.l10n.capTraerDelOrdenadorSub,
                      () => unawaited(_traerDelOrdenador()),
                    ),
                    (
                      Icons.settings_backup_restore_rounded,
                      t.copia,
                      t.copiaSub,
                      () => unawaited(restaurarDeArchivo(context, ref, preguntar: false)),
                    ),
                  ])
                _Camino(icono, titulo, texto, accion, principal: titulo == t.empezar),
            ],
          ),
        ),
      ),
    );
  }

  Widget _asistente(BuildContext context) {
    final TextosCapitalBienvenida t = context.tc.bienvenida;
    final (String titulo, String sub) = switch (_paso) {
      1 => (t.sobreTi, context.l10n.capSobreTiSub),
      2 => (t.nomina, t.nominaSub),
      _ => (t.cuentas, t.cuentasSub),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _Avance(paso: _paso, total: _total, alVolver: _guardando ? null : () => _ir(_paso - 1)),
        Expanded(
          child: ListView(
            key: ValueKey<int>(_paso),
            padding: const EdgeInsets.fromLTRB(
              ScSpace.gutter,
              ScSpace.l,
              ScSpace.gutter,
              ScSpace.l,
            ),
            children: <Widget>[
              Semantics(header: true, child: Text(titulo, style: context.text.headlineSmall)),
              const SizedBox(height: ScSpace.xs),
              Text(sub, style: context.type.body),
              const SizedBox(height: ScSpace.xl),
              ...switch (_paso) {
                1 => _sobreTi(context, t),
                2 => <Widget>[
                  CampoDiasDePago(
                    dias: _dias,
                    alCambiar: (Set<int> d) => setState(() => _dias = d),
                  ),
                  const SizedBox(height: ScSpace.m),
                  Text(context.l10n.capDiasDePagoAyuda, style: context.type.caption),
                ],
                _ => _susCuentas(context, t),
              },
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(ScSpace.gutter, 8, ScSpace.gutter, ScSpace.l),
          child: FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
            onPressed: !_listo || _guardando
                ? null
                : _paso < _total
                ? () => _ir(_paso + 1)
                : () => unawaited(_terminar()),
            child: _guardando
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(_paso < _total ? t.siguiente : t.crear, textAlign: TextAlign.center),
          ),
        ),
      ],
    );
  }

  List<Widget> _sobreTi(BuildContext context, TextosCapitalBienvenida t) => <Widget>[
    CampoTexto(
      etiqueta: t.nombre,
      valor: _nombre,
      foco: true,
      maximo: AppConstants.maxProfileNameLength,
      icono: Icons.person_outline_rounded,
      mayusculas: TextCapitalization.words,
      alCambiar: (String v) => setState(() => _nombre = v),
    ),
    const SizedBox(height: ScSpace.l),
    CampoOpcion<String>(
      etiqueta: t.pais,
      opciones: context.tc.paises,
      valor: _pais,
      alElegir: (String v) => setState(() {
        _pais = v;
        _moneda = monedaDePais[v] ?? 'USD';
      }),
    ),
    const SizedBox(height: ScSpace.l),
    CampoOpcion<String>(
      etiqueta: t.moneda,
      opciones: <String, String>{
        for (final MapEntry<String, String> m in context.tc.monedas.entries)
          m.key: '${m.key} · ${m.value}',
      },
      valor: _moneda,
      alElegir: (String v) => setState(() => _moneda = v),
    ),
  ];

  List<Widget> _susCuentas(BuildContext context, TextosCapitalBienvenida t) => <Widget>[
    for (final _CuentaNueva c in _cuentas!)
      TarjetaBase(
        key: ObjectKey(c),
        margin: const EdgeInsets.only(bottom: ScSpace.m),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: CampoTexto(
                    etiqueta: context.tc.comun.nombre,
                    valor: c.nombre,
                    maximo: 60,
                    alCambiar: (String v) => setState(() => c.nombre = v),
                  ),
                ),
                if (_cuentas!.length > 1)
                  IconButton(
                    tooltip: t.quitarCuenta,
                    onPressed: () => setState(() => _cuentas!.remove(c)),
                    icon: const Icon(Icons.close_rounded),
                  ),
              ],
            ),
            const SizedBox(height: ScSpace.m),
            CampoOpcion<String>(
              etiqueta: context.tc.movimientos.tipo,
              opciones: <String, String>{
                for (final String k in <String>[
                  'bank',
                  'savings',
                  'cash',
                  'digital_wallet',
                  'credit_card',
                ])
                  k: context.tc.cuentas.tipos[k]!,
              },
              iconos: iconoDeCuenta,
              valor: c.tipo,
              alElegir: (String v) => setState(() => c.tipo = v),
            ),
            const SizedBox(height: ScSpace.m),
            CampoDinero(
              etiqueta: context.tc.cuentas.saldoInicial,
              valor: c.saldo,
              moneda: _moneda,
              conSigno: true,
              ayuda: c.tipo == 'credit_card' ? context.l10n.capSaldoDeudaAyuda : null,
              alCambiar: (int? v) => setState(() => c.saldo = v),
            ),
          ],
        ),
      ),
    OutlinedButton.icon(
      onPressed: _cuentas!.length >= 8
          ? null
          : () => setState(() => _cuentas!.add(_CuentaNueva('', 'savings'))),
      icon: const Icon(Icons.add_rounded, size: 20),
      label: Text(t.agregarCuenta),
    ),
  ];
}

class _Camino extends StatelessWidget {
  const _Camino(this.icono, this.titulo, this.texto, this.alTocar, {required this.principal});

  final IconData icono;
  final String titulo;
  final String texto;
  final VoidCallback alTocar;
  final bool principal;

  @override
  Widget build(BuildContext context) {
    final ScColors c = context.sc;
    final bool lleno = principal && !c.isFlat;
    return TarjetaBase(
      backgroundColor: lleno ? c.accent : null,
      padding: EdgeInsets.zero,
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: alTocar,
          child: Padding(
            padding: const EdgeInsets.all(ScSpace.l),
            child: Row(
              children: <Widget>[
                Icon(icono, color: lleno ? c.ink : (c.isFlat ? c.text : c.accent), size: 26),
                const SizedBox(width: ScSpace.l),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        titulo,
                        style: context.text.titleMedium?.copyWith(color: lleno ? c.ink : null),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        texto,
                        style: context.type.caption.copyWith(color: lleno ? c.ink : null),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Avance extends StatelessWidget {
  const _Avance({required this.paso, required this.total, required this.alVolver});

  final int paso;
  final int total;
  final VoidCallback? alVolver;

  @override
  Widget build(BuildContext context) {
    final ScColors c = context.sc;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, ScSpace.m, ScSpace.gutter, 0),
      child: Row(
        children: <Widget>[
          IconButton(
            tooltip: context.tc.bienvenida.atras,
            onPressed: alVolver,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              label: context.tc.bienvenida.pasoDe(paso, total),
              child: Row(
                children: <Widget>[
                  for (int i = 1; i <= total; i++) ...<Widget>[
                    if (i > 1) const SizedBox(width: ScSpace.xs),
                    Expanded(
                      child: Container(
                        height: 6,
                        decoration: BoxDecoration(
                          color: i <= paso ? (c.isFlat ? c.text : c.accent) : c.bg3,
                          borderRadius: BorderRadius.circular(ScEstilo.pildora),
                          border: c.isFlat ? Border.all(color: c.line2) : null,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
