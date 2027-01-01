import 'dart:convert';
import 'dart:typed_data';

import '../dominio/dinero.dart';
import '../dominio/fechas.dart';
import 'pdf.dart';

/// Lee extractos de banco (CSV, OFX y PDF) con las mismas reglas que el escritorio: un
/// movimiento importado aquí y allá tiene que dar la misma huella.
class FilaCruda {
  const FilaCruda(this.fecha, this.descripcion, this.monto, [this.externo]);

  final DateTime fecha;
  final String descripcion;

  /// Con signo: negativo es un gasto.
  final int monto;
  final String? externo;
}

/// Lo que se sabe de la cuenta y ayuda a leer su extracto.
class ContextoExtracto {
  const ContextoExtracto({this.mesPrimero = false, this.tarjeta = false});

  /// La persona vive donde el mes va delante.
  final bool mesPrimero;

  /// En una tarjeta, lo que sale sin signo son compras y los pagos van en negativo.
  final bool tarjeta;
}

typedef Leido = ({String formato, List<FilaCruda> filas, int ignoradas});

/// Reconoce el formato por el contenido y lo lee.
Leido leerExtracto(Uint8List bytes, String nombre, ContextoExtracto contexto, {String? clave}) {
  if (_esPdf(bytes)) {
    return (
      formato: 'pdf',
      filas: leerLineas(textoDePdf(bytes, clave: clave), contexto),
      ignoradas: 0,
    );
  }
  final String texto = comoTexto(bytes), n = nombre.toLowerCase();
  if (n.endsWith('.ofx') || n.endsWith('.qfx') || texto.toUpperCase().contains('<OFX>')) {
    final (List<FilaCruda> filas, int malas) = leerOfx(texto);
    return (formato: 'ofx', filas: filas, ignoradas: malas);
  }
  final (List<FilaCruda> filas, int malas) = leerCsv(texto, contexto);
  return (formato: 'csv', filas: filas, ignoradas: malas);
}

bool _esPdf(Uint8List b) =>
    latin1.decode(Uint8List.sublistView(b, 0, b.length.clamp(0, 1024))).contains('%PDF');

/// El texto de un archivo: de un PDF sin clave, o el archivo entero.
String textoDeArchivo(Uint8List bytes) => _esPdf(bytes) ? textoDePdf(bytes) : comoTexto(bytes);

/// El texto de un archivo de banco: UTF-8, UTF-16 con marca o el Latin-1 de siempre.
String comoTexto(Uint8List b) {
  if (b.length >= 2 && (b[0] == 0xFF && b[1] == 0xFE || b[0] == 0xFE && b[1] == 0xFF)) {
    final int alto = b[0] == 0xFE ? 0 : 1;
    return String.fromCharCodes(<int>[
      for (int i = 2; i + 1 < b.length; i += 2) b[i + alto] << 8 | b[i + 1 - alto],
    ]);
  }
  try {
    return utf8.decode(b);
  } on FormatException {
    return latin1.decode(b);
  }
}

// --- Números y fechas -----------------------------------------------------------

final RegExp _noDigito = RegExp(r'\D');
final RegExp _espacios = RegExp(r'\s+');
final RegExp _letra = RegExp(r'\p{L}', unicode: true);
final RegExp _letraONumero = RegExp(r'[\p{L}\p{N}]', unicode: true);
final RegExp _separaPalabras = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

List<String> _palabras(String s) => s.split(_espacios).where((String p) => p.isNotEmpty).toList();

int? _numero(String? s) => s == null || !RegExp(r'^\d{1,9}$').hasMatch(s) ? null : int.parse(s);

