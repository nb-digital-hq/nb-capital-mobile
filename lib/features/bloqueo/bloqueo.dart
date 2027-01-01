import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/clock/clock.dart';
import '../../core/database/app_database.dart';
import '../../core/l10n/l10n.dart';
import '../../core/platform/device_gateway.dart';
import '../../shared/capital/piezas.dart';
import '../../shared/theme/sc_colors.dart';
import '../../shared/theme/sc_tokens.dart';

/// Clave del bloqueo en `ui_preferences`: «1» si está puesto.
const String kBloqueoPrefKey = 'bloqueo';

/// Si el bloqueo estaba puesto, leído en `main()`: la app se pinta ya cerrada.
final Provider<bool> bloqueoInicialProvider = Provider<bool>((Ref ref) => false);

class EstadoBloqueo {
  const EstadoBloqueo({this.puesto = false, this.cerrada = false});

  /// La persona quiere que la app pida la huella o la clave.
  final bool puesto;

  /// Ahora mismo no se ve nada hasta comprobar quién es.
  final bool cerrada;
}

class BloqueoController extends Notifier<EstadoBloqueo> {
  bool _preguntando = false;

  @override
  EstadoBloqueo build() {
    final bool puesto = ref.read(bloqueoInicialProvider);
    if (puesto) unawaited(_telefono.ocultarEnRecientes(ocultar: true));
    return EstadoBloqueo(puesto: puesto, cerrada: puesto);
  }

  DeviceGateway get _telefono => ref.read(deviceGatewayProvider);

  Future<bool> _soyYo(AppLocalizations l10n) async {
    if (_preguntando) return false;
    _preguntando = true;
    try {
      return await _telefono.confirmarPersona(
        titulo: l10n.capBloqueo,
        motivo: l10n.capBloqueoMotivo,
      );
    } finally {
      _preguntando = false;
    }
  }

  /// Ponerlo y quitarlo piden lo mismo que abrir. Devuelve `false` si el teléfono no tiene
  /// ningún bloqueo de pantalla con el que comprobar.
  Future<bool> poner(AppLocalizations l10n, {required bool puesto}) async {
    if (puesto && !await _telefono.tieneBloqueo()) return false;
    if (!await _soyYo(l10n) || !ref.mounted) return true;
    await ref.read(appDatabaseProvider).writeUiPreference(kBloqueoPrefKey, puesto ? '1' : '0');
    if (!ref.mounted) return true;
    state = EstadoBloqueo(puesto: puesto);
    await _telefono.ocultarEnRecientes(ocultar: puesto);
    return true;
  }

  void cerrar() {
    if (state.puesto) state = const EstadoBloqueo(puesto: true, cerrada: true);
  }

  Future<void> abrir(AppLocalizations l10n) async {
    if (!state.cerrada) return;
    if (await _soyYo(l10n) && ref.mounted) state = EstadoBloqueo(puesto: state.puesto);
  }

  /// Tras restaurar una copia manda lo que traía guardado, sin cerrar la app en la cara.
  Future<void> releer() async {
    final bool puesto =
        await ref.read(appDatabaseProvider).readUiPreference(kBloqueoPrefKey) == '1';
    if (!ref.mounted) return;
    state = EstadoBloqueo(puesto: puesto);
    await _telefono.ocultarEnRecientes(ocultar: puesto);
  }
}

final NotifierProvider<BloqueoController, EstadoBloqueo> bloqueoProvider =
    NotifierProvider<BloqueoController, EstadoBloqueo>(BloqueoController.new);

/// Envuelve toda la app. Cerrada, tapa cualquier pantalla, hoja o diálogo sin perder lo que
/// se estaba escribiendo.
class GuardiaDeBloqueo extends ConsumerStatefulWidget {
  const GuardiaDeBloqueo({required this.child, super.key});

  final Widget child;

  /// Lo que se puede estar fuera sin volver a comprobar: elegir un archivo, mirar un mensaje.
  static const Duration gracia = Duration(minutes: 1);

  @override
  ConsumerState<GuardiaDeBloqueo> createState() => _GuardiaDeBloqueoState();
}

