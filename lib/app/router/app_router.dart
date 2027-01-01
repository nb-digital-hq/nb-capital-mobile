import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import '../../core/datos.dart';
import '../../core/navegacion/enlace_suite.dart';
import '../../features/ano/ano_screen.dart';
import '../../features/bolsillos/bolsillos_screen.dart';
import '../../features/cierre/cierre_screen.dart';
import '../../features/cuaderno/cuaderno_screen.dart';
import '../../features/cuentas/cuentas_screen.dart';
import '../../features/deudas/deudas_screen.dart';
import '../../features/futuro/futuro_screen.dart';
import '../../features/grupos/grupos_screen.dart';
import '../../features/hoy/hoy_screen.dart';
import '../../features/inversiones/inversiones_screen.dart';
import '../../features/laboratorio/laboratorio_screen.dart';
import '../../features/mas/mas_screen.dart';
import '../../features/metas/metas_screen.dart';
import '../../features/mostrador/mostrador_screen.dart';
import '../../features/movimientos/factura_screen.dart';
import '../../features/movimientos/importar_screen.dart';
import '../../features/movimientos/movimientos_screen.dart';
import '../../features/movimientos/nuevo_screen.dart';
import '../../features/profile_goals/presentation/about_screen.dart';
import '../../features/profile_goals/presentation/app_icon_screen.dart';
import '../../features/profile_goals/presentation/app_settings_screen.dart';
import '../../features/profile_goals/presentation/hub_screen.dart';
import '../../features/profile_goals/presentation/onboarding_screen.dart';
import '../../features/profile_goals/presentation/perfil_yo_screen.dart';
import '../../features/profile_goals/presentation/privacy_policy_screen.dart';
import '../../features/profile_goals/presentation/temas_screen.dart';
import '../../features/rio/rio_screen.dart';
import '../../features/suscripciones/suscripciones_screen.dart';
import '../../shared/capital/piezas.dart';
import '../../shared/theme/sc_tokens.dart';
import '../app_shell.dart';

/// Avisa al enrutador cuando se sabe si hay perfil.
class RouterNotifier extends ChangeNotifier {
  RouterNotifier(this._ref) {
    _ref.listen<AsyncValue<UserProfile?>>(perfilProvider, (previous, next) {
      final bool prevHasProfile = previous?.value != null;
      final bool nextHasProfile = next.value != null;
      final bool loadingEnded = (previous == null || previous.isLoading) && !next.isLoading;

      if (loadingEnded || (prevHasProfile != nextHasProfile)) {
        notifyListeners();
      }
    });
  }

  final Ref _ref;
  bool get hasProfile => _ref.read(perfilProvider).value != null;
  bool get isLoading => _ref.read(perfilProvider).isLoading;
}

final routerNotifierProvider = Provider<RouterNotifier>((ref) {
  final notifier = RouterNotifier(ref);
  ref.onDispose(notifier.dispose);
  return notifier;
});

/// Clave global del navegador raíz para gestionar navegación y retroceso desde cualquier punto.
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final List<GlobalKey<NavigatorState>> branchKeys = <GlobalKey<NavigatorState>>[
  GlobalKey<NavigatorState>(debugLabel: 'hoy'),
  GlobalKey<NavigatorState>(debugLabel: 'movimientos'),
  GlobalKey<NavigatorState>(debugLabel: 'cuaderno'),
  GlobalKey<NavigatorState>(debugLabel: 'mas'),
];

Widget _modulo(String nombre) => switch (nombre) {
  'cuentas' => const CuentasScreen(),
  'bolsillos' => const BolsillosScreen(),
  'metas' => const MetasScreen(),
  'deudas' => const DeudasScreen(),
  'inversiones' => const InversionesScreen(),
  'grupos' => const GruposScreen(),
  'suscripciones' => const SuscripcionesScreen(),
  'laboratorio' => const LaboratorioScreen(),
  'futuro' => const FuturoScreen(),
  'rio' => const RioScreen(),
  'cierre' => const CierreScreen(),
  'mostrador' => const MostradorScreen(),
  _ => const AnoScreen(),
};

/// Una pestaña. Los módulos cuelgan de todas: la barra y su botón + siguen a la vista y
/// «atrás» vuelve a donde se estaba.
StatefulShellBranch _pestana(int i, String ruta, Widget pantalla) => StatefulShellBranch(
  navigatorKey: branchKeys[i],
  routes: <RouteBase>[
    GoRoute(
      path: ruta,
      pageBuilder: (_, _) => NoTransitionPage<void>(child: FondoApp(child: pantalla)),
      routes: <RouteBase>[
        for (final String m in modulos)
          GoRoute(
            path: m,
            pageBuilder: (_, GoRouterState s) =>
                MaterialPage<void>(key: s.pageKey, child: _modulo(m)),
          ),
      ],
    ),
  ],
);

