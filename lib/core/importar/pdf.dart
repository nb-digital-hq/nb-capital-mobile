import 'dart:io' show RawZLibFilter;
import 'dart:math' as math;
import 'dart:typed_data';

import 'cifrado_pdf.dart';

/// El PDF pide una clave, o la que se dio no lo abre.
class PdfConClave implements Exception {
  const PdfConClave();
}

/// Topes: un extracto real está muy por debajo.
const int _maximoPaginas = 600;
const int _maximoAnidado = 64;
const int _maximoContenido = 64 * 1024 * 1024;

/// El texto de un PDF, una línea por cada renglón que se ve.
///
/// Un extracto suele estar maquetado en celdas: la fecha, el detalle y el valor son trozos
/// sueltos con su posición, a menudo ni siquiera en orden. Aquí se sigue la posición de cada
/// trozo, se juntan los de la misma altura y se ordenan de izquierda a derecha.
String textoDePdf(Uint8List bytes, {String? clave}) {
  final _Documento doc = _Documento(bytes, clave ?? '');
  final StringBuffer salida = StringBuffer();
  for (final (Map<String, Object?> pagina, Map<String, Object?> recursos) in doc.paginas()) {
    final _Pagina p = _Pagina(doc);
    try {
      p.recorrer(doc.contenido(pagina['Contents']), <Map<String, Object?>>[recursos], _identidad);
    } on FormatException {
      // Lo que se alcanzó a leer de una página dañada vale igual.
    }
    p.lineas().forEach(salida.writeln);
  }
  return salida.toString();
}

class _Nombre {
  const _Nombre(this.v);

  final String v;
}

class _Palabra {
  const _Palabra(this.v);

  final String v;
}

class _Ref {
  const _Ref(this.numero);

  final int numero;
}

class _Flujo {
  _Flujo(this.dic, this.desde, this.hasta, this.numero, this.generacion);

  final Map<String, Object?> dic;
  final int desde;
  final int hasta;
  final int numero;
  final int generacion;
}

bool _blanco(int c) => c == 32 || c == 10 || c == 13 || c == 9 || c == 12 || c == 0;
bool _digito(int c) => c >= 48 && c <= 57;
bool _delimita(int c) =>
    c == 40 ||
    c == 41 ||
    c == 60 ||
    c == 62 ||
    c == 91 ||
    c == 93 ||
    c == 47 ||
    c == 37 ||
    c == 123 ||
    c == 125; // ( ) < > [ ] / % { }

/// Lee los objetos de un PDF, uno detrás de otro.
class _Lexico {
  _Lexico(this.b, [this.p = 0, this.conRefs = true]);

  final Uint8List b;
  int p;
  final bool conRefs;

  static const Object fin = Object();

  void _saltar() {
    while (p < b.length) {
      if (_blanco(b[p])) {
        p++;
      } else if (b[p] == 37) {
        while (p < b.length && b[p] != 10 && b[p] != 13) {
          p++;
        }
      } else {
        return;
      }
    }
  }

  Object? leer([int nivel = 0]) {
    if (nivel > _maximoAnidado) throw const FormatException('demasiado anidado');
    _saltar();
    if (p >= b.length) return fin;
    final int c = b[p];
    switch (c) {
      case 47:
        p++;
        return _Nombre(_nombre());
      case 40:
        return _cadena();
      case 91:
        p++;
        final List<Object?> v = <Object?>[];
        while (true) {
          _saltar();
          if (p >= b.length) return v;
          if (b[p] == 93) {
            p++;
            return v;
          }
          v.add(leer(nivel + 1));
        }
      case 60:
        if (p + 1 < b.length && b[p + 1] == 60) {
          p += 2;
          final Map<String, Object?> m = <String, Object?>{};
          while (true) {
            _saltar();
            if (p >= b.length) return m;
            if (b[p] == 62) {
              p = math.min(p + 2, b.length);
              return m;
            }
            final Object? k = leer(nivel + 1);
            final Object? v = leer(nivel + 1);
            if (k is _Nombre) m[k.v] = v;
          }
        }
        return _hexadecimal();
      case 41 || 62 || 93 || 123 || 125:
        p++;
        return _Palabra(String.fromCharCode(c));
    }
    final int desde = p;
    while (p < b.length && !_blanco(b[p]) && !_delimita(b[p])) {
      p++;
    }
    final String t = String.fromCharCodes(b, desde, p);
    if (_digito(c) || c == 43 || c == 45 || c == 46) {
      final num? n = num.tryParse(t) ?? num.tryParse(t.replaceFirst(RegExp('^-+'), '-'));
      if (n is int && n >= 0 && conRefs) {
        final int aqui = p;
        final RegExpMatch? m = _referencia.firstMatch(
          String.fromCharCodes(b, p, math.min(p + 16, b.length)),
        );
        if (m != null) {
          p = aqui + m.end - (m[1]!.isEmpty ? 0 : 1);
          return _Ref(n);
        }
      }
      return n ?? 0;
    }
    return switch (t) {
      'true' => true,
      'false' => false,
      'null' => null,
      _ => _Palabra(t),
    };
  }

