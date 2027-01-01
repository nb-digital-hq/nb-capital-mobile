import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// El descifrado estándar de un PDF con clave: RC4 de 40 a 128 bits y AES de 128 y 256.
/// La clave solo se usa para abrir el archivo: no se guarda ni sale del teléfono.
class CifradoPdf {
  CifradoPdf._(this._clave, this._aes, this._directa);

  final Uint8List _clave;
  final bool _aes;

  /// En los PDF de revisión 5 y 6 la misma clave vale para todos los objetos.
  final bool _directa;

  /// Los 32 bytes con los que se completa una clave corta.
  static const List<int> _relleno = <int>[
    0x28,
    0xBF,
    0x4E,
    0x5E,
    0x4E,
    0x75,
    0x8A,
    0x41,
    0x64,
    0x00,
    0x4E,
    0x56,
    0xFF,
    0xFA,
    0x01,
    0x08, //
    0x2E,
    0x2E,
    0x00,
    0xB6,
    0xD0,
    0x68,
    0x3E,
    0x80,
    0x2F,
    0x0C,
    0xA9,
    0xFE,
    0x64,
    0x53,
    0x69,
    0x7A, //
  ];

  /// Devuelve `null` si la clave no abre el documento.
  static CifradoPdf? abrir({
    required String clave,
    required int version,
    required int revision,
    required int bits,
    required int permisos,
    required bool aes,
    required bool metadatos,
    required Uint8List o,
    required Uint8List u,
    required Uint8List ue,
    required Uint8List id,
  }) {
    if (version >= 5) {
      final List<int> todos = utf8.encode(clave);
      final Uint8List p = Uint8List.fromList(todos.sublist(0, todos.length.clamp(0, 127)));
      if (u.length < 48 || ue.length < 32) return null;
      Uint8List resumen(Uint8List sal) => revision >= 6
          ? _resumenReforzado(p, sal)
          : Uint8List.fromList(sha256.convert(<int>[...p, ...sal]).bytes);
      if (!_iguales(resumen(Uint8List.sublistView(u, 32, 40)), u, 32)) return null;
      final Uint8List k = _Aes(resumen(Uint8List.sublistView(u, 40, 48)))
          .descifrar(Uint8List.sublistView(ue, 0, 32), Uint8List(16));
      return CifradoPdf._(k, true, true);
    }
    if (version < 1 || version == 3 || o.length < 32) return null;
    final int n = revision == 2 ? 5 : (bits ~/ 8).clamp(5, 16);
    final List<int> relleno = <int>[
      ...clave.codeUnits.map((int c) => c & 0xFF),
      ..._relleno,
    ].sublist(0, 32);
    List<int> k = md5.convert(<int>[
      ...relleno,
      ...o.sublist(0, 32),
      for (int i = 0; i < 4; i++) (permisos >> (8 * i)) & 0xFF,
      ...id,
      if (revision >= 4 && !metadatos) ...<int>[255, 255, 255, 255],
    ]).bytes;
    if (revision >= 3) {
      for (int i = 0; i < 50; i++) {
        k = md5.convert(k.sublist(0, n)).bytes;
      }
    }
    final Uint8List propia = Uint8List.fromList(k.sublist(0, n));
    if (revision == 2) {
      if (!_iguales(_rc4(propia, Uint8List.fromList(_relleno)), u, 32)) return null;
    } else {
      Uint8List x = Uint8List.fromList(md5.convert(<int>[..._relleno, ...id]).bytes);
      for (int i = 0; i < 20; i++) {
        x = _rc4(Uint8List.fromList(<int>[for (final int b in propia) b ^ i]), x);
      }
      if (!_iguales(x, u, 16)) return null;
    }
    return CifradoPdf._(propia, aes, false);
  }

