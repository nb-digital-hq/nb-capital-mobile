import 'package:nb_capital/core/dominio/activos.dart';
import 'package:nb_capital/core/dominio/base.dart';
import 'package:nb_capital/core/dominio/categorias.dart';
import 'package:nb_capital/core/dominio/dinero.dart';
import 'package:nb_capital/core/dominio/fechas.dart';
import 'package:nb_capital/core/dominio/inversiones.dart';
import 'package:nb_capital/core/dominio/mercado.dart';
import 'package:nb_capital/core/dominio/movimientos.dart';
import 'package:nb_capital/core/dominio/panel.dart';
import 'package:nb_capital/core/dominio/tasas.dart';

import 'base_de_prueba.dart';

void main() {
  group('panel', () {
    test('suma el patrimonio y detecta un cobro duplicado', () async {
      final AppDatabase db = await baseConPerfil();
      await gastar(db, 30000);
      await gastar(db, 30000);
      final ResumenPanel p = await db.panel();
      expect(p.patrimonio, 10000000 - 60000);
      expect(p.hallazgos.whereType<Duplicado>(), hasLength(1));
      final TuAno w = await db.tuAno(2026);
      expect((w.gastos, w.movimientos, w.diaFavorito), (60000, 2, DateTime.friday));
    });

    test('una deuda ligada a la cuenta desde la que se paga sigue restando', () async {
      final AppDatabase db = await baseConPerfil();
      await db.cambiar('''INSERT INTO debts (name, kind, principal_minor, balance_minor, currency,
             annual_rate_bp, min_payment_minor, started_on, account_id)
           VALUES ('Carro', 'personal', 900000, 800000, 'COP', 1200, 10000, '2026-01-01', 1)''');
      expect((await db.panel()).pasivos, 800000);
      // Si la cuenta es la propia tarjeta, su saldo ya la cuenta.
      await db.cambiar("UPDATE accounts SET kind = 'credit_card' WHERE id = 1");
      expect((await db.panel()).pasivos, 0);
    });

    test('un gasto fechado el mes que viene no borra el mes actual', () async {
      final AppDatabase db = await baseConPerfil();
      await gastar(db, 30000, fecha: '2026-11-28');
      await gastar(db, 50000, fecha: '2026-12-05');
      await gastar(db, 7000, fecha: '2026-11-10', pendiente: true);
      await gastar(db, 9000, fecha: '2025-11-25');
      final ResumenPanel p = await db.panel();
      expect(p.esteMes.gastos, 30000);
      expect(p.meses.map((Mes m) => m.mes), <String>['2026-11']);
      expect(p.porCategoria.fold(0, (int s, GastoPorCategoria c) => s + c.monto), 30000);
      expect((await db.tuAno(2025)).mesMasCaro, '2025-11');
    });

    test('la inflación personal compara con el mismo periodo del año anterior', () async {
      final AppDatabase db = await baseConPerfil();
      final int? mercado = await db.categoriaPorClave('groceries');
      Future<void> anotar(int hace, int monto) => db.guardarMovimiento(
        movimientoNuevo(monto, categoria: mercado, fecha: clave(masDias(hoy(), -hace))),
      );
      await anotar(400, 100000);
      await anotar(30, 112000);
      expect((await db.hallazgos()).whereType<Inflacion>(), isEmpty);
      await anotar(500, 1000);
      expect((await db.hallazgos()).whereType<Inflacion>().single.variacionBp, 1200);
    });
  });

  group('inversiones', () {
    OperacionInversion op(String lado, String cantidad, String precio) => OperacionInversion(
      id: 0,
      investmentId: 1,
      side: lado,
      quantityE8: aE8(cantidad)!,
      priceE8: aE8(precio)!,
      feeMinor: 0,
      occurredOn: '2026-01-01',
    );

    test('costo promedio y ganancia realizada', () {
      final Posicion p = posicion(<OperacionInversion>[
        op('buy', '10', '100'),
        op('buy', '10', '200'),
        op('sell', '5', '300'),
      ]);
      expect((textoE8(p.costoPromedio), textoE8(p.cantidad)), ('150', '15'));
      expect((p.costo, p.realizada), (225000, 75000));
    });

    test('una cripto de fracciones de centavo no pierde precisión', () {
      final Posicion p = posicion(<OperacionInversion>[
        op('buy', '12345678.9', '0.00001234'),
        op('buy', '0.1', '0.00001234'),
        op('sell', '12345679', '0.00002'),
      ]);
      expect((p.cantidad, p.costo, p.costoPromedio), (0, 0, 0));
      expect(p.realizada, 24691 - 15235);
    });

    test('el peso suma todo el portafolio en la moneda principal', () async {
      final AppDatabase db = await baseConPerfil();
      Future<void> comprar(String simbolo, String moneda, String precio) async {
        final int id = await db.guardarInversion(
          simbolo: simbolo,
          nombre: simbolo,
          tipo: 'stock',
          moneda: moneda,
          enLinea: false,
        );
        await db.operarInversion(
          inversion: id,
          lado: 'buy',
          cantidad: '1',
          precio: precio,
          comision: 0,
          fecha: '2026-01-01',
        );
      }

      Future<List<int>> pesos() async => <int>[
        for (final InversionConPosicion i in await db.inversiones()) i.pesoBp,
      ];
      await comprar('VOO', 'USD', '100');
      await comprar('PFB', 'COP', '400000');
      expect(await pesos(), <int>[10000, 10000]);
      await db.fijarTasa('USD', 'COP', 4000);
      expect(await pesos(), <int>[5000, 5000]);
    });

    test('la operación rechaza lo que no es un número', () async {
      final AppDatabase db = await baseConPerfil();
      final int id = await db.guardarInversion(
        simbolo: 'btc',
        nombre: 'Bitcoin',
        tipo: 'crypto',
        moneda: 'USD',
        enLinea: false,
      );
      Future<int> comprar(String q, String p) async => db.operarInversion(
        inversion: id,
        lado: 'buy',
        cantidad: q,
        precio: p,
        comision: 0,
        fecha: '2026-01-01',
      );
      for (final (String q, String p) in <(String, String)>[
        ('-1', '1'),
        ('1', 'NaN'),
        ('0', '1'),
        ('1', '1e30'),
      ]) {
        await expectLater(comprar(q, p), falla(CodigoError.datosInvalidos), reason: '$q × $p');
      }
      await db.fijarPrecio(id, aE8('0.000012345')!);
      await comprar('1000000', '0.00001');
      final InversionConPosicion i = (await db.inversiones()).single;
      expect(textoE8(i.fila.lastPriceE8!), '0.00001235');
      expect((i.valorActual, i.noRealizada, i.fila.symbol), (1235, 235, 'BTC'));
    });
  });

  test('la rentabilidad de un activo es neta', () {
    const Activo a = Activo(
      id: 1,
      name: 'Apartamento',
      kind: 'property',
      valueMinor: 200000000,
      currency: 'COP',
      rented: true,
      archived: false,
      createdAt: '2026-01-01',
    );
    expect(
      const ActivoConRenta(
        a,
        <RegistroActivo>[],
        ingresos: 12000000,
        egresos: 2000000,
      ).rentabilidadBp,
      500,
    );
  });

  test('el mercado compara por unidad y nunca entre monedas distintas', () async {
    final AppDatabase db = await baseConPerfil();
    Future<void> anotar(
      String tienda,
      int precio,
      double cantidad,
      String fecha, [
      String m = 'COP',
    ]) => db.registrarPrecio(
      nombre: 'Arroz',
      tienda: tienda,
      precio: precio,
      moneda: m,
      cantidad: cantidad,
      fecha: fecha,
    );
    await anotar('Importadora', 300, 1000, '2026-09-01', 'USD');
    await anotar('Tienda A', 500000, 1000, '2026-10-01');
    await anotar('Tienda B', 1200000, 2500, '2026-11-01');
    await anotar('Tienda A', 550000, 1000, '2026-11-10');
    final ProductoConPrecios p = (await db.productos(texto: 'arr')).single;
    expect(p.mejor?.store, 'Tienda B');
    expect(p.variacionBp, 1000);
    expect(p.porTienda.map((Precio x) => x.store), <String>['Tienda B', 'Tienda A']);
  });
}
