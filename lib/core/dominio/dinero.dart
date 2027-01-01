import 'package:intl/intl.dart';

/// Todo monto se guarda en centésimas enteras (`*_minor`) y toda tasa en puntos básicos
/// (`*_bp`), también en las monedas que no enseñan decimales (ADR-003).

const int montoMaximo = 100000000000000;

/// Monedas que la app ofrece de fábrica. Se admite cualquier código de tres letras.
const List<String> monedas = <String>[
  'COP',
  'USD',
  'EUR',
  'MXN',
  'BRL',
  'ARS',
  'CLP',
  'PEN',
  'UYU',
  'GTQ',
  'CRC',
  'DOP',
];

const Set<String> _sinDecimales = <String>{'COP', 'CLP', 'PYG', 'JPY', 'KRW', 'VND', 'ISK', 'UGX'};

/// Decimales que se **enseñan** de una moneda.
int decimales(String moneda) => _sinDecimales.contains(moneda) ? 0 : 2;

bool monedaValida(String m) => RegExp(r'^[A-Z]{3}$').hasMatch(m);

bool montoValido(int m) => m >= 0 && m <= montoMaximo;

/// Cómo se escriben las cifras donde vive la persona: manda el país y no el idioma. Lo fija
/// el perfil cada vez que se lee.
class _Convencion {
  const _Convencion(this.miles, this.coma, {this.detras = false});

  final String miles;
  final String coma;
  final bool detras;
}

String _pais = '';
String _principal = 'COP';

/// Fija el país y la moneda principal con los que se escribe el dinero.
void fijarFormato({required String pais, required String moneda}) {
  _pais = pais;
  _principal = moneda;
}

String get monedaPrincipal => _principal;

/// Lo que se ve en lugar de una cifra cuando los montos están ocultos.
const String montoOculto = '••••';

/// Una cifra estimada, sin céntimos: darlos sería fingir una precisión que no tiene.
int estimado(int monto) => (monto / 100).round() * 100;

/// Una cifra lejana, con cuatro cifras significativas: «alrededor de 154.600.000».
int aproximado(int monto) {
  int paso = 100;
  while (monto.abs() ~/ paso >= 10000) {
    paso *= 10;
  }
  return (monto / paso).round() * paso;
}

/// Ocultar los montos en toda la app: para abrirla en el bus o al compartir pantalla. Lo
/// fija `montosOcultosProvider`; no cifra ni borra nada.
bool montosOcultos = false;

_Convencion get _convencion => switch (_pais) {
  'MX' || 'PE' || 'US' || 'GT' || 'DO' || 'PA' => const _Convencion(',', '.'),
  'ES' => const _Convencion('.', ',', detras: true),
  'CR' => const _Convencion('\u00a0', ','),
  'CO' ||
  'AR' ||
  'CL' ||
  'EC' ||
  'UY' ||
  'BR' ||
  'VE' ||
  'BO' ||
  'PY' => const _Convencion('.', ','),
  _ when Intl.defaultLocale == 'en' => const _Convencion(',', '.'),
  _ => const _Convencion('.', ','),
};

/// El separador decimal que se usa donde vive la persona.
String get separadorDecimal => _convencion.coma;

/// La moneda principal lleva su símbolo corto («$»); las demás, el completo («US$»), para
/// que dólares y pesos no se confundan en la misma pantalla.
String simbolo(String moneda) => switch (moneda) {
  'USD' when _principal == 'USD' => r'$',
  'USD' => r'US$',
  'EUR' => '€',
  'BRL' => r'R$',
  'PEN' => 'S/',
  'GTQ' => 'Q',
  'CRC' => '₡',
  'COP' || 'MXN' || 'ARS' || 'CLP' || 'UYU' || 'DOP' when moneda == _principal => r'$',
  _ => moneda,
};

String _agrupar(String digitos, String miles) {
  final StringBuffer s = StringBuffer();
  for (int i = 0; i < digitos.length; i++) {
    if (i > 0 && (digitos.length - i) % 3 == 0) s.write(miles);
    s.write(digitos[i]);
  }
  return s.toString();
}

/// La cifra sin símbolo: `125000000` en COP → `1.250.000`.
String cifra(int minor, String moneda) {
  final _Convencion c = _convencion;
  final int a = minor.abs();
  final int centavos = a % 100;
  final String entero = _agrupar((a ~/ 100).toString(), c.miles);
  return decimales(moneda) > 0 || centavos != 0
      ? '$entero${c.coma}${centavos.toString().padLeft(2, '0')}'
      : entero;
}