class _GuardiaDeBloqueoState extends ConsumerState<GuardiaDeBloqueo> with WidgetsBindingObserver {
  DateTime? _fueraDesde;

  bool get _cerrada => ref.read(bloqueoProvider).cerrada;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _fueraDesde = ref.read(clockProvider).now();
      return;
    }
    final DateTime? desde = _fueraDesde;
    if (desde == null || state == AppLifecycleState.detached) return;
    _fueraDesde = null;
    final Duration fuera = ref.read(clockProvider).now().difference(desde);
    // Un reloj atrasado a mano no alarga la gracia.
    if (fuera >= GuardiaDeBloqueo.gracia || fuera.isNegative) {
      ref.read(bloqueoProvider.notifier).cerrar();
    }
  }

  // «Atrás» con la app cerrada sale de ella; no mueve las pantallas de debajo.
  @override
  Future<bool> didPopRoute() async {
    if (!_cerrada) return false;
    await SystemNavigator.pop();
    return true;
  }

  @override
  bool handleStartBackGesture(PredictiveBackEvent backEvent) => _cerrada;

  @override
  void handleCommitBackGesture() => unawaited(SystemNavigator.pop());

  @override
  Widget build(BuildContext context) {
    final bool cerrada = ref.watch(bloqueoProvider.select((EstadoBloqueo e) => e.cerrada));
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        ExcludeFocus(
          excluding: cerrada,
          child: TickerMode(
            enabled: !cerrada,
            child: Offstage(offstage: cerrada, child: widget.child),
          ),
        ),
        if (cerrada) const _Cerrada(),
      ],
    );
  }
}

class _Cerrada extends ConsumerStatefulWidget {
  const _Cerrada();

  @override
  ConsumerState<_Cerrada> createState() => _CerradaState();
}

class _CerradaState extends ConsumerState<_Cerrada> {
  late final AppLifecycleListener _ciclo;
  bool _pedido = false;

  @override
  void initState() {
    super.initState();
    _ciclo = AppLifecycleListener(onResume: _pedirUnaVez);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final AppLifecycleState? e = WidgetsBinding.instance.lifecycleState;
      if (e == null || e == AppLifecycleState.resumed) _pedirUnaVez();
    });
  }

  @override
  void dispose() {
    _ciclo.dispose();
    super.dispose();
  }

  /// Sale sola una vez; si se cancela, queda el botón y no insiste.
  void _pedirUnaVez() {
    if (_pedido || !mounted) return;
    _pedido = true;
    _abrir();
  }

  void _abrir() => unawaited(ref.read(bloqueoProvider.notifier).abrir(context.l10n));

  @override
  Widget build(BuildContext context) {
    final ScColors c = context.sc;
    return FondoApp(
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(ScSpace.gutter),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(Icons.lock_outline_rounded, size: 44, color: c.isFlat ? c.text : c.accent),
                const SizedBox(height: ScSpace.l),
                Semantics(
                  header: true,
                  child: Text(
                    context.l10n.capBloqueada,
                    textAlign: TextAlign.center,
                    style: context.text.titleLarge,
                  ),
                ),
                const SizedBox(height: ScSpace.sectionGap),
                FilledButton.icon(
                  onPressed: _abrir,
                  icon: const Icon(Icons.fingerprint_rounded, size: 20),
                  label: Text(context.l10n.capDesbloquear),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// La fila de Ajustes.
class BloqueoTile extends ConsumerWidget {
  const BloqueoTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      secondary: Icon(Icons.fingerprint_rounded, size: 22, color: context.sc.text2),
      title: Text(l10n.capBloqueo),
      subtitle: Text(l10n.capBloqueoSub),
      value: ref.watch(bloqueoProvider.select((EstadoBloqueo e) => e.puesto)),
      onChanged: (bool v) async {
        final ScaffoldMessengerState avisos = ScaffoldMessenger.of(context);
        if (await ref.read(bloqueoProvider.notifier).poner(l10n, puesto: v)) return;
        avisos.showSnackBar(SnackBar(content: Text(l10n.capBloqueoFalta)));
      },
    );
  }
}