  static final RegExp _referencia = RegExp(r'^\s+\d+\s+R([\s\[\]<>/()%]|$)');

  String _nombre() {
    final StringBuffer s = StringBuffer();
    while (p < b.length && !_blanco(b[p]) && !_delimita(b[p])) {
      if (b[p] == 35 && p + 2 < b.length) {
        final int? h = int.tryParse(String.fromCharCodes(b, p + 1, p + 3), radix: 16);
        if (h != null) {
          s.writeCharCode(h);
          p += 3;
          continue;
        }
      }
      s.writeCharCode(b[p++]);
    }
    return s.toString();
  }

  Uint8List _cadena() {
    final BytesBuilder v = BytesBuilder();
    int abiertos = 1;
    p++;
    while (p < b.length) {
      final int c = b[p++];
      if (c == 92 && p < b.length) {
        final int e = b[p++];
        switch (e) {
          case 110:
            v.addByte(10);
          case 114:
            v.addByte(13);
          case 116:
            v.addByte(9);
          case 98:
            v.addByte(8);
          case 102:
            v.addByte(12);
          case 13:
            if (p < b.length && b[p] == 10) p++;
          case 10:
            break;
          case >= 48 && <= 55:
            int n = e - 48;
            for (int i = 0; i < 2 && p < b.length && b[p] >= 48 && b[p] <= 55; i++) {
              n = n * 8 + b[p++] - 48;
            }
            v.addByte(n & 0xFF);
          default:
            v.addByte(e);
        }
        continue;
      }
      if (c == 40) abiertos++;
      if (c == 41 && --abiertos == 0) break;
      v.addByte(c);
    }
    return v.takeBytes();
  }

  Uint8List _hexadecimal() {
    p++;
    final int desde = p;
    while (p < b.length && b[p] != 62) {
      p++;
    }
    final Uint8List v = _deHexadecimal(Uint8List.sublistView(b, desde, p));
    p++;
    return v;
  }
}

int _hexa(int c) => switch (c) {
  >= 48 && <= 57 => c - 48,
  >= 65 && <= 70 => c - 55,
  >= 97 && <= 102 => c - 87,
  _ => -1,
};

Uint8List _deHexadecimal(Uint8List b) {
  final BytesBuilder v = BytesBuilder();
  int alto = -1;
  for (final int c in b) {
    if (c == 62) break;
    final int h = _hexa(c);
    if (h < 0) continue;
    if (alto < 0) {
      alto = h;
    } else {
      v.addByte(alto * 16 + h);
      alto = -1;
    }
  }
  if (alto >= 0) v.addByte(alto * 16);
  return v.takeBytes();
}

Uint8List _deAscii85(Uint8List b) {
  final BytesBuilder v = BytesBuilder();
  final List<int> g = <int>[];
  void soltar() {
    if (g.isEmpty) return;
    final int n = g.length;
    while (g.length < 5) {
      g.add(84);
    }
    final int x = g.fold(0, (int s, int d) => s * 85 + d);
    for (int i = 0; i < n - 1; i++) {
      v.addByte((x >> (24 - 8 * i)) & 0xFF);
    }
    g.clear();
  }

  for (final int c in b) {
    if (c == 126) break;
    if (c == 122 && g.isEmpty) {
      v.add(const <int>[0, 0, 0, 0]);
    } else if (c >= 33 && c <= 117) {
      g.add(c - 33);
      if (g.length == 5) soltar();
    }
  }
  soltar();
  return v.takeBytes();
}

/// Descomprime lo que se pueda: un archivo recortado entrega lo que alcanzó a leerse.
Uint8List _deFlate(Uint8List b) {
  final BytesBuilder v = BytesBuilder(copy: false);
  final RawZLibFilter f = RawZLibFilter.inflateFilter();
  try {
    for (int i = 0; i < b.length; i += 65536) {
      f.process(b, i, math.min(i + 65536, b.length));
      List<int>? t;
      while ((t = f.processed(flush: false)) != null) {
        v.add(t!);
        if (v.length > _maximoContenido) throw const FormatException('demasiado contenido');
      }
    }
    List<int>? t;
    while ((t = f.processed(end: true)) != null) {
      v.add(t!);
    }
  } on FormatException {
    if (v.length > _maximoContenido) rethrow;
  }
  return v.takeBytes();
}

