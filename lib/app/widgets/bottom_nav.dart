import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../shared/theme/sc_colors.dart';
import '../../shared/theme/sc_estilo.dart';
import '../../shared/theme/sc_theme.dart';
import '../../shared/theme/sc_tokens.dart';
import '../../shared/widgets/auto_fit_text.dart';
import '../../shared/widgets/pressable.dart';

class NavDestinationData {
  const NavDestinationData({required this.label, required this.icon, required this.activeIcon});

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

/// Barra inferior: Hoy, Movimientos, **+**, El Cuaderno y Más.
///
/// El + del centro anota un movimiento y es el botón principal de la app: más grande que las
/// pestañas, relleno y sin rótulo. Sólida (sin desenfoque de fondo: el blur se recalculaba
/// en cada fotograma del desplazamiento y era la mayor fuente de tirones en gama media).
class BottomNav extends StatelessWidget {
  const BottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.onNuevo,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback onNuevo;

  @override
  Widget build(BuildContext context) {
    final ScColors c = context.sc;
    final AppLocalizations l10n = context.l10n;
    final List<NavDestinationData> destinations = <NavDestinationData>[
      NavDestinationData(
        label: l10n.capHoy,
        icon: Icons.wb_sunny_outlined,
        activeIcon: Icons.wb_sunny_rounded,
      ),
      NavDestinationData(
        label: l10n.capNavMovimientos,
        icon: Icons.swap_vert_rounded,
        activeIcon: Icons.swap_vert_rounded,
      ),
      NavDestinationData(
        label: l10n.capNavCuaderno,
        icon: Icons.menu_book_outlined,
        activeIcon: Icons.menu_book_rounded,
      ),
      NavDestinationData(
        label: l10n.capNavMas,
        icon: Icons.grid_view_outlined,
        activeIcon: Icons.grid_view_rounded,
      ),
    ];
    Widget pestana(int i, double letra) => Expanded(
      child: _NavItem(
        data: destinations[i],
        active: i == currentIndex,
        letra: letra,
        onTap: () => onTap(i),
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: context.estilo.fondoAmbiente ? Colors.transparent : (c.isFlat ? c.bg : c.bg2),
        border: context.estilo.fondoAmbiente
            ? null
            : Border(
                top: BorderSide(color: c.isFlat ? c.line2 : c.line, width: c.isFlat ? 1.5 : 1),
              ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 6, 4, 4),
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints b) {
              // Una sola medida para los cuatro rótulos: la que deja caber al más largo.
              final double mayor = <double>[
                for (final NavDestinationData d in destinations)
                  anchoDeTexto(context, d.label, _NavItem.rotulo),
              ].reduce(math.max);
              final double letra = 11.5 * math.min(1, (b.maxWidth / 5 - 2) / mayor);
              return Row(
                children: <Widget>[
                  pestana(0, letra),
                  pestana(1, letra),
                  Expanded(child: _BotonNuevo(onTap: onNuevo)),
                  pestana(2, letra),
                  pestana(3, letra),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// El +: relleno con el acento del tema y la forma de cada lenguaje de diseño.
class _BotonNuevo extends StatelessWidget {
  const _BotonNuevo({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ScColors c = context.sc;
    final BorderRadius radio = BorderRadius.circular(switch (context.estilo.lenguaje) {
      ScLenguaje.tonal => 18,
      ScLenguaje.suave => 26,
      ScLenguaje.nitido => 6,
    });
    final Color fondo = c.isFlat ? c.text : c.accent;
    // Sin `heightFactor`, `Center` estiraría la barra hasta ocupar toda la pantalla.
    return Center(
      heightFactor: 1,
      child: Semantics(
        button: true,
        label: context.tc.movimientos.nuevo,
        excludeSemantics: true,
        child: Tooltip(
          message: context.tc.movimientos.nuevo,
          child: Pressable(
            scale: 0.92,
            child: Material(
              color: fondo,
              borderRadius: radio,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                key: const ValueKey<String>('nuevo'),
                onTap: () {
                  unawaited(HapticFeedback.mediumImpact());
                  onTap();
                },
                child: SizedBox(
                  width: 62,
                  height: 52,
                  child: Icon(Icons.add_rounded, size: 34, color: c.isFlat ? c.bg : c.ink),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.data,
    required this.active,
    required this.letra,
    required this.onTap,
  });

  // Mismo peso activo e inactivo: la etiqueta no cambia de ancho al enfocar.
  static const TextStyle rotulo = TextStyle(
    fontFamily: ScFonts.ui,
    fontSize: 11.5,
    fontWeight: FontWeight.w700,
    height: 1.15,
  );

  final NavDestinationData data;
  final bool active;
  final double letra;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ScColors c = context.sc;
    final Duration duration = ScMotion.of(context, ScMotion.standard);
    final ScIndicadorNav indicador = context.estilo.indicadorNav;
    final bool solido = indicador == ScIndicadorNav.solido && !c.isFlat;
    final bool barra = indicador == ScIndicadorNav.barra;
    final Color color = active ? c.text : c.text3;
    final Color indicator = c.isFlat || barra
        ? Colors.transparent
        : (solido ? c.accent : c.accent.withValues(alpha: 0.18));

    return Semantics(
      selected: active,
      button: true,
      label: data.label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              // Nítido señala la pestaña con una barra corta, no con relleno.
              if (barra)
                AnimatedContainer(
                  duration: duration,
                  curve: ScMotion.ease,
                  width: active ? 22 : 0,
                  height: 3,
                  decoration: BoxDecoration(
                    color: c.isFlat ? c.text : c.accent,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              AnimatedContainer(
                duration: duration,
                curve: ScMotion.ease,
                width: active ? 50 : 38,
                height: 30,
                decoration: BoxDecoration(
                  color: active ? indicator : Colors.transparent,
                  borderRadius: BorderRadius.circular(c.isFlat ? 6 : (solido ? 10 : 15)),
                  border: c.isFlat && active && !barra
                      ? Border.all(color: c.line2, width: 1.5)
                      : null,
                ),
                alignment: Alignment.center,
                child: AnimatedSwitcher(
                  duration: duration,
                  child: Icon(
                    active ? data.activeIcon : data.icon,
                    key: ValueKey<bool>(active),
                    size: 22,
                    color: active && !c.isFlat ? (solido ? c.ink : c.accent) : color,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  data.label,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: rotulo.copyWith(fontSize: letra, color: color),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