GoRoute _completa(String ruta, Widget Function(GoRouterState s) pantalla) => GoRoute(
  parentNavigatorKey: rootNavigatorKey,
  path: ruta,
  pageBuilder: (_, GoRouterState s) => MaterialPage<void>(
    key: s.pageKey,
    child: FondoApp(child: pantalla(s)),
  ),
);

extension AbrirModulo on BuildContext {
  /// Abre un módulo encima de la pestaña en la que se está.
  void abrirModulo(String modulo, {String? vista}) {
    final StatefulNavigationShellState? armazon = StatefulNavigationShell.maybeOf(this);
    const List<String> ramas = <String>['hoy', 'movimientos', 'cuaderno', 'mas'];
    final String rama = ramas[armazon?.currentIndex ?? 3];
    unawaited(push<void>('/$rama/$modulo${vista == null ? '' : '?vista=$vista'}'));
  }
}

/// Provider del enrutador central de NB Capital.
final Provider<GoRouter> appRouterProvider = Provider<GoRouter>((Ref ref) {
  final RouterNotifier notifier = ref.watch(routerNotifierProvider);

  final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/hoy',
    refreshListenable: notifier,
    // Una ruta que ya no existe (restaurada por el sistema) abre Hoy, nunca un error.
    onException: (_, _, GoRouter r) => r.go('/hoy'),
    redirect: (BuildContext context, GoRouterState state) {
      // Enlaces `nb-capital://` de la suite (NB Spotlight, tablero de NB Hub): se traducen
      // antes que nada; la regla de bienvenida de abajo se aplica en la siguiente pasada.
      final String? enlace = rutaDesdeEnlaceSuite(state.uri);
      if (enlace != null) {
        // Una hoja o un cuadro abiertos se quedarían encima de la pantalla nueva.
        rootNavigatorKey.currentState?.popUntil((Route<void> r) => r is! PopupRoute);
        return enlace;
      }
      if (notifier.isLoading) return null;

      final bool hasProfile = notifier.hasProfile;
      final bool isOnboarding = state.matchedLocation == '/onboarding';
      if (!hasProfile && !isOnboarding) return '/onboarding';
      if (hasProfile && isOnboarding) return '/hoy';
      return null;
    },
    routes: <RouteBase>[
      StatefulShellRoute.indexedStack(
        parentNavigatorKey: rootNavigatorKey,
        builder: (_, _, StatefulNavigationShell armazon) => AppShell(navigationShell: armazon),
        branches: <StatefulShellBranch>[
          _pestana(0, '/hoy', const HoyScreen()),
          _pestana(1, '/movimientos', const MovimientosScreen()),
          _pestana(2, '/cuaderno', const CuadernoScreen()),
          _pestana(3, '/mas', const MasScreen()),
        ],
      ),

      // El botón + sube desde la barra, como una cámara que se abre.
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/nuevo',
        pageBuilder: (BuildContext context, GoRouterState s) => CustomTransitionPage<void>(
          key: s.pageKey,
          transitionDuration: ScMotion.of(context, ScMotion.standard),
          child: NuevoScreen(
            movimiento: int.tryParse(s.uri.queryParameters['id'] ?? ''),
            borrador: s.extra is BorradorMovimiento ? s.extra! as BorradorMovimiento : null,
          ),
          transitionsBuilder: (_, Animation<double> a, _, Widget child) => SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
            child: child,
          ),
        ),
      ),
      _completa('/importar', (_) => const ImportarScreen()),
      _completa('/factura', (_) => const FacturaScreen()),
      _completa('/onboarding', (_) => const OnboardingScreen()),
      // El perfil se abre desde el avatar de cada cabecera, no desde la barra.
      _completa('/perfil', (_) => const PerfilYoScreen()),
      _completa('/ajustes', (_) => const AppSettingsScreen()),
      _completa('/ajustes/icono', (_) => const AppIconScreen()),
      _completa('/ajustes/temas', (_) => const TemasScreen()),
      _completa('/ajustes/hub', (_) => const HubScreen()),
      _completa('/ajustes/acerca', (_) => const AboutScreen()),
      _completa('/privacidad', (_) => const PrivacyPolicyScreen()),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});