Uint8List _deLzw(Uint8List b, bool temprano) {
  final BytesBuilder v = BytesBuilder();
  List<Uint8List> tabla = <Uint8List>[];
  void empezar() => tabla = <Uint8List>[
    for (int i = 0; i < 258; i++) Uint8List.fromList(<int>[if (i < 256) i]),
  ];
  empezar();
  int bits = 9, acumulado = 0, hay = 0;
  Uint8List? previa;
  for (final int c in b) {
    acumulado = ((acumulado << 8) | c) & 0xFFFFFF;
    hay += 8;
    if (hay < bits) continue;
    hay -= bits;
    final int k = (acumulado >> hay) & ((1 << bits) - 1);
    if (k == 257) break;
    if (k == 256) {
      empezar();
      bits = 9;
      previa = null;
      continue;
    }
    final Uint8List? antes = previa;
    final Uint8List actual;
    if (k < tabla.length) {
      actual = tabla[k];
    } else if (antes != null) {
      actual = Uint8List.fromList(<int>[...antes, antes.first]);
    } else {
      break;
    }
    v.add(actual);
    if (v.length > _maximoContenido) throw const FormatException('demasiado contenido');
    if (antes != null && tabla.length < 4096) {
      tabla.add(Uint8List.fromList(<int>[...antes, actual.first]));
    }
    final int lleno = tabla.length + (temprano ? 1 : 0);
    bits = lleno >= 2048
        ? 12
        : lleno >= 1024
        ? 11
        : lleno >= 512
        ? 10
        : 9;
    previa = actual;
  }
  return v.takeBytes();
}

/// Los objetos de un PDF. En vez de fiarse de su índice, que en muchos archivos está mal,
/// recorre el archivo: si un objeto aparece dos veces, vale el último.
class _Documento {
  _Documento(this.b, String clave) {
    if (_buscar('%PDF', 0, math.min(1024, b.length)) < 0) throw const FormatException('no es PDF');
    _recorrer();
    final Object? cifrado = valor(_final['Encrypt']);
    if (cifrado is Map<String, Object?>) _abrir(cifrado, clave);
    _abrirPaquetes();
  }

  final Uint8List b;
  final Map<int, Object?> _objetos = <int, Object?>{};
  final Map<String, Object?> _final = <String, Object?>{};
  final List<_Flujo> _paquetes = <_Flujo>[];
  CifradoPdf? _cifrado;

  int _buscar(String que, int desde, [int? tope]) {
    final List<int> q = que.codeUnits;
    final int fin = (tope ?? b.length) - q.length;
    for (int i = desde; i <= fin; i++) {
      int j = 0;
      while (j < q.length && b[i + j] == q[j]) {
        j++;
      }
      if (j == q.length) return i;
    }
    return -1;
  }

  bool _hay(String que, int en) {
    if (en < 0 || en + que.length > b.length) return false;
    for (int j = 0; j < que.length; j++) {
      if (b[en + j] != que.codeUnitAt(j)) return false;
    }
    return true;
  }

  void _anotarFinal(Map<String, Object?> d) {
    for (final String k in const <String>['Root', 'Encrypt', 'ID']) {
      if (d[k] != null) _final[k] = d[k];
    }
  }

  void _recorrer() {
    int i = 0;
    while (i < b.length - 2) {
      if (b[i] == 116 && _hay('trailer', i)) {
        final _Lexico l = _Lexico(b, i + 7);
        try {
          final Object? d = l.leer();
          if (d is Map<String, Object?>) _anotarFinal(d);
        } on FormatException {
          // Sigue por si hay otro.
        }
        i = math.max(l.p, i + 7);
        continue;
      }
      if (b[i] != 111 || !_hay('obj', i) || i == 0 || !_blanco(b[i - 1])) {
        i++;
        continue;
      }
      final (int, int)? cual = _cabecera(i);
      i += 3;
      if (cual == null) continue;
      final (int numero, int generacion) = cual;
      final _Lexico l = _Lexico(b, i);
      Object? o;
      try {
        o = l.leer();
      } on FormatException {
        i = math.max(l.p, i);
        continue;
      }
      i = l.p;
      if (o is Map<String, Object?>) {
        l._saltar();
        if (_hay('stream', l.p)) {
          int desde = l.p + 6;
          if (desde < b.length && b[desde] == 13) desde++;
          if (desde < b.length && b[desde] == 10) desde++;
          final Object? largo = o['Length'];
          int hasta = -1;
          if (largo is int && largo >= 0 && desde + largo <= b.length) {
            final int f = _buscar(
              'endstream',
              desde + largo,
              math.min(desde + largo + 32, b.length),
            );
            if (f >= 0) hasta = desde + largo;
          }
          if (hasta < 0) hasta = _buscar('endstream', desde);
          if (hasta < 0) hasta = b.length;
          final _Flujo f = _Flujo(o, desde, hasta, numero, generacion);
          final Object? tipo = o['Type'];
          if (tipo is _Nombre && tipo.v == 'XRef') {
            _anotarFinal(o);
          } else if (tipo is _Nombre && tipo.v == 'ObjStm') {
            _paquetes.add(f);
          }
          o = f;
          i = hasta;
        }
      }
      _objetos[numero] = o;
    }
  }

