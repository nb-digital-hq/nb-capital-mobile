import 'package:material_ui/material_ui.dart';

import '../theme/sc_tokens.dart';

/// Acompaña con una animación el cambio de alto de [child].
///
/// Sin animaciones pone el hijo tal cual: `AnimatedSize` con duración cero se marca a sí
/// mismo mientras se mide y Flutter lo da por error.
class Crece extends StatelessWidget {
  const Crece({required this.child, this.duracion = ScMotion.quick, super.key});

  final Widget child;
  final Duration duracion;

  @override
  Widget build(BuildContext context) => ScMotion.enabled(context)
      ? AnimatedSize(duration: duracion, alignment: Alignment.topCenter, child: child)
      : child;
}
