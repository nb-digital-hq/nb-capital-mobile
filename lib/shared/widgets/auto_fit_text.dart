import 'package:flutter/widgets.dart';

/// Ancho que ocupa [texto] en un renglón, con la letra elegida en el sistema.
double anchoDeTexto(BuildContext context, String texto, TextStyle? estilo) {
  final TextPainter p = TextPainter(
    text: TextSpan(text: texto, style: DefaultTextStyle.of(context).style.merge(estilo)),
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final double ancho = p.width;
  p.dispose();
  return ancho;
}

/// Ancho de la palabra más larga de [texto]: por debajo de él, se partiría por la mitad.
double anchoDePalabra(BuildContext context, String texto, TextStyle? estilo) {
  double mayor = 0;
  for (final String w in texto.split(RegExp(r'\s+'))) {
    final double ancho = anchoDeTexto(context, w, estilo);
    if (ancho > mayor) mayor = ancho;
  }
  return mayor;
}

/// Texto que reduce su letra para caber en [maxLines] sin partir ninguna palabra, antes de
/// recortarse con puntos suspensivos.
class AutoFitText extends StatelessWidget {
  const AutoFitText(
    this.text, {
    super.key,
    required this.style,
    this.maxLines = 1,
    this.minFontSize = 12.0,
    this.textAlign,
  });

  final String text;
  final TextStyle style;
  final int maxLines;
  final double minFontSize;
  final TextAlign? textAlign;

  bool _cabe(BuildContext context, double size, double ancho) {
    final TextStyle s = style.copyWith(fontSize: size);
    if (maxLines > 1 && anchoDePalabra(context, text, s) > ancho) return false;
    final TextPainter p = TextPainter(
      text: TextSpan(text: text, style: DefaultTextStyle.of(context).style.merge(s)),
      maxLines: maxLines,
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: ancho);
    final bool cabe = !p.didExceedMaxLines;
    p.dispose();
    return cabe;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints b) {
      double size = style.fontSize ?? 14.0;
      if (b.maxWidth.isFinite && b.maxWidth > 0) {
        while (size > minFontSize && !_cabe(context, size, b.maxWidth)) {
          size -= 1.0;
        }
      }
      return Text(
        text,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
        textAlign: textAlign,
        style: style.copyWith(fontSize: size),
      );
    },
  );
}