  /// `12 0 obj`: los dos números que van delante.
  (int, int)? _cabecera(int en) {
    int p = en;
    int? numero() {
      while (p > 0 && _blanco(b[p - 1])) {
        p--;
      }
      final int fin = p;
      while (p > 0 && _digito(b[p - 1]) && fin - p < 10) {
        p--;
      }
      return p == fin ? null : int.parse(String.fromCharCodes(b, p, fin));
    }

    final int? g = numero(), n = g == null ? null : numero();
    return n == null || g == null ? null : (n, g);
  }

  Object? valor(Object? o) {
    Object? v = o;
    for (int i = 0; v is _Ref && i < 32; i++) {
      v = _objetos[v.numero];
    }
    return v is _Ref ? null : v;
  }

  Map<String, Object?>? diccionario(Object? o) {
    final Object? v = valor(o);
    return v is Map<String, Object?>
        ? v
        : v is _Flujo
        ? v.dic
        : null;
  }

  List<Object?> lista(Object? o) {
    final Object? v = valor(o);
    return v is List<Object?> && v is! Uint8List ? v : const <Object?>[];
  }

  String? nombre(Object? o) {
    final Object? v = valor(o);
    return v is _Nombre ? v.v : null;
  }

  void _abrir(Map<String, Object?> d, String clave) {
    int entero(Object? o, int si) => valor(o) is num ? (valor(o)! as num).toInt() : si;
    Uint8List bytes(Object? o) => valor(o) is Uint8List ? valor(o)! as Uint8List : Uint8List(0);
    final int version = entero(d['V'], 0);
    if (nombre(d['Filter']) != 'Standard') throw const FormatException('cifrado desconocido');
    int bits = entero(d['Length'], 40);
    bool aes = false;
    if (version >= 4) {
      final String como = nombre(d['StmF']) ?? 'Identity';
      if (como == 'Identity') return;
      final Map<String, Object?>? f = diccionario(diccionario(d['CF'])?[como]);
      final String? metodo = nombre(f?['CFM']);
      if (metodo == null || metodo == 'None') return;
      aes = metodo.startsWith('AES');
      if (version == 4) bits = 128;
    }
    final List<Object?> id = lista(_final['ID']);
    _cifrado =
        CifradoPdf.abrir(
          clave: clave,
          version: version,
          revision: entero(d['R'], 2),
          bits: bits,
          permisos: entero(d['P'], 0),
          aes: aes,
          metadatos: valor(d['EncryptMetadata']) != false,
          o: bytes(d['O']),
          u: bytes(d['U']),
          ue: bytes(d['UE']),
          id: id.isEmpty ? Uint8List(0) : bytes(id.first),
        ) ??
        (throw const PdfConClave());
  }

  /// Los objetos que van comprimidos dentro de otro.
  void _abrirPaquetes() {
    for (final _Flujo f in _paquetes) {
      final Object? cuantos = valor(f.dic['N']), primero = valor(f.dic['First']);
      if (cuantos is! int || primero is! int) continue;
      try {
        final Uint8List d = datos(f);
        final _Lexico indice = _Lexico(d, 0, false);
        for (int i = 0; i < math.min(cuantos, 100000); i++) {
          final Object? n = indice.leer(), donde = indice.leer();
          if (n is! int || donde is! int || primero + donde >= d.length) break;
          // Uno suelto y posterior en el archivo es una corrección de este.
          final Object? ya = _objetos[n];
          if (ya is _Flujo && ya.desde > f.desde) continue;
          _objetos[n] = _Lexico(d, primero + donde).leer();
        }
      } on FormatException {
        continue;
      }
    }
  }

  Uint8List datos(_Flujo f) {
    final Object? largo = valor(f.dic['Length']);
    final int hasta = largo is int && largo >= 0 && f.desde + largo <= f.hasta
        ? f.desde + largo
        : f.hasta;
    Uint8List d = Uint8List.sublistView(b, f.desde, hasta);
    d = _cifrado?.descifrar(d, f.numero, f.generacion) ?? d;
    final Object? filtro = valor(f.dic['Filter']);
    final List<Object?> filtros = filtro is _Nombre ? <Object?>[filtro] : lista(filtro);
    for (final Object? x in filtros) {
      switch (nombre(x)) {
        case 'FlateDecode' || 'Fl':
          d = _deFlate(d);
        case 'ASCIIHexDecode' || 'AHx':
          d = _deHexadecimal(d);
        case 'ASCII85Decode' || 'A85':
          d = _deAscii85(d);
        case 'LZWDecode' || 'LZW':
          final Object? p = valor(f.dic['DecodeParms']);
          d = _deLzw(d, !(p is Map<String, Object?> && valor(p['EarlyChange']) == 0));
        case 'Crypt':
          break;
        default:
          throw const FormatException('filtro');
      }
    }
    return d;
  }