/// Lee un monto escrito a mano o por un banco: `1.234.567,89`, `1,234,567.89`, `-$ 12.000`,
/// `(500.00)`, `12.000-`. Devuelve unidades menores con signo.
int? leerMonto(String texto) {
  final String t = texto.trim();
  final int a = t.indexOf(RegExp(r'\d')), z = t.lastIndexOf(RegExp(r'\d'));
  if (a < 0) return null;
  // Una fecha o una hora no son un monto: `01/12/2026` se leería como 1.122.026.
  if (t.substring(a, z + 1).contains(RegExp('[/:-]'))) return null;
  // El signo puede ir en cualquier lado: `-$ 12`, `US$ -12`, `12-`, `(12)`, `12 DB`.
  final String mayus = t.toUpperCase();
  final bool negativo =
      t.contains(RegExp('[-\u2212\u2013]')) ||
      (t.startsWith('(') && t.endsWith(')')) ||
      mayus.endsWith('DB') ||
      mayus.endsWith('DR');
  final String limpio = t.replaceAll(RegExp('[^0-9.,]'), '');
  final int punto = limpio.lastIndexOf('.'), coma = limpio.lastIndexOf(',');
  int decimal = -1;
  if (punto >= 0 && coma >= 0) {
    decimal = punto > coma ? punto : coma;
  } else if (punto >= 0 || coma >= 0) {
    // Un solo separador es de miles si deja tres cifras detrás y tres o menos delante:
    // `1.250` son mil doscientos cincuenta y `1250.500`, no.
    final int i = punto >= 0 ? punto : coma;
    final bool unico = limpio.indexOf(limpio[i]) == i;
    if (unico && (limpio.length - i - 1 != 3 || i > 3 || i == 0)) decimal = i;
  }
  final String entero = (decimal < 0 ? limpio : limpio.substring(0, decimal)).replaceAll(
    _noDigito,
    '',
  );
  final String resto = decimal < 0 ? '' : limpio.substring(decimal + 1).replaceAll(_noDigito, '');
  final String frac = '${resto}00'.substring(0, 2);
  final int? n = int.tryParse('${entero.isEmpty ? '0' : entero}$frac');
  return n == null || n > montoMaximo ? null : (negativo ? -n : n);
}

const List<List<String>> _meses = <List<String>>[
  <String>['enero', 'january', 'janeiro'],
  <String>['febrero', 'february', 'fevereiro'],
  <String>['marzo', 'march', 'março'],
  <String>['abril', 'april', 'abril'],
  <String>['mayo', 'may', 'maio'],
  <String>['junio', 'june', 'junho'],
  <String>['julio', 'july', 'julho'],
  <String>['agosto', 'august', 'agosto'],
  <String>['septiembre', 'september', 'setembro'],
  <String>['octubre', 'october', 'outubro'],
  <String>['noviembre', 'november', 'novembro'],
  <String>['diciembre', 'december', 'dezembro'],
];

/// El mes que nombra una palabra, entera o abreviada (`dic`, `sept.`, `março`). Exacta:
/// «MARKET» no es marzo.
int? _mesDe(String palabra) {
  final String p = palabra.replaceFirst(RegExp(r'\.+$'), '').toLowerCase();
  if (p.length < 3) return null;
  final int i = _meses.indexWhere(
    (List<String> v) => v.any(
      (String n) => n == p || (p.length <= 4 && n.startsWith(p)) || (p == 'marco' && n == 'março'),
    ),
  );
  return i < 0 ? null : i + 1;
}

DateTime? _dia(int? a, int? m, int? d) {
  if (a == null || m == null || d == null || a < 1900 || a >= 2200) return null;
  final DateTime f = DateTime(a, m, d);
  return f.month == m && f.day == d ? f : null;
}

/// Lee una fecha: `2026-12-01`, `01/12/2026`, `01-12-26`, `20261201`, `1 dic 2026`,
/// `01-DIC-2026`. Día antes que mes salvo en el formato ISO o con [mesPrimero].
DateTime? leerFecha(String texto, {bool mesPrimero = false}) {
  String t = texto.trim().toLowerCase();
  final String cabeza = t.split(RegExp('[t ]')).first;
  if (cabeza.length >= 6 && RegExp(r'^[\d\-/.]+$').hasMatch(cabeza)) t = cabeza;
  if (RegExp(r'^\d{8}').hasMatch(t)) {
    return _dia(
      int.parse(t.substring(0, 4)),
      int.parse(t.substring(4, 6)),
      int.parse(t.substring(6, 8)),
    );
  }
  final List<String> v = t
      .split(RegExp(r'[-/.,\s]+'))
      .where((String p) => p.isNotEmpty && p != 'de' && p != 'del')
      .toList();
  if (v.length < 3) return null;
  int? mes(String p) => _numero(p) ?? _mesDe(p);
  if (v[0].length == 4 && _numero(v[0]) != null) {
    return _dia(_numero(v[0]), mes(v[1]), _numero(v[2]));
  }
  if (v[2].length != 2 && v[2].length != 4) return null;
  int? ano = _numero(v[2]);
  if (ano != null && ano < 100) ano += 2000;
  // `Dec 25, 2026` nombra el mes: no hay duda del orden.
  return mesPrimero || _mesDe(v[0]) != null
      ? _dia(ano, mes(v[0]), _numero(v[1]))
      : _dia(ano, mes(v[1]), _numero(v[0]));
}