/// `125000000` en COP → `$ 1.250.000`. Con [signo], lo positivo lleva `+`. Con los montos
/// ocultos, `••••`, salvo con [siempre]: un recibo o el precio de un artículo son para
/// enseñarlos.
String dinero(int? minor, String moneda, {bool signo = false, bool siempre = false}) {
  if (minor == null) return '—';
  if (montosOcultos && !siempre) return montoOculto;
  final String s = minor < 0
      ? '-'
      : signo && minor > 0
      ? '+'
      : '';
  final String n = cifra(minor, moneda);
  // Espacios que no parten la línea: el símbolo no se separa de su cifra.
  return _convencion.detras ? '$s$n\u00a0${simbolo(moneda)}' : '$s${simbolo(moneda)}\u00a0$n';
}

/// Para sitios estrechos: `1,3 M`, `850 k`. Por debajo de diez mil, la cifra entera.
String dineroCorto(int? minor, String moneda) {
  if (minor == null) return '—';
  if (montosOcultos) return montoOculto;
  final double u = minor.abs() / 100;
  if (u < 10000) return dinero((minor / 100).round() * 100, moneda);
  final (double v, String sufijo) = u >= 999500000
      ? (u / 1000000000, 'MM')
      : u >= 999500
      ? (u / 1000000, 'M')
      : (u / 1000, 'k');
  final String t = v.toStringAsFixed(v < 100 ? 1 : 0).replaceFirst(RegExp(r'\.0$'), '');
  final String n = '${t.replaceFirst('.', _convencion.coma)}\u00a0$sufijo';
  final String s = minor < 0 ? '-' : '';
  return _convencion.detras ? '$s$n\u00a0${simbolo(moneda)}' : '$s${simbolo(moneda)}\u00a0$n';
}

/// Lo escrito a medias, con sus separadores: `1250000` → `1.250.000`, `12500,5` → `12.500,5`.
/// [crudo] solo lleva cifras y, si la moneda tiene centavos, una coma como marca decimal.
String entradaConSeparadores(String crudo) {
  final _Convencion c = _convencion;
  final List<String> p = crudo.split(',');
  final String entero = p.first.replaceFirst(RegExp(r'^0+(?=\d)'), '');
  final String e = _agrupar(entero.isEmpty && p.length > 1 ? '0' : entero, c.miles);
  return p.length > 1 ? '$e${c.coma}${p[1]}' : e;
}

/// Un monto como se escribe en un campo: `125000000` → `1250000`; `4550` → `45,5`.
String crudoDe(int minor) {
  final int a = minor.abs(), r = a % 100;
  if (r == 0) return '${a ~/ 100}';
  return '${a ~/ 100},${r.toString().padLeft(2, '0').replaceFirst(RegExp(r'0$'), '')}';
}

/// Dónde empieza la parte decimal, o -1. Con punto y coma a la vez manda el último; con uno
/// solo es decimal si aparece una vez y le siguen una o dos cifras.
int _posicionDecimal(String t) {
  final int p = t.lastIndexOf('.'), c = t.lastIndexOf(',');
  if (p >= 0 && c >= 0) return p > c ? p : c;
  final int i = p > c ? p : c;
  if (i < 0) return -1;
  return t.split(t[i]).length == 2 && t.length - i - 1 <= 2 ? i : -1;
}

/// Lo que la persona escribe → centésimas: `1.250.000`, `1,250,000.50` o `45,5`.
int? aMinor(String texto) {
  final String t = texto.replaceAll(RegExp(r'[^\d.,-]'), '');
  final bool negativo = t.startsWith('-');
  final String limpio = t.replaceAll('-', '');
  if (!limpio.contains(RegExp(r'\d'))) return null;
  final int i = _posicionDecimal(limpio);
  String soloCifras(String x) => x.replaceAll(RegExp(r'\D'), '');
  final String entero = soloCifras(i < 0 ? limpio : limpio.substring(0, i));
  final String dec = i < 0 ? '' : soloCifras(limpio.substring(i + 1));
  if (entero.length > 13) return null;
  final int centavos = int.parse(dec.padRight(3, '0').substring(0, 3));
  final int v = (entero.isEmpty ? 0 : int.parse(entero)) * 100 + (centavos + 5) ~/ 10;
  return negativo ? -v : v;
}

/// Una cifra ya escrita con su signo: `18,5 %` en español; `18.5%` en inglés y portugués.
String enPorciento(Object cifra, [String? idioma]) =>
    '$cifra${(idioma ?? Intl.defaultLocale ?? 'es').startsWith('es') ? '\u00a0' : ''}%';