  /// Descifra los datos del objeto [numero].
  Uint8List descifrar(Uint8List datos, int numero, int generacion) {
    final Uint8List k = _directa
        ? _clave
        : Uint8List.fromList(
            md5
                .convert(<int>[
                  ..._clave,
                  numero & 0xFF,
                  (numero >> 8) & 0xFF,
                  (numero >> 16) & 0xFF,
                  generacion & 0xFF,
                  (generacion >> 8) & 0xFF,
                  if (_aes) ...'sAlT'.codeUnits,
                ])
                .bytes
                .sublist(0, (_clave.length + 5).clamp(5, 16)),
          );
    if (!_aes) return _rc4(k, datos);
    final int largo = datos.length - datos.length % 16;
    if (largo < 32) return Uint8List(0);
    final Uint8List claro = _Aes(k)
        .descifrar(Uint8List.sublistView(datos, 16, largo), Uint8List.sublistView(datos, 0, 16));
    final int sobra = claro.last;
    return sobra >= 1 && sobra <= 16
        ? Uint8List.sublistView(claro, 0, claro.length - sobra)
        : claro;
  }

  /// El resumen de la revisión 6 (ISO 32000-2, algoritmo 2.B).
  static Uint8List _resumenReforzado(Uint8List clave, Uint8List sal) {
    List<int> k = sha256.convert(<int>[...clave, ...sal]).bytes;
    int ultimo = 0;
    for (int i = 0; i < 64 || ultimo > i - 32; i++) {
      final List<int> una = <int>[...clave, ...k];
      final Uint8List k1 = Uint8List(una.length * 64);
      for (int j = 0; j < 64; j++) {
        k1.setAll(j * una.length, una);
      }
      final Uint8List e = _Aes(Uint8List.fromList(k.sublist(0, 16)))
          .cifrar(k1, Uint8List.fromList(k.sublist(16, 32)));
      int resto = 0;
      for (int j = 0; j < 16; j++) {
        resto += e[j];
      }
      final Hash h = switch (resto % 3) {
        0 => sha256,
        1 => sha384,
        _ => sha512,
      };
      k = h.convert(e).bytes;
      ultimo = e.last;
    }
    return Uint8List.fromList(k.sublist(0, 32));
  }

  static bool _iguales(Uint8List a, Uint8List b, int n) {
    if (a.length < n || b.length < n) return false;
    int d = 0;
    for (int i = 0; i < n; i++) {
      d |= a[i] ^ b[i];
    }
    return d == 0;
  }

  static Uint8List _rc4(Uint8List clave, Uint8List datos) {
    final Uint8List s = Uint8List.fromList(<int>[for (int i = 0; i < 256; i++) i]);
    int j = 0;
    for (int i = 0; i < 256; i++) {
      j = (j + s[i] + clave[i % clave.length]) & 0xFF;
      final int t = s[i];
      s[i] = s[j];
      s[j] = t;
    }
    final Uint8List v = Uint8List(datos.length);
    int a = 0, b = 0;
    for (int k = 0; k < datos.length; k++) {
      a = (a + 1) & 0xFF;
      b = (b + s[a]) & 0xFF;
      final int t = s[a];
      s[a] = s[b];
      s[b] = t;
      v[k] = datos[k] ^ s[(s[a] + s[b]) & 0xFF];
    }
    return v;
  }
}

/// AES en modo CBC, sin relleno. Aquí solo abre archivos de la persona: no protege nada,
/// así que no hace falta que tarde siempre lo mismo.
class _Aes {
  _Aes(Uint8List clave) : _rondas = clave.length ~/ 4 + 6 {
    final int nk = clave.length ~/ 4;
    _w = Uint8List(16 * (_rondas + 1))..setAll(0, clave);
    int rcon = 1;
    for (int i = nk; i < 4 * (_rondas + 1); i++) {
      final List<int> t = _w.sublist(4 * (i - 1), 4 * i);
      if (i % nk == 0) {
        final int p = t[0];
        t[0] = _s[t[1]] ^ rcon;
        t[1] = _s[t[2]];
        t[2] = _s[t[3]];
        t[3] = _s[p];
        rcon = _doble(rcon);
      } else if (nk > 6 && i % nk == 4) {
        for (int j = 0; j < 4; j++) {
          t[j] = _s[t[j]];
        }
      }
      for (int j = 0; j < 4; j++) {
        _w[4 * i + j] = _w[4 * (i - nk) + j] ^ t[j];
      }
    }
  }

  final int _rondas;
  late final Uint8List _w;

  static int _doble(int x) => ((x << 1) ^ ((x & 0x80) != 0 ? 0x11B : 0)) & 0xFF;

