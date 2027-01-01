import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/clock/clock.dart';
import '../core/l10n/l10n.dart';
import '../shared/capital/piezas.dart';
import 'app_sync_coordinator.dart';
import 'router/app_router.dart';
import 'widgets/bottom_nav.dart';

enum BackAction { irInicio, confirmarSalida, salir }

BackAction decidirAtras({required int indiceActual, required bool dentroVentana}) {
  if (indiceActual != 0) {
    return BackAction.irInicio;
  }
  return dentroVentana ? BackAction.salir : BackAction.confirmarSalida;
}

/// Contenedor principal: las cuatro pestañas y la barra inferior con su botón +.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> with WidgetsBindingObserver {
  static const Duration _ventanaSalida = Duration(seconds: 2);
  DateTime? _ultimoAtras;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(ref.read(appSyncCoordinatorProvider).sync());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(ref.read(appSyncCoordinatorProvider).sync());
    }
  }

  void _onTap(int index) {
    // Si el usuario toca el botón de la misma pestaña activa y hay una subpágina abierta,
    // actúa inmediatamente como botón de atrás regresando al nivel principal.
    if (index == widget.navigationShell.currentIndex) {
      if (index >= 0 && index < branchKeys.length) {
        final GlobalKey<NavigatorState> branchKey = branchKeys[index];
        if (branchKey.currentState?.canPop() == true) {
          branchKey.currentState?.pop();
          return;
        }
      }
      if (rootNavigatorKey.currentState?.canPop() == true) {
        rootNavigatorKey.currentState?.pop();
        return;
      }
    }
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  void _onPop(bool didPop) {
    if (didPop) return;
    final DateTime ahora = ref.read(clockProvider).now();
    final bool dentroVentana =
        _ultimoAtras != null && ahora.difference(_ultimoAtras!) <= _ventanaSalida;

    switch (decidirAtras(
      indiceActual: widget.navigationShell.currentIndex,
      dentroVentana: dentroVentana,
    )) {
      case BackAction.irInicio:
        _ultimoAtras = null;
        widget.navigationShell.goBranch(0);
      case BackAction.confirmarSalida:
        _ultimoAtras = ahora;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(duration: _ventanaSalida, content: Text(context.l10n.appPressBackToExit)),
          );
      case BackAction.salir:
        unawaited(SystemNavigator.pop());
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) => _onPop(didPop),
      child: FondoApp(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(bottom: false, child: widget.navigationShell),
          bottomNavigationBar: BottomNav(
            currentIndex: widget.navigationShell.currentIndex,
            onTap: _onTap,
            onNuevo: () => unawaited(context.push<void>('/nuevo')),
          ),
        ),
      ),
    );
  }
}
