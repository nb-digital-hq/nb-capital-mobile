import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/datos.dart';
import '../../core/dominio/dinero.dart';
import '../../core/dominio/fechas.dart';
import '../../core/dominio/movimientos.dart';
import '../../core/dominio/rio.dart';
import '../../core/dominio/rio_reparto.dart';
import '../../core/l10n/l10n.dart';
import '../../shared/capital/fechas_texto.dart';
import '../../shared/capital/lienzo.dart';
import '../../shared/capital/piezas.dart';
import '../../shared/theme/sc_colors.dart';
import '../../shared/theme/sc_tokens.dart';
import '../../shared/widgets/chip_pill.dart';
import '../../shared/widgets/sheet.dart';
import '../../shared/widgets/tarjeta_base.dart';
import '../movimientos/filtro.dart';
import 'cauce_vertical.dart';

/// El río del dinero: lo que entra baja por la pantalla y se reparte en ramas. Se mira el año
/// entero o se reproduce mes a mes, y se entra en una rama tocándola.
class RioScreen extends ConsumerStatefulWidget {
  const RioScreen({super.key});

  @override
  ConsumerState<RioScreen> createState() => _RioScreenState();
}

class _RioScreenState extends ConsumerState<RioScreen> {
  static const Duration _porMes = Duration(milliseconds: 1700);

  late int _ano =
      int.tryParse(GoRouterState.of(context).uri.queryParameters['vista'] ?? '') ?? hoy().year;

  /// 0 es el año entero; de 1 a 12, un mes.
  int _mes = 0;
  Timer? _corriendo;
  final GlobalKey _elegida = GlobalKey();

  @override
  void dispose() {
    _corriendo?.cancel();
    super.dispose();
  }

  void _parar() {
    _corriendo?.cancel();
    _corriendo = null;
  }

  /// Pasa por los meses con movimientos: quien empezó en mayo no ve cuatro meses vacíos.
  void _reproducir(List<int> meses) {
    if (_corriendo != null) return setState(_parar);
    int siguiente() => meses.firstWhere((int m) => m > _mes, orElse: () => 0);
    setState(() {
      _ponerMes(siguiente() == 0 ? meses.first : siguiente());
      _corriendo = Timer.periodic(_porMes, (_) {
        setState(() {
          _ponerMes(siguiente());
          if (_mes == 0) _parar();
        });
      });
    });
  }

