import 'dart:ui';

final RegExp _orden = RegExp('([MmLlHhVvCcSsAaZz])([^MmLlHhVvCcSsAaZz]*)');
final RegExp _numero = RegExp(r'-?(?:\d+\.?\d*|\.\d+)');

/// Convierte el atributo `d` de un trazado SVG en un [Path]. Entiende las órdenes que usan los
/// dibujos de la app: M, L, H, V, C, S, A y Z.
Path trazadoSvg(String d) {
  final Path p = Path();
  Offset aqui = Offset.zero, inicio = Offset.zero, control = Offset.zero;
  for (final RegExpMatch m in _orden.allMatches(d)) {
    String o = m.group(1)!;
    final List<double> n = <double>[
      for (final RegExpMatch x in _numero.allMatches(m.group(2)!)) double.parse(x.group(0)!),
    ];
    if (o.toLowerCase() == 'z') {
      p.close();
      aqui = control = inicio;
      continue;
    }
    int i = 0;
    while (i < n.length) {
      final bool relativa = o == o.toLowerCase();
      final Offset base = relativa ? aqui : Offset.zero;
      Offset punto() => base + Offset(n[i++], n[i++]);
      switch (o.toLowerCase()) {
        case 'm':
          aqui = inicio = control = punto();
          p.moveTo(aqui.dx, aqui.dy);
          // Los pares que siguen a un M son líneas.
          o = relativa ? 'l' : 'L';
        case 'l':
          aqui = control = punto();
          p.lineTo(aqui.dx, aqui.dy);
        case 'h':
          aqui = control = Offset(base.dx + n[i++], aqui.dy);
          p.lineTo(aqui.dx, aqui.dy);
        case 'v':
          aqui = control = Offset(aqui.dx, base.dy + n[i++]);
          p.lineTo(aqui.dx, aqui.dy);
        case 'c' || 's':
          final Offset a = o.toLowerCase() == 'c' ? punto() : aqui * 2 - control;
          control = punto();
          aqui = punto();
          p.cubicTo(a.dx, a.dy, control.dx, control.dy, aqui.dx, aqui.dy);
        case 'a':
          final Radius radio = Radius.elliptical(n[i++], n[i++]);
          final double giro = n[i++];
          final bool largo = n[i++] != 0, horario = n[i++] != 0;
          aqui = control = punto();
          p.arcToPoint(aqui, radius: radio, rotation: giro, largeArc: largo, clockwise: horario);
      }
    }
  }
  return p;
}
