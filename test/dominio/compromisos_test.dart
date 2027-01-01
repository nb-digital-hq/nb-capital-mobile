import 'package:nb_capital/core/dominio/agenda.dart';
import 'package:nb_capital/core/dominio/base.dart';
import 'package:nb_capital/core/dominio/calculadoras.dart';
import 'package:nb_capital/core/dominio/cuaderno.dart';
import 'package:nb_capital/core/dominio/deseos.dart';
import 'package:nb_capital/core/dominio/deudas.dart';
import 'package:nb_capital/core/dominio/fechas.dart';
import 'package:nb_capital/core/dominio/grupos.dart';
import 'package:nb_capital/core/dominio/suscripciones.dart';
import 'package:nb_capital/core/dominio/tasas.dart';

import 'base_de_prueba.dart';

DebtsCompanion deudaNueva(int saldo, int tasa, {String moneda = 'COP'}) => DebtsCompanion(
  name: const Value('Crédito'),
  kind: const Value('loan'),
  principalMinor: Value(saldo),
  balanceMinor: Value(saldo),
  currency: Value(moneda),
  annualRateBp: Value(tasa),
  minPaymentMinor: Value(saldo ~/ 10),
  startedOn: const Value('2026-01-01'),
);

Deseo deseo(int id, int precio, String nivel, int prioridad) => Deseo(
  id: id,
  title: 'D$id',
  priceMinor: precio,
  currency: 'COP',
  priority: prioridad,
  needLevel: nivel,
  createdAt: '2026-11-20',
);