  /// Cambia de mes y deja su píldora a la vista.
  void _ponerMes(int mes) {
    _mes = mes;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final BuildContext? pildora = _elegida.currentContext;
      if (pildora == null || !pildora.mounted) return;
      // Solo la tira de meses: la pantalla no se mueve de donde está.
      unawaited(
        Scrollable.of(pildora).position.ensureVisible(
          pildora.findRenderObject()!,
          alignment: 0.5,
          duration: ScMotion.of(pildora, const Duration(milliseconds: 320)),
          curve: Curves.easeOutCubic,
        ),
      );
    });
  }

  String _clave(int mes) => '$_ano-${mes.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final TextosExperienciasRio t = context.tx.rio;
    final Rio? leido = ref.watch(rioProvider(_ano)).value;
    final List<int> anos = <int>{_ano, ...?leido?.anos}.toList()
      ..sort((int a, int b) => b.compareTo(a));
    return PantallaModulo(
      titulo: t.titulo,
      clave: 'rio',
      pestanas: anos.length < 2
          ? null
          : Segmentos<int>(
              opciones: <int, String>{for (final int a in anos.take(8)) a: '$a'},
              valor: _ano,
              alElegir: (int a) => setState(() {
                _parar();
                _ano = a;
                _mes = 0;
              }),
            ),
      children: <Widget>[
        Leido<Rio>(
          rioProvider(_ano),
          builder: (BuildContext context, Rio d) => d.meses.isEmpty
              ? Vacio(icono: Icons.water_rounded, texto: '${t.vacio}.\n${t.vacioDetalle}')
              : _rio(context, d),
        ),
      ],
    );
  }

  Widget _rio(BuildContext context, Rio d) {
    final ScColors c = context.sc;
    final TextosExperienciasRio t = context.tx.rio;
    final List<Cauce> fuentes = cauces(d.meses.map((MesDeRio m) => m.entradas), fuentesPropias);
    final List<Cauce> ramas = cauces(d.meses.map((MesDeRio m) => m.ramas), ramasPropias);
    final Reparto r = repartir(
      fuentes,
      ramas,
      d.meses.where((MesDeRio m) => _mes == 0 || m.mes == _clave(_mes)),
    );
    // Con la misma escala para todos los meses se ve cuáles vienen crecidos.
    final int mayor = _mes == 0
        ? math.max(1, math.max(r.entra, r.sale))
        : d.meses.fold(1, (int s, MesDeRio m) => math.max(s, math.max(m.entra, m.sale)));
    final List<int> meses = <int>[for (final MesDeRio m in d.meses) int.parse(m.mes.substring(5))];
    final String cuando = _mes == 0 ? '$_ano' : context.mesYAno(_clave(_mes));
    String monto(int n) => dinero(n, d.moneda);
    final int total = math.max(r.entra, r.sale);
    String parte(int n, int de) {
      final double bp = de == 0 ? 0 : n * 10000 / de;
      // Algo que sí entró nunca es «0 %».
      return bp > 0 && bp < 50 ? '<\u00a0${porcentaje(100)}' : porcentaje(bp, maximo: 0);
    }

    String nombre(Cauce x) => switch (x.clave) {
      ramaDeudas => t.deudas,
      claveResto => t.resto,
      _ => x.nombre.isEmpty ? t.sinCategoria : x.nombre,
    };
    final List<Color> series = seriesDe(c);
    Afluente afluente(String nombre, int n, Color color, {VoidCallback? alTocar}) => Afluente(
      monto: n,
      color: color,
      nombre: nombre,
      detalle: '${monto(n)} · ${parte(n, total)}',
      lectura: '$nombre: ${monto(n)}, ${parte(n, total)}',
      alTocar: alTocar,
    );
    VoidCallback? entrar(Cauce x, {required bool entra}) =>
        x.clave == claveResto ? null : () => unawaited(_entrar(x, nombre(x), entra: entra));

    int? mayorRama;
    for (int i = 0; i < ramas.length; i++) {
      if (r.ramas[i] > (mayorRama == null ? 0 : r.ramas[mayorRama])) mayorRama = i;
    }
    final int queda = r.entra - r.sale;
    final Color agua = c.isFlat ? c.text : c.accent;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (d.monedasSinTasa.isNotEmpty)
          Nota(
            context.tx.futuro.monedasSinTasa(d.monedasSinTasa.join(', ')),
            icono: Icons.warning_amber_rounded,
          ),
        SizedBox(
          height: altoDePildoras(context),
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: ScSpace.gutter),
            children: <Widget>[
              for (final (int i, (String, IconData?, bool, VoidCallback) x)
                  in <(String, IconData?, bool, VoidCallback)>[
                    if (meses.length > 1)
                      (
                        _corriendo == null ? t.reproducir : t.pausar,
                        _corriendo == null ? Icons.play_arrow_rounded : Icons.pause_rounded,
                        _corriendo != null,
                        () => _reproducir(meses),
                      ),
                    for (final int m in <int>[0, ...meses])
                      (
                        m == 0 ? t.todoElAno : context.mesCorto(_clave(m)),
                        null,
                        _mes == m,
                        () => setState(() {
                          _parar();
                          _ponerMes(m);
                        }),
                      ),
                  ].indexed) ...<Widget>[
                if (i > 0) const SizedBox(width: ScSpace.s),
                Center(
                  key: x.$2 == null && x.$3 ? _elegida : null,
                  child: ChipPill(label: x.$1, icon: x.$2, active: x.$3, onTap: x.$4),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: ScSpace.s),
        TarjetaBase(
          padding: const EdgeInsets.fromLTRB(16, 18, 12, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Semantics(
                liveRegion: _corriendo == null,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(t.entraron(cuando, monto(r.entra)), style: context.text.titleLarge),
                    const SizedBox(height: 6),
                    Text(
                      r.entra == 0 && r.sale == 0
                          ? t.mesVacio
                          : <String>[
                              if (mayorRama != null)
                                t.seFue(
                                  nombre(ramas[mayorRama]),
                                  parte(r.ramas[mayorRama], r.sale),
                                ),
                              if (queda >= 0) t.quedo(monto(queda)) else t.tomaste(monto(-queda)),
                            ].join(' '),
                      style: context.type.body,
                    ),
                  ],
                ),
              ),
              if (r.entra > 0 || r.sale > 0) ...<Widget>[
                const SizedBox(height: ScSpace.l),
                Padding(
                  padding: EdgeInsets.only(left: CauceVertical.sangria(context), bottom: 2),
                  child: Semantics(
                    header: true,
                    child: Text(t.fuentes, style: context.type.overline),
                  ),
                ),
                CauceVertical(
                  mayor: mayor,
                  rotuloRamas: t.ramas,
                  fuentes: <Afluente>[
                    for (final (int i, Cauce x) in fuentes.indexed)
                      afluente(
                        nombre(x),
                        r.fuentes[i],
                        Color.lerp(agua, c.bg2, i * 0.1)!,
                        alTocar: entrar(x, entra: true),
                      ),
                    afluente(t.ahorros, r.fuentes.last, c.isFlat ? c.text3 : c.warning),
                  ],
                  ramas: <Afluente>[
                    for (final (int i, Cauce x) in ramas.indexed)
                      afluente(
                        nombre(x),
                        r.ramas[i],
                        series[i % series.length],
                        alTocar: entrar(x, entra: false),
                      ),
                    afluente(t.queda, r.ramas.last, c.isFlat ? c.text : c.success),
                  ],
                ),
              ],
            ],
          ),
        ),
        Nota(t.sub),
      ],
    );
  }

  /// En qué se fue una rama, con el camino a sus movimientos.
  Future<void> _entrar(Cauce x, String nombre, {required bool entra}) async {
    setState(_parar);
    final TextosExperienciasRio t = context.tx.rio;
    final String desde = _mes == 0 ? '$_ano-01-01' : '${_clave(_mes)}-01';
    final String hasta = _mes == 0 ? '$_ano-12-31' : '${_clave(_mes)}-31';
    final String cuando = _mes == 0 ? '$_ano' : context.mesYAno(_clave(_mes));
    final String moneda = ref.read(rioProvider(_ano)).requireValue.moneda;
    final int? categoria = int.tryParse(x.clave);
    final bool ver =
        await mostrarHojaMenu<bool>(
          context,
          builder: (BuildContext hoja) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(nombre, style: hoja.text.titleLarge),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, ScSpace.s),
                child: Text('${entra ? t.deDonde : t.lugares} · $cuando', style: hoja.type.caption),
              ),
              Leido<List<LugarDeRama>>(
                lugaresDeRamaProvider((rama: x.clave, desde: desde, hasta: hasta)),
                builder: (BuildContext context, List<LugarDeRama> v) => v.isEmpty
                    ? Nota(t.mesVacio)
                    : Column(
                        children: <Widget>[
                          for (final LugarDeRama l in v)
                            FilaDinero(
                              icono: Icons.storefront_outlined,
                              titulo: l.nombre.isEmpty ? context.tx.cierre.sinNombre : l.nombre,
                              detalle: t.veces(l.veces),
                              cifra: dinero(l.monto, moneda),
                            ),
                        ],
                      ),
              ),
              if (categoria != null && categoria > 0)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, ScSpace.m, 20, 0),
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(hoja).pop(true),
                    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                    child: Text(t.verMovimientos),
                  ),
                ),
              const SizedBox(height: ScSpace.l),
            ],
          ),
        ) ??
        false;
    if (!ver || !mounted) return;
    ref
        .read(filtroProvider.notifier)
        .poner(FiltroMovimientos(categoria: categoria, desde: desde, hasta: hasta));
    context.go('/movimientos');
  }
}