/// Si las fechas de un extracto van con el mes delante. Lo dice la primera que solo puede
/// leerse de una forma (`12/25/2026`); si todas valen de las dos, manda [porDefecto].
bool _mesDelante(Iterable<String> fechas, bool porDefecto) {
  for (final String f in fechas) {
    final List<String> v = f.trim().split(RegExp('[/. -]'));
    if (v.length < 2 || v[0].length > 2 || v[1].length > 2) continue;
    final int? a = _numero(v[0]), b = _numero(v[1]);
    if (a == null || b == null) continue;
    if (a > 12 && b <= 12) return false;
    if (b > 12 && a <= 12) return true;
  }
  return porDefecto;
}

String normalizar(String s) => _palabras(s).join(' ').toLowerCase();

// --- El signo -------------------------------------------------------------------

/// Una fila antes de decidir si entró o salió dinero.
class _SinSigno {
  const _SinSigno(this.fecha, this.descripcion, this.monto, this.seguro, this.saldo);

  final DateTime fecha;
  final String descripcion;

  /// Con el signo del archivo, si lo trae.
  final int monto;

  /// El archivo dice de qué lado va (un signo, su columna o su tipo).
  final bool seguro;
  final int? saldo;
}

/// Decide el signo de cada fila. Por orden: lo que dice el archivo; el saldo que deja (si
/// subió justo ese monto, entró dinero); en una tarjeta, al revés que en una cuenta; y por
/// último lo que dice el texto. Con [positivoEntra], un monto sin signo es dinero que entró:
/// así son los CSV y no los PDF, donde la falta de signo no dice nada.
List<FilaCruda> _conSigno(
  List<_SinSigno> filas,
  ContextoExtracto contexto, {
  int? saldoInicial,
  required bool positivoEntra,
}) {
  int? porSaldo(int i, int m) {
    final int? suyo = filas[i].saldo;
    if (suyo == null) return null;
    // De arriba abajo, el saldo anterior es el de la fila previa; si el extracto empieza
    // por lo más reciente, el de la siguiente.
    for (final int? anterior in <int?>[
      if (i == 0) saldoInicial else filas[i - 1].saldo,
      if (i + 1 < filas.length) filas[i + 1].saldo,
    ]) {
      if (anterior == null) continue;
      if (anterior + m == suyo) return m;
      if (anterior - m == suyo) return -m;
    }
    return null;
  }

  // Las compras son mayoría en una tarjeta. Si la mayoría va sin signo, el signo menos
  // marca los pagos y hay que darle la vuelta a todo.
  final int negativas = filas.where((_SinSigno f) => f.monto < 0).length;
  final bool alReves = contexto.tarjeta && negativas * 2 < filas.length;
  return <FilaCruda>[
    for (final (int i, _SinSigno f) in filas.indexed)
      FilaCruda(
        f.fecha,
        f.descripcion,
        f.seguro
            ? f.monto
            : porSaldo(i, f.monto.abs()) ??
                  (alReves
                      ? (negativas == 0 && _entraSegun(f.descripcion, contexto)
                            ? f.monto
                            : -f.monto)
                      : f.monto < 0 ||
                            positivoEntra ||
                            contexto.tarjeta ||
                            _entraSegun(f.descripcion, contexto)
                      ? f.monto
                      : -f.monto),
      ),
  ];
}

const List<String> _palabrasDeIngreso = <String>[
  'abono', 'consignacion', 'consignación', 'deposito', 'depósito', 'nomina', 'nómina', //
  'pago recibido', 'transferencia recibida', 'intereses', 'credit', 'deposit', 'payroll', //
  'rendimiento', 'reintegro', 'devolucion', 'devolución', 'refund', //
];

/// Si el texto de un movimiento dice que entró dinero.
bool _entraSegun(String descripcion, ContextoExtracto contexto) {
  final String d = descripcion.toLowerCase();
  return _palabrasDeIngreso.any(d.contains) ||
      (contexto.tarjeta && (d.startsWith('pago') || d.contains('payment')));
}

// --- CSV ------------------------------------------------------------------------

List<String> _separar(String linea, String sep) {
  final List<String> v = <String>[];
  final StringBuffer actual = StringBuffer();
  bool comillas = false;
  for (int i = 0; i < linea.length; i++) {
    final String c = linea[i];
    if (c == '"') {
      if (comillas && i + 1 < linea.length && linea[i + 1] == '"') {
        actual.write('"');
        i++;
      } else {
        comillas = !comillas;
      }
    } else if (c == sep && !comillas) {
      v.add(actual.toString().trim());
      actual.clear();
    } else {
      actual.write(c);
    }
  }
  v.add(actual.toString().trim());
  return v;
}

