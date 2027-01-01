import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nb_capital/core/dominio/dinero.dart';
import 'package:nb_capital/core/dominio/inversiones.dart';
import 'package:nb_capital/core/network/precios_service.dart';
import 'package:nb_capital/core/network/salidas.dart';

import '../../dominio/base_de_prueba.dart';

void main() {
  Future<int> inversion(AppDatabase db, String simbolo, String tipo, String moneda) =>
      db.guardarInversion(
        simbolo: simbolo,
        nombre: simbolo,
        tipo: tipo,
        moneda: moneda,
        enLinea: true,
      );

  test('la tasa se guarda al revés de como llega y nunca para la moneda principal', () async {
    final AppDatabase db = await baseConPerfil();
    final List<Uri> pedidas = <Uri>[];
    final int n = await PreciosService(
      db,
      cliente: MockClient((http.Request r) async {
        pedidas.add(r.url);
        return http.Response(
          jsonEncode(<String, Object?>{
            'rates': <String, Object?>{'COP': 1, 'USD': 0.00025, 'EUR': 0, 'BRL': 'x'},
          }),
          200,
        );
      }),
    ).actualizarTasas();
    expect(n, 1, reason: 'cero y texto no son tasas');
    expect(pedidas.single.toString(), 'https://open.er-api.com/v6/latest/COP');
    final QueryRow t = await db.customSelect('SELECT * FROM exchange_rates').getSingle();
    expect(t.data['currency'], 'USD');
    expect(t.data['rate'], closeTo(4000, 0.001));
    expect(t.data['source'], 'online');
  });

  test('solo viaja el símbolo, y un precio en otra moneda no se guarda', () async {
    final AppDatabase db = await baseConPerfil();
    await inversion(db, 'aapl.us', 'stock', 'USD');
    await inversion(db, 'sap.de', 'stock', 'USD');
    await inversion(db, 'bitcoin', 'crypto', 'USD');
    final List<Uri> pedidas = <Uri>[];
    final int n = await PreciosService(
      db,
      cliente: MockClient((http.Request r) async {
        pedidas.add(r.url);
        return r.url.host == 'stooq.com'
            ? http.Response('Symbol,Date,Close\nAAPL.US,2026-11-20,250.5\n', 200)
            : http.Response('{"bitcoin":{"usd":68900.25}}', 200);
      }),
    ).actualizarInversiones();
    expect(n, 2, reason: 'la que cotiza en euros no se consulta');
    expect(
      pedidas.map((Uri u) => u.host).toSet(),
      Destino.precios.hosts.difference({'open.er-api.com'}),
    );
    final Map<String, int?> precios = <String, int?>{
      for (final InversionConPosicion i in await db.inversiones())
        i.fila.symbol: i.fila.lastPriceE8,
    };
    expect(precios.values.whereType<int>().toSet(), <int?>{aE8('250.5'), aE8('68900.25')});
  });

  test('si falla una fuente las demás se actualizan; si fallan todas, se dice', () async {
    final AppDatabase db = await baseConPerfil();
    await inversion(db, 'aapl.us', 'stock', 'USD');
    await inversion(db, 'bitcoin', 'crypto', 'USD');
    expect(
      await PreciosService(
        db,
        cliente: MockClient(
          (http.Request r) async => r.url.host == 'stooq.com'
              ? http.Response('', 503)
              : http.Response('{"bitcoin":{"usd":1}}', 200),
        ),
      ).actualizarInversiones(),
      1,
    );
    await expectLater(
      PreciosService(
        db,
        cliente: MockClient((_) async => http.Response('', 503)),
      ).actualizarInversiones(),
      throwsFormatException,
    );
  });

  test('un destino no admite otros anfitriones ni conexiones sin cifrar', () {
    final http.Client c = clienteDeRed(Destino.precios);
    addTearDown(c.close);
    expect(() => c.get(Uri.parse('https://example.com')), throwsA(isA<SalidaNoPermitida>()));
    expect(() => c.get(Uri.parse('http://stooq.com')), throwsA(isA<SalidaNoPermitida>()));
  });
}
