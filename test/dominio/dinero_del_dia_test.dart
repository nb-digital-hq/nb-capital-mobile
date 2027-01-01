import 'package:nb_capital/core/dominio/base.dart';
import 'package:nb_capital/core/dominio/bolsillos.dart';
import 'package:nb_capital/core/dominio/categorias.dart';
import 'package:nb_capital/core/dominio/cuentas.dart';
import 'package:nb_capital/core/dominio/movimientos.dart';
import 'package:nb_capital/core/dominio/perfil.dart';
import 'package:nb_capital/core/dominio/tasas.dart';

import 'base_de_prueba.dart';

Future<int> bolsilloCon(AppDatabase db, int monto) async {
  final int b = await db.guardarBolsillo(
    nombre: 'Mercado',
    tipo: 'spending',
    metaMensual: 0,
    icono: 'sobre',
    acumula: true,
  );
  await db.moverDinero(null, b, monto);
  return b;
}

void main() {
  group('bienvenida y cuentas', () {
    test('deja perfil, categorías y la primera cuenta', () async {
      final AppDatabase db = await baseConPerfil();
      final UserProfile p = await db.exigirPerfil();
      expect((p.name, p.baseCurrency), ('Nate', 'COP'));
      expect(diasDePago(p), <int>[15, 30]);
      expect((await db.categorias()).length, 24);
      expect(await saldo(db), 10000000);
    });

    test('el saldo resta los gastos', () async {
      final AppDatabase db = await baseConPerfil();
      await gastar(db, 2500000);
      expect(await saldo(db), 7500000);
    });

    test('una cuenta con movimientos no se borra ni cambia de moneda', () async {
      final AppDatabase db = await baseConPerfil();
      await gastar(db, 5000);
      await expectLater(db.borrarCuenta(1), falla(CodigoError.cuentaEnUso));
      await expectLater(
        db.guardarCuenta(cuentaNueva('Efectivo', moneda: 'USD'), id: 1),
        falla(CodigoError.cuentaEnUso),
      );
      await db.guardarCuenta(cuentaNueva('Billetera'), id: 1);
      expect(await db.entero('SELECT count(*) FROM transactions'), 1);
    });

    test('la que solo recibió una transferencia tampoco se borra', () async {
      final AppDatabase db = await baseConPerfil();
      final int ahorro = await db.guardarCuenta(cuentaNueva('Ahorro'));
      await db.guardarMovimiento(movimientoNuevo(2000, tipo: 'transfer', hacia: ahorro));
      expect(await saldo(db, ahorro), 2000);
      await expectLater(db.borrarCuenta(ahorro), falla(CodigoError.cuentaEnUso));
      final int vacia = await db.guardarCuenta(cuentaNueva('Vacía', moneda: 'USD'));
      await db.guardarCuenta(cuentaNueva('Vacía', moneda: 'EUR'), id: vacia);
      await db.borrarCuenta(vacia);
      expect((await db.cuentas()).length, 2);
    });

    test('una transferencia entre monedas se rechaza en vez de inventar dinero', () async {
      final AppDatabase db = await baseConPerfil();
      final int usd = await db.guardarCuenta(cuentaNueva('Dólares', moneda: 'USD'));
      await expectLater(
        db.guardarMovimiento(movimientoNuevo(40000, tipo: 'transfer', hacia: usd)),
        falla(CodigoError.monedasDistintas),
      );
      expect((await saldo(db), await saldo(db, usd)), (10000000, 0));
    });
  });

  group('reparto de la nómina', () {
    test('fijos, luego porcentajes, luego el resto', () {
      expect(
        repartir(1000, const <Regla>[
          Regla(1, 'fixed', 300),
          Regla(2, 'percent', 5000),
          Regla(3, 'remainder', 0),
        ]),
        <ParteDeNomina>[
          (bolsillo: 1, monto: 300),
          (bolsillo: 2, monto: 350),
          (bolsillo: 3, monto: 350),
        ],
      );
    });

    test('los fijos no pasan del total y sin resto lo sobrante queda libre', () {
      expect(
        repartir(1000, const <Regla>[Regla(1, 'fixed', 800), Regla(2, 'fixed', 800)]),
        <ParteDeNomina>[(bolsillo: 1, monto: 800), (bolsillo: 2, monto: 200)],
      );
      expect(repartir(1000, const <Regla>[Regla(1, 'percent', 1000)]), <ParteDeNomina>[
        (bolsillo: 1, monto: 100),
      ]);
    });
  });

  group('por asignar', () {
    test('gastar de un bolsillo con tarjeta no crea dinero, ni pagarla', () async {
      final AppDatabase db = await baseConPerfil();
      final int b = await bolsilloCon(db, 5000000);
      final int tarjeta = await db.guardarCuenta(cuentaNueva('Tarjeta', tipo: 'credit_card'));
      expect(await db.porAsignar(), 5000000);
      await db.guardarMovimiento(movimientoNuevo(2000000, cuenta: tarjeta, bolsillo: b));
      expect(await db.porAsignar(), 5000000);
      await db.guardarMovimiento(movimientoNuevo(2000000, tipo: 'transfer', hacia: tarjeta));
      expect(await db.porAsignar(), 5000000);
    });

    test('deshacer un borrado devuelve los movimientos y el saldo del bolsillo', () async {
      final AppDatabase db = await baseConPerfil();
      final int b = await bolsilloCon(db, 5000000);
      final int uno = await db.guardarMovimiento(movimientoNuevo(2000000, bolsillo: b));
      final int otro = await db.guardarMovimiento(movimientoNuevo(700000));
      final List<Movimiento> antes = await db.select(db.transactions).get();
      Future<int> saldo() async =>
          (await db.select(db.pockets).get()).firstWhere((Bolsillo p) => p.id == b).balanceMinor;
      final int conGasto = await saldo();
      await db.borrarMovimientos(<int>[uno, otro]);
      expect(await saldo(), conGasto + 2000000);
      await db.restaurarMovimientos(antes);
      expect(await db.select(db.transactions).get(), antes);
      expect(await saldo(), conGasto);
    });
    test('un gasto pendiente con bolsillo no crea dinero', () async {
      final AppDatabase db = await baseConPerfil();
      final int b = await bolsilloCon(db, 5000000);
      final int id = await db.guardarMovimiento(
        movimientoNuevo(1000000, bolsillo: b, pendiente: true),
      );
      expect(await db.porAsignar(), 5000000);
      await db.guardarMovimiento(movimientoNuevo(1000000, bolsillo: b), id: id);
      expect(await db.porAsignar(), 5000000);
    });

    test(
      'un gasto en otra moneda baja el bolsillo convertido, o avisa que falta la tasa',
      () async {
        final AppDatabase db = await baseConPerfil();
        final int b = await bolsilloCon(db, 5000000);
        final int usd = await db.guardarCuenta(cuentaNueva('Dólares', moneda: 'USD', tipo: 'bank'));
        final TransactionsCompanion diez = movimientoNuevo(1000, cuenta: usd, bolsillo: b);
        await expectLater(db.guardarMovimiento(diez), falla(CodigoError.faltaTasa));
        expect(await saldo(db, usd), 0, reason: 'sin tasa no se guarda nada');
        await db.fijarTasa('USD', 'COP', 4000);
        await db.guardarMovimiento(diez);
        expect((await db.bolsillos()).single.fila.balanceMinor, 1000000);
      },
    );

    test('borrar un gasto le devuelve su dinero al bolsillo', () async {
      final AppDatabase db = await baseConPerfil();
      final int b = await bolsilloCon(db, 5000000);
      final int id = await db.guardarMovimiento(movimientoNuevo(700000, bolsillo: b));
      expect((await db.bolsillos()).single.fila.balanceMinor, 4300000);
      await db.borrarMovimientos(<int>[id]);
      expect((await db.bolsillos()).single.fila.balanceMinor, 5000000);
    });
  });

  test('las tasas convierten directo, inverso y cruzado', () async {
    final AppDatabase db = await baseConPerfil();
    await db.fijarTasa('USD', 'COP', 4000);
    await db.fijarTasa('EUR', 'COP', 4400);
    expect(await db.convertir(100, 'USD', 'COP'), 400000);
    expect(await db.convertir(400000, 'COP', 'USD'), 100);
    expect(await db.convertir(100, 'EUR', 'USD'), 110);
    expect(await db.convertir(100, 'GBP', 'USD'), isNull);
  });

  test('buscar encuentra por texto y pagina', () async {
    final AppDatabase db = await baseConPerfil();
    for (int i = 1; i <= 5; i++) {
      await gastar(db, i * 100, fecha: '2026-11-0$i');
    }
    final PaginaMovimientos p = await db.movimientos(
      const FiltroMovimientos(texto: 'pru', desde: '2026-11-02'),
      limite: 2,
    );
    expect((p.total, p.filas.first.occurredOn), (4, '2026-11-05'));
    expect((await db.movimientos(const FiltroMovimientos(texto: 'nada'))).total, 0);
  });
}