/// Las líneas de un CSV, sin partir los campos entre comillas que ocupan varias.
List<String> _lineasCsv(String texto) {
  final List<String> v = <String>[];
  bool abierta = false;
  for (final String l in const LineSplitter().convert(texto)) {
    // Unas comillas que nunca se cierran no se tragan el resto del archivo.
    if (abierta && v.last.length < 4000) {
      v.last = '${v.last} $l';
    } else if (l.trim().isEmpty) {
      continue;
    } else {
      v.add(l);
    }
    abierta = '"'.allMatches(v.last).length.isOdd;
  }
  return v;
}

const Map<String, String> _sinTilde = <String, String>{
  'á': 'a', 'à': 'a', 'ã': 'a', 'â': 'a', 'é': 'e', 'ê': 'e', 'í': 'i', 'ó': 'o', 'õ': 'o', //
  'ô': 'o', 'ú': 'u', 'ü': 'u', 'ç': 'c', //
};

String _llano(String s) =>
    normalizar(s).replaceAllMapped(RegExp('[áàãâéêíóõôúüç]'), (Match m) => _sinTilde[m[0]]!);

/// La columna que se llama como uno de [nombres]; si no hay, la primera que empieza así.
/// Las de [excepto] no cuentan: «Monto débito» no es la columna del monto.
int? _columna(List<String> cab, List<String> nombres, [List<String> excepto = const <String>[]]) {
  bool vale(String c) => !excepto.any(c.contains);
  for (final bool Function(String) prueba in <bool Function(String)>[
    nombres.contains,
    (String c) => nombres.any(c.startsWith),
    (String c) => c.split(_separaPalabras).any(nombres.contains),
  ]) {
    final int i = cab.indexWhere((String c) => vale(c) && prueba(c));
    if (i >= 0) return i;
  }
  return null;
}

const List<String> _debito = <String>[
  'debito', 'debitos', 'debit', 'cargo', 'cargos', 'retiro', 'retiros', 'salida', 'egreso', //
];
const List<String> _credito = <String>[
  'credito', 'creditos', 'credit', 'abono', 'abonos', 'deposito', 'depositos', 'entrada', //
  'ingreso', 'deposit', //
];
const List<String> _fecha = <String>['fecha', 'date', 'data', 'fec'];

/// Qué hay en cada columna de un CSV.
class _Columnas {
  const _Columnas({
    required this.fecha,
    this.descripcion,
    this.monto,
    this.debito,
    this.credito,
    this.saldo,
    this.tipo,
  });

  final int fecha;
  final int? descripcion;
  final int? monto;
  final int? debito;
  final int? credito;
  final int? saldo;
  final int? tipo;

  /// Por los nombres de la cabecera. `null` si no nombra una fecha y un monto.
  static _Columnas? deCabecera(List<String> crudas) {
    final List<String> cab = crudas.map(_llano).toList();
    final int? fecha = _columna(cab, _fecha);
    if (fecha == null) return null;
    final int? monto = _columna(
      cab,
      const <String>['valor', 'monto', 'amount', 'importe', 'value', 'cantidad', 'total'],
      const <String>[
        ..._fecha, ..._debito, ..._credito, //
        'saldo', 'balance', 'tipo', 'type', 'moneda', 'currency', //
      ],
    );
    const List<String> noSaldo = <String>[..._fecha, 'saldo', 'balance', 'tipo', 'type'];
    int? debito = _columna(cab, _debito, noSaldo), credito = _columna(cab, _credito, noSaldo);
    final int? saldo = _columna(cab, const <String>['saldo', 'balance'], _fecha);
    int? tipo = _columna(cab, const <String>[
      'tipo', 'type', 'naturaleza', 'd/c', 'dc', 'signo', 'operacion', //
    ], _fecha);
    if (monto == null && debito == null && credito == null) return null;
    // «Débito/Crédito» en una sola columna dice de qué lado va el monto.
    if (debito != null && debito == credito) {
      tipo ??= debito;
      debito = credito = null;
    }
    final int? descripcion = _columna(cab, const <String>[
      'descripcion', 'description', 'concepto', 'detalle', 'detalles', 'details', 'descricao', //
      'historico', 'lancamento', 'glosa', 'movimiento', 'transaccion', 'comercio', //
      'establecimiento', 'merchant', 'payee', 'name', 'nombre', 'memo', 'narrative', //
      'referencia', 'reference', //
    ], _fecha);
    return _Columnas(
      fecha: fecha,
      monto: monto,
      debito: debito,
      credito: credito,
      saldo: saldo,
      tipo: tipo,
      descripcion: <int?>[fecha, monto, debito, credito, saldo].contains(descripcion)
          ? null
          : descripcion,
    );
  }