  /// El contenido de una página: puede venir partido en varios trozos.
  Uint8List contenido(Object? o) {
    final Object? v = valor(o);
    if (v is _Flujo) return datos(v);
    final BytesBuilder t = BytesBuilder();
    for (final Object? x in lista(v)) {
      final Object? f = valor(x);
      if (f is! _Flujo) continue;
      t
        ..add(datos(f))
        ..addByte(10);
      if (t.length > _maximoContenido) break;
    }
    return t.takeBytes();
  }

  List<(Map<String, Object?>, Map<String, Object?>)> paginas() {
    final List<(Map<String, Object?>, Map<String, Object?>)> v =
        <(Map<String, Object?>, Map<String, Object?>)>[];
    final Set<Map<String, Object?>> vistas = Set<Map<String, Object?>>.identity();
    void bajar(Object? o, Map<String, Object?> heredados, int nivel) {
      final Map<String, Object?>? d = diccionario(o);
      if (d == null || nivel > _maximoAnidado || v.length >= _maximoPaginas || !vistas.add(d)) {
        return;
      }
      final Map<String, Object?> suyos = diccionario(d['Resources']) ?? heredados;
      if (valor(d['Kids']) is List<Object?>) {
        for (final Object? h in lista(d['Kids'])) {
          bajar(h, suyos, nivel + 1);
        }
      } else {
        v.add((d, suyos));
      }
    }

    bajar(diccionario(_final['Root'])?['Pages'], const <String, Object?>{}, 0);
    if (v.isEmpty) {
      for (final Object? o in _objetos.values) {
        if (o is Map<String, Object?> && nombre(o['Type']) == 'Page') {
          bajar(o, const <String, Object?>{}, 0);
        }
      }
    }
    return v;
  }
}

typedef _Matriz = List<double>;
const _Matriz _identidad = <double>[1, 0, 0, 1, 0, 0];

_Matriz _por(_Matriz m, _Matriz n) => <double>[
  m[0] * n[0] + m[1] * n[2],
  m[0] * n[1] + m[1] * n[3],
  m[2] * n[0] + m[3] * n[2],
  m[2] * n[1] + m[3] * n[3],
  m[4] * n[0] + m[5] * n[2] + n[4],
  m[4] * n[1] + m[5] * n[3] + n[5],
];

/// Cómo se leen los códigos de una fuente y cuánto avanza cada uno, en milésimas del cuerpo.
class _Fuente {
  _Fuente(_Documento doc, Map<String, Object?> d) {
    final List<Object?> hijas = doc.lista(d['DescendantFonts']);
    compuesta = hijas.isNotEmpty;
    final Object? aUnicode = doc.valor(d['ToUnicode']);
    if (aUnicode is _Flujo) {
      try {
        _leerMapa(doc.datos(aUnicode));
      } on FormatException {
        // Sin mapa quedan los códigos de siempre.
      }
    }
    if (compuesta) {
      final Map<String, Object?> h = doc.diccionario(hijas.first) ?? const <String, Object?>{};
      final Object? dw = doc.valor(h['DW']);
      _defecto = dw is num ? dw.toDouble() : 1000;
      final List<Object?> w = doc.lista(h['W']);
      int i = 0;
      while (i + 1 < w.length) {
        final Object? a = doc.valor(w[i]), s = doc.valor(w[i + 1]);
        if (a is! num) break;
        if (s is List<Object?>) {
          for (final (int k, Object? x) in s.indexed) {
            final Object? n = doc.valor(x);
            if (n is num) _anchos[a.toInt() + k] = n.toDouble();
          }
          i += 2;
        } else if (s is num && i + 2 < w.length && doc.valor(w[i + 2]) is num) {
          final double n = (doc.valor(w[i + 2])! as num).toDouble();
          for (int c = a.toInt(); c <= math.min(s.toInt(), 65535); c++) {
            _anchos[c] = n;
          }
          i += 3;
        } else {
          break;
        }
      }
      return;
    }
    final Object? primero = doc.valor(d['FirstChar']);
    final List<Object?> w = doc.lista(d['Widths']);
    if (primero is num && w.isNotEmpty) {
      _defecto = 500;
      for (final (int k, Object? x) in w.indexed) {
        final Object? n = doc.valor(x);
        _anchos[primero.toInt() + k] = n is num ? n.toDouble() : 0;
      }
    } else {
      // Las catorce fuentes de siempre no traen anchos: los de Helvetica, por encima.
      for (int c = 0; c < 256; c++) {
        _anchos[c] = c >= 65 && c <= 90
            ? 680
            : ' .,ilI'.codeUnits.contains(c)
            ? 278
            : 540;
      }
    }
    final Object? cod = doc.valor(d['Encoding']);
    final String? base = cod is _Nombre
        ? cod.v
        : cod is Map<String, Object?>
        ? doc.nombre(cod['BaseEncoding'])
        : null;
    for (int c = 0; c < 256; c++) {
      if (_letras.containsKey(c)) continue;
      _letras[c] = c < 128
          ? String.fromCharCode(c)
          : base == 'MacRomanEncoding'
          ? _macRoman[c - 128]
          : c < 160
          ? _windows[c - 128]
          : String.fromCharCode(c);
    }
    if (cod is Map<String, Object?> && aUnicode is! _Flujo) {
      int c = 0;
      for (final Object? x in doc.lista(cod['Differences'])) {
        final Object? v = doc.valor(x);
        if (v is num) {
          c = v.toInt();
        } else if (v is _Nombre) {
          final String? letra = _deGlifo(v.v);
          if (letra != null) _letras[c] = letra;
          c++;
        }
      }
    }
  }