/// `1850` puntos básicos → `18,5 %`.
String porcentaje(num bp, {int maximo = 2}) {
  String t = (bp / 100).toStringAsFixed(maximo);
  if (t.contains('.')) t = t.replaceFirst(RegExp(r'\.?0+$'), '');
  return enPorciento(t.replaceFirst('.', _convencion.coma));
}

/// `18,5` → `1850` puntos básicos.
int? aBp(String texto) {
  final double? v = double.tryParse(texto.trim().replaceAll(',', '.').replaceAll('%', ''));
  return v == null || !v.isFinite || v < 0 ? null : (v * 100).round();
}

// --- Decimal fijo de ocho cifras (`*_e8`, ADR-012) --------------------------------

const int escalaE8 = 100000000;
final BigInt _maximoE8 = BigInt.from(1000000000) * BigInt.from(escalaE8);

/// Texto decimal no negativo → entero × 10^8. `null` si no es un número o es enorme.
int? aE8(String texto) {
  final RegExpMatch? m = RegExp(r'^(\d*)(?:\.(\d*))?(?:[eE]([+-]?\d{1,3}))?$')
      .firstMatch(texto.trim().replaceAll(',', '.'));
  if (m == null) return null;
  final String entero = m[1] ?? '', fraccion = m[2] ?? '';
  if (entero.isEmpty && fraccion.isEmpty || entero.length + fraccion.length > 40) return null;
  final BigInt cifras = BigInt.parse('$entero$fraccion');
  final int corrimiento = 8 + int.parse(m[3] ?? '0') - fraccion.length;
  if (corrimiento > 40) return cifras == BigInt.zero ? 0 : null;
  final BigInt diez = BigInt.from(10);
  final BigInt v = corrimiento >= 0
      ? cifras * diez.pow(corrimiento)
      : redondearGrande(cifras, diez.pow(-corrimiento));
  return v <= _maximoE8 ? v.toInt() : null;
}

/// Entero × 10^8 → texto decimal sin ceros sobrantes.
String textoE8(int valor) {
  final int a = valor.abs();
  final String f = (a % escalaE8).toString().padLeft(8, '0').replaceFirst(RegExp(r'0+$'), '');
  return '${valor < 0 ? '-' : ''}${a ~/ escalaE8}${f.isEmpty ? '' : '.$f'}';
}

/// Texto decimal como se escribe donde vive la persona: `12500000.5` → `12.500.000,5`.
String unidades(int e8) {
  final List<String> p = textoE8(e8.abs()).split('.');
  final _Convencion c = _convencion;
  return '${e8 < 0 ? '-' : ''}${_agrupar(p.first, c.miles)}${p.length > 1 ? '${c.coma}${p[1]}' : ''}';
}

/// Un precio por unidad. Desde una unidad se redondea como dinero; por debajo se enseñan sus
/// cifras, que en una criptomoneda son todo el precio.
String precioUnitario(int? e8, String moneda) {
  if (e8 == null) return '—';
  if (e8 >= escalaE8 || e8 == 0) return dinero(e8AMinor(e8), moneda);
  return _convencion.detras
      ? '${unidades(e8)}\u00a0${simbolo(moneda)}'
      : '${simbolo(moneda)}\u00a0${unidades(e8)}';
}

/// Cantidad × precio, los dos en `*_e8`, → centésimas.
int productoE8AMinor(int cantidad, int precio) =>
    redondear(BigInt.from(cantidad) * BigInt.from(precio), BigInt.from(100000000000000));

int e8AMinor(int e8) => redondear(BigInt.from(e8), BigInt.from(1000000));

/// `n / d` con redondeo a la mitad, lejos del cero.
BigInt redondearGrande(BigInt n, BigInt d) {
  if (d == BigInt.zero) return BigInt.zero;
  final BigInt mitad = d.abs() ~/ BigInt.two;
  final bool positivo = n.isNegative == d.isNegative;
  return (positivo ? n + mitad * BigInt.from(d.sign) : n - mitad * BigInt.from(d.sign)) ~/ d;
}

/// Como [redondearGrande], saturado a 64 bits.
int redondear(BigInt n, BigInt d) => redondearGrande(n, d).toInt();

/// `valor × bp / 10 000`, truncado y sin desbordar.
int parteBp(int valor, int bp) =>
    (BigInt.from(valor) * BigInt.from(bp) ~/ BigInt.from(10000)).toInt();