  /// Sin cabecera: por lo que contienen las filas.
  static _Columnas? deContenido(List<List<String>> filas, bool mesPrimero) {
    final List<List<String>> muestra = filas.take(50).toList();
    if (muestra.isEmpty) return null;
    final int ancho = muestra.fold(0, (int a, List<String> f) => f.length > a ? f.length : a);
    int cuantas(int i, bool Function(String) f) =>
        muestra.where((List<String> c) => i < c.length && f(c[i])).length;
    bool esFecha(String x) =>
        leerFecha(x, mesPrimero: mesPrimero) != null ||
        leerFecha(x, mesPrimero: !mesPrimero) != null;
    final int mitad = muestra.length ~/ 2 + 1;
    final List<int> todas = <int>[for (int i = 0; i < ancho; i++) i];
    final int? fecha = todas.where((int i) => cuantas(i, esFecha) >= mitad).firstOrNull;
    if (fecha == null) return null;
    final List<int> deNumeros = todas
        .where(
          (int i) =>
              i != fecha &&
              cuantas(
                    i,
                    (String x) => !esFecha(x) && !x.contains(_letra) && leerMonto(x) != null,
                  ) >=
                  mitad,
        )
        .toList();
    // Un número de referencia también son cifras; un monto lleva signo o decimales.
    List<int> montos = deNumeros
        .where((int i) => cuantas(i, (String x) => x.contains(RegExp('[.,-]'))) >= mitad)
        .toList();
    if (montos.isEmpty) montos = deNumeros;
    if (montos.isEmpty) return null;
    int? descripcion;
    int mayor = -1;
    for (final int i in todas) {
      if (cuantas(i, (String x) => x.contains(_letra)) < mitad) continue;
      final int largo = muestra.fold(
        0,
        (int s, List<String> c) => s + (i < c.length ? c[i].length : 0),
      );
      if (largo >= mayor) {
        descripcion = i;
        mayor = largo;
      }
    }
    return _Columnas(
      fecha: fecha,
      descripcion: descripcion,
      monto: montos.first,
      saldo: montos.elementAtOrNull(1),
    );
  }
}

/// Lo que dice una columna de tipo: `true` si entró dinero.
bool? _lado(String tipo) {
  final String t = _llano(tipo);
  if (const <String>['d', 'db', 'dr', '-'].contains(t) ||
      const <String>[
        'deb', 'carg', 'retir', 'compra', 'egres', 'gast', 'sali', 'expen', 'purch', 'withd', //
      ].any(t.startsWith)) {
    return false;
  }
  if (const <String>['c', 'cr', '+'].contains(t) ||
      const <String>[
        'cred', 'abon', 'depos', 'ingres', 'entr', 'incom', 'refund', 'consig', //
      ].any(t.startsWith)) {
    return true;
  }
  return null;
}

/// Lee un CSV de banco, con cabecera o sin ella. Devuelve también cuántas filas no entendió.
(List<FilaCruda>, int) leerCsv(String texto, ContextoExtracto contexto) {
  final List<String> lineas = _lineasCsv(texto.replaceFirst('\ufeff', ''));
  String sepDe(String l) {
    String mejor = '|';
    int n = -1;
    for (final String s in const <String>[';', ',', '\t', '|']) {
      final int k = s.allMatches(l).length;
      if (k >= n) {
        mejor = s;
        n = k;
      }
    }
    return mejor;
  }

  // La cabecera es la primera línea que nombra una fecha y un monto: antes puede haber
  // datos del titular («Fecha de corte; 15/12/2026»).
  int desde = 0;
  String sep = lineas.isEmpty ? ',' : sepDe(lineas.last);
  _Columnas? c;
  for (final (int i, String l) in lineas.indexed) {
    final String s = sepDe(l);
    c = _Columnas.deCabecera(_separar(l, s));
    if (c != null) {
      desde = i + 1;
      sep = s;
      break;
    }
  }
  final List<List<String>> filas = <List<String>>[
    for (final String l in lineas.skip(desde)) _separar(l, sep),
  ];
  c ??= _Columnas.deContenido(filas, contexto.mesPrimero);
  if (c == null) return (const <FilaCruda>[], filas.length);
  String campo(List<String> f, int? i) => i == null || i >= f.length ? '' : f[i];
  final _Columnas k = c;
  final bool mesDelante = _mesDelante(
    filas.map((List<String> f) => campo(f, k.fecha)),
    contexto.mesPrimero,
  );
  final List<_SinSigno> v = <_SinSigno>[];
  int malas = 0;
  for (final List<String> f in filas) {
    final DateTime? fecha = leerFecha(campo(f, k.fecha), mesPrimero: mesDelante);
    int? monto;
    bool? entro;
    for (final (int? i, bool? lado) in <(int?, bool?)>[
      (k.monto, null),
      (k.debito, false),
      (k.credito, true),
    ]) {
      final int? m = leerMonto(campo(f, i));
      if (m == null || m == 0) continue;
      monto = m;
      entro = lado;
      break;
    }
    if (fecha == null || monto == null) {
      malas++;
      continue;
    }
    entro ??= _lado(campo(f, k.tipo));
    v.add(
      _SinSigno(
        fecha,
        campo(f, k.descripcion),
        entro == null ? monto : (entro ? monto.abs() : -monto.abs()),
        entro != null,
        leerMonto(campo(f, k.saldo)),
      ),
    );
  }
  return (_conSigno(v, contexto, positivoEntra: true), malas);
}