  late final bool compuesta;
  final Map<int, double> _anchos = <int, double>{};
  final Map<int, String> _letras = <int, String>{};
  double _defecto = 500;

  void _leerMapa(Uint8List datos) {
    int codigo(Uint8List x) => x.fold(0, (int s, int c) => (s << 8 | c) & 0xFFFFFFFF);
    String letras(Uint8List x) => x.length == 1
        ? String.fromCharCode(x[0])
        : String.fromCharCodes(<int>[
            for (int i = 0; i + 1 < x.length; i += 2) x[i] << 8 | x[i + 1],
          ]);
    final _Lexico l = _Lexico(datos, 0, false);
    final List<Object?> v = <Object?>[];
    Object? o;
    while (!identical(o = l.leer(), _Lexico.fin)) {
      if (o is! _Palabra) {
        v.add(o);
        continue;
      }
      if (o.v == 'endbfchar') {
        for (int i = 0; i + 1 < v.length; i += 2) {
          if ((v[i], v[i + 1]) case (final Uint8List a, final Uint8List t)) {
            _letras[codigo(a)] = letras(t);
          }
        }
      } else if (o.v == 'endbfrange') {
        for (int i = 0; i + 2 < v.length; i += 3) {
          final Object? a = v[i], z = v[i + 1], t = v[i + 2];
          if (a is! Uint8List || z is! Uint8List) continue;
          final int desde = codigo(a), hasta = math.min(codigo(z), desde + 65535);
          if (t is Uint8List && t.isNotEmpty) {
            final List<int> u = letras(t).codeUnits;
            if (u.isEmpty) continue;
            for (int c = desde; c <= hasta; c++) {
              _letras[c] = String.fromCharCodes(<int>[
                ...u.take(u.length - 1),
                (u.last + c - desde) & 0xFFFF,
              ]);
            }
          } else if (t is List<Object?>) {
            for (final (int k, Object? x) in t.indexed) {
              if (x is Uint8List) _letras[desde + k] = letras(x);
            }
          }
        }
      }
      v.clear();
    }
  }

  /// El texto de [b], su avance y cuántas letras son.
  (String, double, int) leer(Uint8List b) {
    final StringBuffer s = StringBuffer();
    double ancho = 0;
    int n = 0;
    final int paso = compuesta ? 2 : 1;
    for (int i = 0; i + paso <= b.length; i += paso) {
      final int c = compuesta ? b[i] << 8 | b[i + 1] : b[i];
      s.write(_letras[c] ?? '');
      ancho += _anchos[c] ?? _defecto;
      n++;
    }
    return (s.toString(), ancho, n);
  }
}

const String _windows = '€•‚ƒ„…†‡ˆ‰Š‹Œ•Ž••‘’“”•–—˜™š›œ•žŸ';
const String _macRoman =
    'ÄÅÇÉÑÖÜáàâäãåçéèêëíìîïñóòôöõúùûü†°¢£§•¶ß®©™´¨≠ÆØ∞±≤≥¥µ∂∑∏π∫ªºΩæø'
    '¿¡¬√ƒ≈∆«»…\u00a0ÀÃÕŒœ–—“”‘’÷◊ÿŸ⁄€‹›ﬁﬂ‡·‚„‰ÂÊÁËÈÍÎÏÌÓÔ\uf8ffÒÚÛÙıˆ˜¯˘˙˚¸˝˛ˇ';

