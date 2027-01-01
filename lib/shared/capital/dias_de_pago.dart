import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../theme/sc_colors.dart';
import '../theme/sc_tokens.dart';

/// Los días del mes en que entra la nómina: hasta cuatro, tocando un calendario de 1 a 31.
class CampoDiasDePago extends StatelessWidget {
  const CampoDiasDePago({super.key, required this.dias, required this.alCambiar});

  static const int maximo = 4;

  final Set<int> dias;
  final ValueChanged<Set<int>> alCambiar;

  @override
  Widget build(BuildContext context) {
    final ScColors c = context.sc;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints b) {
        final double lado = (b.maxWidth / 7).clamp(40, 56);
        return Wrap(
          children: <Widget>[
            for (int d = 1; d <= 31; d++)
              Semantics(
                button: true,
                selected: dias.contains(d),
                label: '${context.tc.comun.dia} $d',
                excludeSemantics: true,
                child: InkResponse(
                  radius: lado / 2,
                  onTap: !dias.contains(d) && dias.length >= maximo
                      ? null
                      : () => alCambiar(
                          dias.contains(d) ? (Set<int>.of(dias)..remove(d)) : <int>{...dias, d},
                        ),
                  child: AnimatedContainer(
                    duration: ScMotion.of(context, ScMotion.quick),
                    width: lado - 4,
                    height: lado - 4,
                    margin: const EdgeInsets.all(2),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: dias.contains(d) ? (c.isFlat ? c.text : c.accent) : null,
                    ),
                    child: Text(
                      '$d',
                      style: context.type.label.copyWith(
                        color: dias.contains(d)
                            ? (c.isFlat ? c.bg : c.ink)
                            : dias.length >= maximo
                            ? c.text3
                            : c.text,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