// --- OFX ------------------------------------------------------------------------

String? _etiqueta(String bloque, String nombre) =>
    RegExp('<$nombre>([^<\\n\\r]*)', caseSensitive: false).firstMatch(bloque)?.group(1)?.trim();

/// `&amp;` y compañía, tal como los escribe un OFX.
String _sinEntidades(String s) => s
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&quot;', '"')
    .replaceAll('&apos;', "'")
    .replaceAll('&#39;', "'")
    .replaceAll('&nbsp;', ' ')
    .replaceAll('&amp;', '&');

/// Lee los movimientos `STMTTRN` de un OFX (SGML o XML).
(List<FilaCruda>, int) leerOfx(String texto) {
  final List<FilaCruda> v = <FilaCruda>[];
  int malas = 0;
  for (final String trozo in texto.split(RegExp('<STMTTRN>', caseSensitive: false)).skip(1)) {
    final String b = trozo.split(RegExp('</STMTTRN>', caseSensitive: false)).first;
    final DateTime? fecha = leerFecha(_etiqueta(b, 'DTPOSTED') ?? '');
    final String crudo = _etiqueta(b, 'TRNAMT') ?? '';
    // OFX usa siempre punto decimal.
    final double? x = double.tryParse(crudo.replaceAll(',', '.'));
    final int? monto = x != null && x.isFinite ? (x * 100).round() : leerMonto(crudo);
    final String nombre = _etiqueta(b, 'NAME') ?? '', memo = _etiqueta(b, 'MEMO') ?? '';
    final String desc = memo.isEmpty || memo == nombre
        ? nombre
        : nombre.isEmpty
        ? memo
        : '$nombre · $memo';
    if (fecha == null || monto == null || monto == 0 || monto.abs() > montoMaximo) {
      malas++;
      continue;
    }
    // En mayúsculas, como lo guarda el escritorio: de él sale la huella.
    final String? id = _etiqueta(
      b,
      'FITID',
    )?.replaceAllMapped(RegExp('[a-z]+'), (Match m) => m[0]!.toUpperCase());
    v.add(FilaCruda(fecha, _sinEntidades(desc), monto, id));
  }
  return (v, malas);
}

// --- Líneas de un PDF -------------------------------------------------------------

/// Una fecha completa al principio de [v], en una palabra (`03/12/2026`) o en varias (`3 de
/// diciembre de 2026`). Con varias tiene que nombrar el mes, y el año corto se devuelve
/// marcado: «03 DIC 10 CUOTAS» no es de 2010.
(DateTime, int, bool)? _fechaCompleta(List<String> v, bool mesDelante) {
  for (int n = 1; n <= 5 && n <= v.length; n++) {
    final List<String> trozo = v.sublist(0, n);
    if (n > 1 && !trozo.any((String p) => _mesDe(p) != null)) continue;
    final DateTime? f = leerFecha(trozo.join(' '), mesPrimero: mesDelante);
    if (f == null) continue;
    final bool corto = n > 1 && !trozo.any((String p) => RegExp(r'^20\d\d,*$').hasMatch(p));
    return (f, n, corto);
  }
  return null;
}

/// La fecha con la que empieza una línea y cuántas palabras ocupa. Sin año (`03 DIC`,
/// `03/12`), el del extracto: el último en que ese día no queda después de [corte].
(DateTime, int)? _fechaInicial(List<String> v, bool mesDelante, DateTime corte) {
  if (v.isEmpty) return null;
  final (DateTime, int, bool)? completa = _fechaCompleta(v, mesDelante);
  if (completa != null) {
    final (DateTime f, int n, bool corto) = completa;
    if (!corto || (f.year - corte.year).abs() <= 1) return (f, n);
  }
  (int, int)? diaMes(String a, String b) {
    int? dia(String x) => x.length <= 2 ? _numero(x) : null;
    final int? ma = _mesDe(a), mb = _mesDe(b);
    final int? d = ma == null && mb != null
        ? dia(a)
        : ma != null && mb == null
        ? dia(b.replaceFirst(RegExp(r',+$'), ''))
        : null;
    return d == null ? null : (d, ma ?? mb!);
  }

  (int, int)? dm = v.length > 1 ? diaMes(v[0], v[1]) : null;
  final int usadas = dm == null ? 1 : 2;
  if (dm == null) {
    final int i = v[0].indexOf(RegExp('[/-]'));
    if (i < 0) return null;
    final String a = v[0].substring(0, i), b = v[0].substring(i + 1);
    dm = diaMes(a, b);
    if (dm == null) {
      final int? x = a.length == 2 ? _numero(a) : null, y = b.length == 2 ? _numero(b) : null;
      if (x == null || y == null) return null;
      dm = mesDelante ? (y, x) : (x, y);
    }
  }
  final (int dia, int mes) = dm;
  final DateTime limite = masDias(corte, 5);
  for (int n = 0; n < 5; n++) {
    final DateTime? f = _dia(limite.year - n, mes, dia);
    if (f != null && !f.isAfter(limite)) return (f, usadas);
  }
  return null;
}