void main() {
  group('deudas', () {
    Future<DeudaConAvance> unica(AppDatabase db) async => (await db.deudas()).single;

    test('el interés de un mes se cobra una sola vez aunque se pague en partes', () async {
      final AppDatabase db = await baseConPerfil();
      final int id = await db.guardarDeuda(deudaNueva(10000000, 2400));
      final int delMes = interesMensual(10000000, 2400);
      await db.pagarDeuda(id, delMes ~/ 2, fecha: '2026-11-05');
      expect((await unica(db)).fila.balanceMinor, 10000000);
      await db.pagarDeuda(id, 1000000, fecha: '2026-11-20');
      expect((await unica(db)).interesesPagados, delMes);
      final int queda = (await unica(db)).fila.balanceMinor;
      expect(queda, 10000000 + delMes - (delMes ~/ 2 + 1000000));
      await db.pagarDeuda(id, 500000, fecha: '2026-11-28');
      expect((await unica(db)).fila.balanceMinor, queda - 500000);
      await db.pagarDeuda(id, 500000, fecha: '2026-12-05');
      expect((await unica(db)).interesesPagados, greaterThan(delMes));
    });

    test('el abono extra va entero a capital', () async {
      final AppDatabase db = await baseConPerfil();
      final int id = await db.guardarDeuda(deudaNueva(10000000, 2400));
      await db.pagarDeuda(id, 300000, extra: 300000, fecha: '2026-11-05');
      final DeudaConAvance d = await unica(db);
      expect((d.fila.balanceMinor, d.interesesPagados), (9700000, 0));
    });

    test('deshacer un pago deja la deuda y la cuenta como estaban', () async {
      final AppDatabase db = await baseConPerfil();
      final int id = await db.guardarDeuda(deudaNueva(1000000, 1200));
      await db.pagarDeuda(id, 1500000, fecha: '2026-11-05', cuenta: 1);
      DeudaConAvance d = await unica(db);
      expect((d.fila.balanceMinor, d.cerrada, d.interesesPagados), (0, true, 500000));
      await db.deshacerPagoDeuda(id);
      d = await unica(db);
      expect((d.fila.balanceMinor, d.cerrada, d.ultimoPago), (1000000, false, null));
      expect(await saldo(db), 10000000);
      await expectLater(db.deshacerPagoDeuda(id), falla(CodigoError.noExiste));
    });

    test('pagar en dólares desde pesos usa la tasa o la pide', () async {
      final AppDatabase db = await baseConPerfil();
      final int id = await db.guardarDeuda(deudaNueva(100000, 0, moneda: 'USD'));
      Future<void> pagar() => db.pagarDeuda(id, 1000, fecha: '2026-11-05', cuenta: 1);
      await expectLater(pagar(), falla(CodigoError.faltaTasa));
      expect((await unica(db)).fila.balanceMinor, 100000);
      expect(planDeDeudas(await db.deudas(), 1000000, Estrategia.avalancha).sinTasa, <String>[
        'USD',
      ]);
      await db.fijarTasa('USD', 'COP', 4000);
      await pagar();
      expect(await saldo(db), 6000000);
      final PlanDeDeudas p = planDeDeudas(await db.deudas(), 4000000, Estrategia.avalancha);
      expect((p.meses, p.sinTasa.length), (99, 0));
    });
  });

  group('suscripciones', () {
    Future<int> nueva(
      AppDatabase db,
      String proximo, {
      String moneda = 'COP',
      String nombre = 'Música',
      int? id,
    }) => db.guardarSuscripcion(
      nombre: nombre,
      monto: 1000,
      moneda: moneda,
      ciclo: 'monthly',
      proximoCobro: proximo,
      avisarDiasAntes: 3,
      cuenta: 1,
      id: id,
    );
    Future<String> proximo(AppDatabase db) async =>
        (await db.suscripciones()).single.fila.nextChargeOn;

    test('un cobro del 31 sobrevive a febrero y a cambiar el nombre', () async {
      final AppDatabase db = await baseConPerfil();
      final int id = await nueva(db, '2027-01-31');
      await db.cobrarSuscripcion(id);
      expect(await proximo(db), '2027-02-28');
      await nueva(db, '2027-02-28', nombre: 'Música familiar', id: id);
      for (final String esperado in <String>['2027-03-31', '2027-04-30', '2027-05-31']) {
        await db.cobrarSuscripcion(id);
        expect(await proximo(db), esperado);
      }
      await nueva(db, '2027-06-15', id: id);
      await db.cobrarSuscripcion(id);
      expect(await proximo(db), '2027-07-15');
    });

    test('cobrar en dólares desde pesos usa la tasa o la pide', () async {
      final AppDatabase db = await baseConPerfil();
      final int id = await nueva(db, '2026-11-25', moneda: 'USD');
      await expectLater(db.cobrarSuscripcion(id), falla(CodigoError.faltaTasa));
      expect(await proximo(db), '2026-11-25');
      expect((await db.suscripciones()).single.anualBase, isNull);
      await db.fijarTasa('USD', 'COP', 4000);
      await db.cobrarSuscripcion(id);
      expect(await saldo(db), 6000000);
      expect((await db.suscripciones()).single.anualBase, 12 * 4000000);
      expect(await proximo(db), '2026-12-25');
    });

    test('encuentra un cargo parecido en tres meses y propone la próxima fecha', () async {
      final AppDatabase db = await baseConPerfil();
      for (final String f in <String>['2026-09-05', '2026-10-05', '2026-11-05']) {
        await gastar(db, 2000, fecha: f);
      }
      final Candidata c = (await db.candidatasASuscripcion()).single;
      expect((c.comercio, c.veces, c.proximo), ('Prueba', 3, '2026-12-05'));
    });
  });

  group('El Cuaderno', () {
    test('un acuerdo saldado se cierra y borrar el abono lo reabre', () async {
      final AppDatabase db = await baseConPerfil();
      await prestar(db);
      AcuerdoConAbonos a = (await db.acuerdos()).single;
      expect((a.saldo, a.cerrado, a.proxima?.fecha), (50000, false, '2026-12-05'));
      await db.abonar(a.fila.id, 50000, '2026-11-21');
      a = (await db.acuerdos()).single;
      expect((a.saldo, a.cerrado), (0, true));
      await db.borrarAbono(a.abonos.last.id);
      expect((await db.acuerdos()).single.cerrado, isFalse);
    });

    test('lo que debe un cliente no suma dólares como pesos', () async {
      final AppDatabase db = await baseConPerfil();
      final int cliente = await prestar(db);
      await db.crearAcuerdo(
        cliente: cliente,
        tipo: 'loan',
        descripcion: 'En dólares',
        total: 10000,
        moneda: 'USD',
        interesBp: 0,
        cuotas: 1,
        cadaDias: 30,
        inicio: '2026-12-20',
      );
      expect((await db.clientes()).single.saldos, <String, int>{'COP': 50000, 'USD': 10000});
    });
  });

  group('agenda', () {
    test('un cobro atrasado no desaparece', () async {
      final AppDatabase db = await baseConPerfil();
      await suscribir(db);
      for (final String h in <String>['2026-11-25', '2026-12-01', '2026-12-20']) {
        expect((await db.proximosVencimientos(dia(h), 14)).single.fecha, '2026-12-01');
      }
    });

    test('una cuota vencida conserva su fecha real', () async {
      final AppDatabase db = await baseConPerfil();
      await prestar(db);
      final Vencimiento v = (await db.proximosVencimientos(dia('2026-12-19'), 45)).single;
      expect((v.tipo, v.fecha), (TipoVencimiento.cobroCuaderno, '2026-12-05'));
    });

    test('el fin de la prueba gratis no se repite con su primer cobro', () async {
      final AppDatabase db = await baseConPerfil();
      await suscribir(db);
      Future<List<TipoVencimiento>> tipos(String prueba) async {
        await db.cambiar('UPDATE subscriptions SET trial_ends_on = ?', <Object?>[prueba]);
        return <TipoVencimiento>[
          for (final Vencimiento v in await db.proximosVencimientos(dia('2026-11-25'), 14)) v.tipo,
        ];
      }

      expect(await tipos('2026-12-01'), <TipoVencimiento>[TipoVencimiento.pruebaGratis]);
      expect(await tipos('2026-11-30'), <TipoVencimiento>[TipoVencimiento.pruebaGratis]);
      expect((await tipos('2026-11-26')).length, 2);
    });
  });

  group('deseos', () {
    test('las necesidades van primero y consumen lo disponible', () {
      final Map<int, DeseoConLuz> v = <int, DeseoConLuz>{
        for (final DeseoConLuz d in semaforo(<DeseoConLuz>[
          for (final Deseo d in <Deseo>[
            deseo(1, 600, 'want', 1),
            deseo(2, 500, 'need', 2),
            deseo(3, 450, 'want', 3),
          ])
            DeseoConLuz(d, d.priceMinor),
        ], const ContextoDeseos(libre: 1000, compromisos: 0, ahorroMensual: 200)))
          d.fila.id: d,
      };
      expect(
        (v[2]!.luz, v[1]!.luz, v[1]!.meses, v[3]!.luz),
        (Luz.verde, Luz.rojo, 1, Luz.amarillo),
      );
    });

    test('los compromisos cuentan antes que los deseos', () {
      final DeseoConLuz d = semaforo(<DeseoConLuz>[
        DeseoConLuz(deseo(1, 500, 'want', 1), 500),
      ], const ContextoDeseos(libre: 1000, compromisos: 800, ahorroMensual: 0)).single;
      expect((d.luz, d.meses), (Luz.rojo, null));
    });

    test('en dólares se compara convertido y sin tasa no se juzga', () async {
      final AppDatabase db = await baseConPerfil();
      await db.guardarDeseo(
        titulo: 'Audífonos',
        precio: 10000,
        moneda: 'USD',
        prioridad: 1,
        nivel: 'want',
      );
      expect((await db.deseos()).single.luz, Luz.sinTasa);
      await db.fijarTasa('USD', 'COP', 4000);
      final DeseoConLuz d = (await db.deseos()).single;
      expect((d.luz, d.precioBase), (Luz.rojo, 40000000));
    });

    test('lo que me deben no cuenta como compromiso', () async {
      final AppDatabase db = await baseConPerfil();
      await prestar(db);
      fijarHora(DateTime(2026, 12, 1, 9));
      await suscribir(db);
      expect(
        (await db.proximosVencimientos(hoy(), 14)).map((Vencimiento v) => v.tipo),
        contains(TipoVencimiento.cobroCuaderno),
      );
      expect((await db.contextoDeseos()).compromisos, 1690000);
    });
  });

  test('un grupo reparte, simplifica y sabe lo mío', () async {
    final AppDatabase db = await baseConPerfil();
    final int g = await db.crearGrupo('Paseo', 'COP', 'trip', <String>['Ana', 'Luis'], 'Nate');
    final List<IntegranteConSaldo> quienes = (await db.grupos()).single.integrantes;
    final int yo = quienes.first.fila.id;
    await db.gastarEnGrupo(
      grupo: g,
      pagador: yo,
      descripcion: 'Hotel',
      monto: 30000,
      fecha: '2026-11-20',
    );
    final GrupoConCuentas r = (await db.grupos()).single;
    expect((r.total, r.miSaldo, r.transferencias.length), (30000, 20000, 2));
    await expectLater(
      () => db.gastarEnGrupo(
        grupo: g,
        pagador: yo,
        descripcion: 'Cena',
        monto: 100,
        fecha: '2026-11-20',
        partes: <int, int>{yo: 99},
      ),
      falla(CodigoError.datosInvalidos),
    );
  });
}