const Map<String, String> _glifos = <String, String>{
  'space': ' ', 'nbspace': ' ', 'period': '.', 'comma': ',', 'colon': ':', 'semicolon': ';', //
  'hyphen': '-', 'minus': '−', 'endash': '–', 'emdash': '—', 'plus': '+', 'slash': '/', //
  'dollar': r'$', 'percent': '%', 'parenleft': '(', 'parenright': ')', 'asterisk': '*', //
  'numbersign': '#', 'ampersand': '&', 'at': '@', 'equal': '=', 'underscore': '_', //
  'quotesingle': "'", 'quoteright': '’', 'quoteleft': '‘', 'quotedbl': '"', 'bullet': '•', //
  'exclam': '!', 'exclamdown': '¡', 'question': '?', 'questiondown': '¿', 'bar': '|', //
  'Euro': '€', 'degree': '°', 'ordfeminine': 'ª', 'ordmasculine': 'º', 'fi': 'fi', 'fl': 'fl', //
  'zero': '0', 'one': '1', 'two': '2', 'three': '3', 'four': '4', 'five': '5', 'six': '6', //
  'seven': '7', 'eight': '8', 'nine': '9', //
};

const Map<String, String> _acentos = <String, String>{
  'acute': 'ÁÉÍÓÚáéíóúAEIOUaeiou',
  'grave': 'ÀÈÌÒÙàèìòùAEIOUaeiou',
  'circumflex': 'ÂÊÎÔÛâêîôûAEIOUaeiou',
  'dieresis': 'ÄËÏÖÜäëïöüAEIOUaeiou',
  'tilde': 'ÃÑÕãñõANOano',
  'cedilla': 'ÇçCc',
};

/// La letra que nombra un glifo (`aacute`, `uni00E1`, `seven`).
String? _deGlifo(String nombre) {
  final String n = nombre.split('.').first;
  if (n.length == 1) return n;
  final String? directo = _glifos[n];
  if (directo != null) return directo;
  for (final MapEntry<String, String> a in _acentos.entries) {
    if (n.length == a.key.length + 1 && n.endsWith(a.key)) {
      final int mitad = a.value.length ~/ 2;
      final int i = a.value.indexOf(n[0], mitad);
      if (i >= 0) return a.value[i - mitad];
    }
  }
  final RegExpMatch? u = RegExp(r'^(?:uni|u)([0-9A-Fa-f]{4,6})$').firstMatch(n);
  final int? c = u == null ? null : int.tryParse(u[1]!, radix: 16);
  return c == null || c > 0x10FFFF ? null : String.fromCharCode(c);
}

/// Un trozo de texto en su sitio.
class _Trozo {
  const _Trozo(this.x, this.hasta, this.y, this.cuerpo, this.texto);

  final double x;
  final double hasta;
  final double y;
  final double cuerpo;
  final String texto;
}

class _Pagina {
  _Pagina(this.doc);

  final _Documento doc;
  final List<_Trozo> _trozos = <_Trozo>[];
  final Map<Map<String, Object?>, _Fuente> _fuentes = Map<Map<String, Object?>, _Fuente>.identity();

  Object? _recurso(List<Map<String, Object?>> recursos, String clase, String nombre) {
    for (final Map<String, Object?> r in recursos) {
      final Object? v = doc.valor(doc.diccionario(r[clase])?[nombre]);
      if (v != null) return v;
    }
    return null;
  }