const Set<String> _monedas = <String>{
  r'$', r'US$', r'R$', 'S/', '€', 'COP', 'USD', 'EUR', 'MXN', 'BRL', //
};

/// Los montos con los que acaba una línea, de izquierda a derecha, y cuántas palabras quedan
/// antes. Cada uno dice si trae una marca que no admite duda (`CR`, `DB`, `+`).
(List<(int, bool)>, int) _montosFinales(List<String> v) {
  final List<(int, bool)> montos = <(int, bool)>[];
  int fin = v.length;
  // `CR`, `DB` o un signo suelto detrás de un monto son suyos; delante, del siguiente.
  bool? detras;
  while (fin > 0) {
    final String p = v[fin - 1], mayus = p.toUpperCase();
    if (_monedas.contains(mayus)) {
      // Solo es la moneda.
    } else if (mayus == 'CR' || mayus == 'C') {
      detras = true;
    } else if (mayus == 'DB' || mayus == 'DR' || mayus == 'D') {
      detras = false;
    } else if (p == '+' || p == '-' || p == '\u2212') {
      if (detras == null && montos.isNotEmpty) {
        final (int m, bool seguro) = montos.last;
        montos.last = p == '+' ? (m.abs(), true) : (-m.abs(), seguro);
      } else {
        detras = p == '+';
      }
    } else {
      final bool cifra =
          p.contains(RegExp(r'\d')) &&
          !p.contains('%') &&
          (p.contains(RegExp('[.,]')) || (p == '0' && montos.isNotEmpty));
      final int? m = cifra ? leerMonto(p) : null;
      if (m == null) {
        // «VITAMINA C 45.000»: esa letra era parte del texto.
        if (detras != null && montos.isNotEmpty) fin++;
        break;
      }
      final bool? entro =
          detras ??
          (mayus.endsWith('CR')
              ? true
              : mayus.endsWith('DB') || mayus.endsWith('DR')
              ? false
              : null);
      detras = null;
      montos.add(entro == null ? (m, p.startsWith('+')) : (entro ? m.abs() : -m.abs(), true));
    }
    fin--;
  }
  return (montos.reversed.toList(), fin);
}

/// Lee movimientos de las líneas de texto de un extracto: una fecha al principio y uno o
/// varios montos al final (valor; valor y saldo; débito, crédito y saldo).
List<FilaCruda> leerLineas(String texto, ContextoExtracto contexto) {
  final List<List<String>> lineas = const LineSplitter().convert(texto).map(_palabras).toList();
  final bool mesDelante = _mesDelante(
    lineas.where((List<String> l) => l.isNotEmpty).map((List<String> l) => l.first),
    contexto.mesPrimero,
  );
  // Hasta cuándo llega el extracto: la fecha completa más tardía que nombra.
  final DateTime tope = masDias(hoy(), 60);
  DateTime? ultima;
  for (final List<String> l in lineas) {
    for (int i = 0; i < l.length; i++) {
      final (DateTime, int, bool)? c = _fechaCompleta(
        l.sublist(i, (i + 5).clamp(0, l.length)),
        mesDelante,
      );
      if (c == null || c.$3 || c.$1.isAfter(tope)) continue;
      if (ultima == null || c.$1.isAfter(ultima)) ultima = c.$1;
    }
  }
  final DateTime corte = ultima ?? hoy();
  int? saldoInicial;
  final List<_SinSigno> v = <_SinSigno>[];
  for (final List<String> l in lineas) {
    final (List<(int, bool)> montos, int fin) = _montosFinales(l);
    if (montos.isEmpty) continue;
    final String minus = l.take(fin).join(' ').toLowerCase();
    if (const <String>[
      'saldo anterior', 'saldo inicial', 'previous balance', 'opening balance', //
      'beginning balance', //
    ].any(minus.contains)) {
      if (v.isEmpty) saldoInicial = montos.last.$1;
      continue;
    }
    final (DateTime, int)? inicial = _fechaInicial(l, mesDelante, corte);
    if (inicial == null) continue;
    int usadas = inicial.$2;
    // Muchos extractos ponen dos fechas: la de la operación y la de su registro.
    if (usadas <= fin) {
      usadas += _fechaInicial(l.sublist(usadas, fin), mesDelante, corte)?.$2 ?? 0;
    }
    if (usadas >= fin) continue;
    final List<(int, bool)> cola = montos.sublist((montos.length - 3).clamp(0, montos.length));
    final ((int, bool) valor, int? saldo) = switch (cola) {
      [final (int, bool) uno] => (uno, null),
      // Débito, crédito y saldo: una de las dos primeras va en cero.
      [(final int d, _), (0, _), (final int s, _)] when d != 0 => ((-d.abs(), true), s),
      [(0, _), (final int c, _), (final int s, _)] when c != 0 => ((c.abs(), true), s),
      [(0, _), (final int c, _)] => ((c.abs(), true), null),
      _ => (cola[cola.length - 2], cola.last.$1),
    };
    if (valor.$1 == 0) continue;
    v.add(_SinSigno(inicial.$1, l.sublist(usadas, fin).join(' '), valor.$1, valor.$2, saldo));
  }
  return _conSigno(v, contexto, saldoInicial: saldoInicial, positivoEntra: false);
}

