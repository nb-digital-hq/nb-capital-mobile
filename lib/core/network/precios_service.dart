import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../database/app_database.dart';
import '../dominio/base.dart';
import '../dominio/dinero.dart';
import '../dominio/inversiones.dart';
import '../dominio/tasas.dart';
import 'salidas.dart';

/// La moneda en la que cotiza un símbolo de la fuente pública, por el sufijo de su bolsa.
String? monedaDeBolsa(String simbolo) {
  final int i = simbolo.lastIndexOf('.');
  return i < 0
      ? null
      : switch (simbolo.substring(i + 1).toLowerCase()) {
          'us' => 'USD',
          'de' => 'EUR',
          'jp' => 'JPY',
          'hk' => 'HKD',
          'hu' => 'HUF',
          _ => null,
        };
}

/// El precio de cierre (× 10^8) de un CSV de la fuente pública de cotizaciones.
int? leerCsvDeBolsa(String texto) {
  final List<String> v = const LineSplitter().convert(texto);
  if (v.length < 2) return null;
  final int i = v.first.split(',').indexWhere((String c) => c.toLowerCase() == 'close');
  final List<String> fila = v[1].split(',');
  final int? p = i < 0 || i >= fila.length ? null : aE8(fila[i]);
  return p == null || p <= 0 ? null : p;
}

/// Tasas de cambio y precios públicos, solo cuando la persona pulsa «Actualizar». Viaja el
/// símbolo o la moneda; nunca cantidades, cuentas ni credenciales.
class PreciosService {
  PreciosService(this._db, {http.Client? cliente})
    : _cliente = cliente ?? clienteDeRed(Destino.precios);

  final AppDatabase _db;
  final http.Client _cliente;

  /// Lo que puede ocupar una respuesta: más sería un error de la fuente.
  static const int _tope = 512 * 1024;

  Future<String> _pedir(Uri url) async {
    final http.Response r = await _cliente
        .get(url, headers: const <String, String>{'User-Agent': 'NBCapitalMobile/1'})
        .timeout(const Duration(seconds: 15));
    if (r.statusCode != 200 || r.bodyBytes.length > _tope) {
      throw const FormatException('respuesta');
    }
    return utf8.decode(r.bodyBytes, allowMalformed: true);
  }

  /// Las tasas del día de la moneda principal. Devuelve cuántas cambió.
  Future<int> actualizarTasas() async {
    final String base = await _db.moneda();
    final Object? json = jsonDecode(await _pedir(Uri.https('open.er-api.com', '/v6/latest/$base')));
    final Object? tasas = json is Map<String, Object?> ? json['rates'] : null;
    if (tasas is! Map<String, Object?>) throw const FormatException('tasas');
    int n = 0;
    for (final String m in monedas) {
      final Object? x = tasas[m];
      if (m == base || x is! num || x <= 0) continue;
      // La respuesta da cuántas `m` vale una `base`; se guarda al revés.
      await _db.fijarTasa(m, base, 1 / x, origen: 'online');
      n++;
    }
    return n;
  }

  /// Los precios de las inversiones que lo tienen activado. Un precio en otra moneda que la
  /// de la inversión no se guarda: 250 dólares no son 250 pesos. Si una fuente falla, las demás
  /// siguen; solo es un error cuando no se pudo consultar ninguna.
  Future<int> actualizarInversiones() async {
    int n = 0, leidas = 0;
    bool fallo = false;
    for (final InversionConPosicion i in await _db.inversiones()) {
      final Inversion f = i.fila;
      if (!f.quoteOnline) continue;
      final int? precio;
      try {
        precio = await _precio(f);
        leidas++;
      } on Exception {
        fallo = true;
        continue;
      }
      if (precio == null || precio <= 0) continue;
      await _db.fijarPrecio(f.id, precio);
      n++;
    }
    if (leidas == 0 && fallo) throw const FormatException('precios');
    return n;
  }

  Future<int?> _precio(Inversion f) async {
    if (f.kind == 'crypto') {
      final String id = f.symbol.toLowerCase(), moneda = f.currency.toLowerCase();
      final Object? json = jsonDecode(
        await _pedir(
          Uri.https('api.coingecko.com', '/api/v3/simple/price', <String, String>{
            'ids': id,
            'vs_currencies': moneda,
          }),
        ),
      );
      if (json is Map<String, Object?> && json[id] is Map<String, Object?>) {
        final Object? v = (json[id]! as Map<String, Object?>)[moneda];
        if (v is num) return aE8('$v');
      }
    } else if ((monedaDeBolsa(f.symbol) ?? f.currency) == f.currency) {
      return leerCsvDeBolsa(
        await _pedir(
          Uri.https('stooq.com', '/q/l/', <String, String>{
            's': f.symbol.toLowerCase(),
            'f': 'sd2t2ohlcv',
            'h': '',
            'e': 'csv',
          }),
        ),
      );
    }
    return null;
  }
}

final Provider<PreciosService> preciosServiceProvider = Provider<PreciosService>(
  (Ref ref) => PreciosService(ref.watch(appDatabaseProvider)),
);