  void recorrer(
    Uint8List contenido,
    List<Map<String, Object?>> recursos,
    _Matriz base, [
    int nivel = 0,
  ]) {
    final _Lexico l = _Lexico(contenido, 0, false);
    final List<_Matriz> pila = <_Matriz>[];
    _Matriz ctm = base, tm = _identidad, linea = _identidad;
    double cuerpo = 1, interlineado = 0, entreLetras = 0, entrePalabras = 0;
    _Fuente? fuente;
    final List<Object?> args = <Object?>[];
    void bajar(double x, double y) => tm = linea = _por(<double>[1, 0, 0, 1, x, y], linea);
    void escribir(List<Object?> piezas) {
      final _Fuente? f = fuente;
      if (f == null) return;
      final StringBuffer texto = StringBuffer();
      double avance = 0, desde = 0; // en unidades de texto, ya con el cuerpo
      void soltar() {
        _anotar(texto.toString(), _por(tm, ctm), desde, avance, cuerpo);
        texto.clear();
        desde = avance;
      }

      for (final Object? p in piezas) {
        if (p is Uint8List) {
          final (String t, double ancho, int letras) = f.leer(p);
          final int espacios = f.compuesta ? 0 : p.where((int c) => c == 32).length;
          avance += ancho / 1000 * cuerpo + entreLetras * letras + entrePalabras * espacios;
          texto.write(t);
        } else if (p is num) {
          avance -= p / 1000 * cuerpo;
          // Más de cuerpo y medio es otra columna; un hueco menor, un espacio.
          if (p < -1500) {
            soltar();
          } else if (p < -180 && !texto.toString().endsWith(' ')) {
            texto.write(' ');
          }
        }
      }
      soltar();
      tm = _por(<double>[1, 0, 0, 1, avance, 0], tm);
    }

    Object? o;
    while (!identical(o = l.leer(), _Lexico.fin)) {
      if (o is! _Palabra) {
        if (args.length < 512) args.add(o);
        continue;
      }
      final List<double> n = <double>[
        for (final Object? a in args)
          if (a is num) a.toDouble(),
      ];
      switch (o.v) {
        case 'q':
          if (pila.length < 512) pila.add(ctm);
        case 'Q':
          if (pila.isNotEmpty) ctm = pila.removeLast();
        case 'cm' when n.length >= 6:
          ctm = _por(n.sublist(0, 6), ctm);
        case 'BT':
          tm = linea = _identidad;
        case 'Tm' when n.length >= 6:
          tm = linea = n.sublist(0, 6);
        case 'Td' when n.length == 2:
          bajar(n[0], n[1]);
        case 'TD' when n.length == 2:
          interlineado = -n[1];
          bajar(n[0], n[1]);
        case 'T*':
          bajar(0, -interlineado);
        case 'TL' when n.isNotEmpty:
          interlineado = n[0];
        case 'Tc':
          entreLetras = n.firstOrNull ?? 0;
        case 'Tw':
          entrePalabras = n.firstOrNull ?? 0;
        case 'Tf':
          cuerpo = n.firstOrNull ?? cuerpo;
          final Object? nombre = args.firstOrNull;
          final Object? d = nombre is _Nombre ? _recurso(recursos, 'Font', nombre.v) : null;
          fuente = d is Map<String, Object?>
              ? _fuentes.putIfAbsent(d, () => _Fuente(doc, d))
              : null;
        case 'Tj':
          escribir(args.reversed.take(1).toList());
        case "'" || '"':
          bajar(0, -interlineado);
          escribir(args.reversed.take(1).toList());
        case 'TJ':
          final Object? v = args.lastOrNull;
          if (v is List<Object?>) escribir(v);
        case 'Do' when nivel < 4:
          final Object? nombre = args.firstOrNull;
          final Object? f = nombre is _Nombre ? _recurso(recursos, 'XObject', nombre.v) : null;
          if (f is _Flujo && doc.nombre(f.dic['Subtype']) == 'Form') {
            final List<double> propia = <double>[
              for (final Object? x in doc.lista(f.dic['Matrix']))
                if (doc.valor(x) case final num v) v.toDouble(),
            ];
            final Map<String, Object?>? suyos = doc.diccionario(f.dic['Resources']);
            try {
              recorrer(
                doc.datos(f),
                <Map<String, Object?>>[?suyos, ...recursos],
                propia.length == 6 ? _por(propia, ctm) : ctm,
                nivel + 1,
              );
            } on FormatException {
              // Un sello dañado no impide leer la página.
            }
          }
        case 'ID':
          // Una imagen dentro del propio contenido: se salta hasta su final.
          int p = l.p;
          while (p + 3 < contenido.length &&
              !(_blanco(contenido[p]) &&
                  contenido[p + 1] == 69 &&
                  contenido[p + 2] == 73 &&
                  _blanco(contenido[p + 3]))) {
            p++;
          }
          l.p = p + 3;
      }
      args.clear();
    }
  }

  /// Guarda un trozo que va de [desde] a [hasta] sobre la línea base de [m].
  void _anotar(String texto, _Matriz m, double desde, double hasta, double cuerpo) {
    if (texto.trim().isEmpty) return;
    final double escala = math.sqrt(m[0] * m[0] + m[1] * m[1]);
    // Una página apaisada se guarda girada: se lee por su otro eje.
    final bool girada = m[1].abs() > m[0].abs();
    final double x = girada ? m[5] * m[1].sign : m[4];
    final double y = girada ? -m[4] * m[1].sign : m[5];
    _trozos.add(
      _Trozo(
        x + desde * escala,
        x + hasta * escala,
        y,
        math.max(1, (cuerpo * math.sqrt(m[2] * m[2] + m[3] * m[3])).abs()),
        texto,
      ),
    );
  }

  /// Los trozos de la página, en líneas.
  Iterable<String> lineas() {
    final List<_Trozo> v = <_Trozo>[..._trozos]..sort((_Trozo a, _Trozo b) => b.y.compareTo(a.y));
    final List<List<_Trozo>> lineas = <List<_Trozo>>[];
    for (final _Trozo t in v) {
      final _Trozo? primero = lineas.lastOrNull?.first;
      if (primero != null && (primero.y - t.y).abs() <= 0.4 * math.min(primero.cuerpo, t.cuerpo)) {
        lineas.last.add(t);
      } else {
        lineas.add(<_Trozo>[t]);
      }
    }
    return lineas.map((List<_Trozo> l) {
      l.sort((_Trozo a, _Trozo b) => a.x.compareTo(b.x));
      final StringBuffer s = StringBuffer();
      double hasta = double.negativeInfinity;
      for (final _Trozo t in l) {
        if (s.isNotEmpty && t.x - hasta > 0.15 * t.cuerpo) s.write(' ');
        s.write(t.texto);
        hasta = t.hasta;
      }
      return s.toString();
    });
  }
}
