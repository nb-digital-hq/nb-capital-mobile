import 'package:flutter/widgets.dart';

import '../theme/sc_tokens.dart';
import 'auto_fit_text.dart';

/// Un texto y, al otro extremo, su cifra. Si juntos no caben, la cifra baja al renglón
/// siguiente: nunca se recorta ni se sale.
class Extremos extends StatelessWidget {
  const Extremos({
    super.key,
    required this.texto,
    required this.cifra,
    this.estilo,
    this.estiloCifra,
    this.renglones = 2,
    this.encabezado = false,
  });

  final String texto;
  final String cifra;
  final TextStyle? estilo;
  final TextStyle? estiloCifra;

  /// Renglones del texto cuando comparte fila; con la cifra debajo tiene uno más.
  final int renglones;
  final bool encabezado;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints b) {
      Widget izquierda(int n) => Semantics(
        header: encabezado,
        child: Text(texto, maxLines: n, overflow: TextOverflow.ellipsis, style: estilo),
      );
      if (cifra.isEmpty) return izquierda(renglones);
      final double derecha = anchoDeTexto(context, cifra, estiloCifra) + ScSpace.s;
      final double queda = b.maxWidth - derecha;
      final double pide = anchoDeTexto(context, texto, estilo);
      // Al compartir renglón no se parte ninguna palabra por la mitad.
      if (pide <= queda ||
          (queda >= b.maxWidth * 0.45 && anchoDePalabra(context, texto, estilo) <= queda)) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: <Widget>[
            Expanded(child: izquierda(renglones)),
            const SizedBox(width: ScSpace.s),
            Text(cifra, maxLines: 1, style: estiloCifra),
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (texto.isNotEmpty) izquierda(renglones + 1),
          AutoFitText(cifra, style: estiloCifra ?? DefaultTextStyle.of(context).style),
        ],
      );
    },
  );
}