  static int _por(int a, int b) {
    int r = 0, x = a, y = b;
    while (y != 0) {
      if (y & 1 != 0) r ^= x;
      x = _doble(x);
      y >>= 1;
    }
    return r;
  }

  /// La tabla de sustitución, calculada: el inverso en GF(2^8) y su transformación.
  static final Uint8List _s = () {
    final Uint8List s = Uint8List(256);
    int p = 1, q = 1;
    do {
      p = p ^ _doble(p);
      q ^= q << 1;
      q ^= q << 2;
      q ^= q << 4;
      q &= 0xFF;
      if (q & 0x80 != 0) q ^= 0x09;
      int giro(int n) => ((q << n) | (q >> (8 - n))) & 0xFF;
      s[p] = q ^ giro(1) ^ giro(2) ^ giro(3) ^ giro(4) ^ 0x63;
    } while (p != 1);
    s[0] = 0x63;
    return s;
  }();
  static final Uint8List _inversa = () {
    final Uint8List v = Uint8List(256);
    for (int i = 0; i < 256; i++) {
      v[_s[i]] = i;
    }
    return v;
  }();
  static Uint8List _tabla(int k) =>
      Uint8List.fromList(<int>[for (int i = 0; i < 256; i++) _por(i, k)]);
  static final Uint8List _x9 = _tabla(9), _x11 = _tabla(11), _x13 = _tabla(13), _x14 = _tabla(14);

  void _sumar(Uint8List e, int ronda) {
    for (int i = 0; i < 16; i++) {
      e[i] ^= _w[16 * ronda + i];
    }
  }

  Uint8List cifrar(Uint8List datos, Uint8List inicio) {
    final Uint8List v = Uint8List(datos.length), e = Uint8List(16), t = Uint8List(16);
    Uint8List previo = inicio;
    for (int p = 0; p + 16 <= datos.length; p += 16) {
      for (int i = 0; i < 16; i++) {
        e[i] = datos[p + i] ^ previo[i];
      }
      _sumar(e, 0);
      for (int r = 1; r <= _rondas; r++) {
        for (int i = 0; i < 16; i++) {
          t[i] = _s[e[(i + 4 * (i % 4)) % 16]];
        }
        if (r == _rondas) {
          e.setAll(0, t);
        } else {
          for (int c = 0; c < 16; c += 4) {
            final int todo = t[c] ^ t[c + 1] ^ t[c + 2] ^ t[c + 3];
            for (int i = 0; i < 4; i++) {
              e[c + i] = t[c + i] ^ todo ^ _doble(t[c + i] ^ t[c + (i + 1) % 4]);
            }
          }
        }
        _sumar(e, r);
      }
      v.setAll(p, e);
      previo = Uint8List.sublistView(v, p, p + 16);
    }
    return v;
  }

  Uint8List descifrar(Uint8List datos, Uint8List inicio) {
    final Uint8List v = Uint8List(datos.length), e = Uint8List(16), t = Uint8List(16);
    for (int p = 0; p + 16 <= datos.length; p += 16) {
      e.setRange(0, 16, datos, p);
      _sumar(e, _rondas);
      for (int r = _rondas - 1; r >= 0; r--) {
        // Filas desplazadas al revés: cada byte vuelve a su columna.
        for (int i = 0; i < 16; i++) {
          t[(i + 4 * (i % 4)) % 16] = _inversa[e[i]];
        }
        _sumar(t, r);
        if (r == 0) {
          e.setAll(0, t);
        } else {
          for (int c = 0; c < 16; c += 4) {
            final int a = t[c], b = t[c + 1], d = t[c + 2], f = t[c + 3];
            e[c] = _x14[a] ^ _x11[b] ^ _x13[d] ^ _x9[f];
            e[c + 1] = _x9[a] ^ _x14[b] ^ _x11[d] ^ _x13[f];
            e[c + 2] = _x13[a] ^ _x9[b] ^ _x14[d] ^ _x11[f];
            e[c + 3] = _x11[a] ^ _x13[b] ^ _x9[d] ^ _x14[f];
          }
        }
      }
      for (int i = 0; i < 16; i++) {
        v[p + i] = e[i] ^ (p == 0 ? inicio[i] : datos[p - 16 + i]);
      }
    }
    return v;
  }
}