// --- Categorías sugeridas ---------------------------------------------------------

const Map<String, List<String>> _claves = <String, List<String>>{
  'groceries': <String>[
    'mercado', 'supermercado', 'exito', 'éxito', 'carulla', 'jumbo', 'olimpica', 'd1', 'ara', //
    'makro', 'grocery', 'market', //
  ],
  'restaurants': <String>[
    'restaurante', 'rappi', 'ifood', 'domicilio', 'pizza', 'burger', 'cafe', 'café', //
    'restaurant', //
  ],
  'transport': <String>[
    'uber', 'didi', 'cabify', 'taxi', 'transmilenio', 'metro', 'bus', 'peaje', //
  ],
  'vehicle': <String>[
    'gasolina', 'combustible', 'terpel', 'primax', 'texaco', 'parqueadero', 'fuel', //
  ],
  'utilities': <String>[
    'energia', 'energía', 'acueducto', 'gas natural', 'epm', 'codensa', 'vanti', 'enel', //
  ],
  'internet': <String>['claro', 'movistar', 'tigo', 'etb', 'wom', 'internet', 'telefon'],
  'subscriptions': <String>[
    'netflix', 'spotify', 'disney', 'prime video', 'youtube', 'apple.com', 'google', 'hbo', //
    'max.com', 'suscrip', //
  ],
  'health': <String>[
    'drogueria', 'droguería', 'farmacia', 'eps', 'clinica', 'clínica', 'medic', 'pharmacy', //
  ],
  'education': <String>[
    'universidad', 'colegio', 'curso', 'udemy', 'platzi', 'matricula', 'matrícula', //
  ],
  'fees': <String>[
    'cuota de manejo', 'comision', 'comisión', 'gmf', '4x1000', 'iva comision', 'fee', //
  ],
  'interest_paid': <String>[
    'interes corriente', 'interés corriente', 'intereses de mora', 'interest charge', //
  ],
  'taxes': <String>['dian', 'impuesto', 'predial', 'tax'],
  'salary': <String>['nomina', 'nómina', 'salario', 'payroll', 'sueldo'],
  'interest': <String>['rendimientos', 'intereses ganados', 'interest paid to you'],
};

/// Si [texto] nombra [clave] al principio de una palabra; una clave corta tiene que ser la
/// palabra entera: «coffee» no es una comisión (`fee`) ni «taxi» un impuesto (`tax`).
bool nombra(String texto, String clave) => clave
    .allMatches(texto)
    .any(
      (Match m) =>
          (m.start == 0 || !_letraONumero.hasMatch(texto[m.start - 1])) &&
          !(clave.length <= 4 && m.end < texto.length && _letraONumero.hasMatch(texto[m.end])),
    );

/// La categoría de fábrica que sugiere un texto ya normalizado.
String claveSugerida(String texto, {required bool ingreso}) {
  for (final MapEntry<String, List<String>> e in _claves.entries) {
    if ((e.key == 'salary' || e.key == 'interest') == ingreso &&
        e.value.any((String p) => nombra(texto, p))) {
      return e.key;
    }
  }
  return ingreso ? 'other_in' : 'other_out';
}
