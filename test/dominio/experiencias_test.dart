import 'dart:convert';
import 'dart:io';

import 'package:nb_capital/core/dominio/base.dart';
import 'package:nb_capital/core/dominio/cierre.dart';
import 'package:nb_capital/core/dominio/cuaderno.dart';
import 'package:nb_capital/core/dominio/futuro.dart';
import 'package:nb_capital/core/dominio/mostrador.dart';
import 'package:nb_capital/core/dominio/movimientos.dart';
import 'package:nb_capital/core/dominio/panel.dart';
import 'package:nb_capital/core/dominio/partida_futuro.dart';
import 'package:nb_capital/core/dominio/rio.dart';

import 'base_de_prueba.dart';

/// Las mismas propiedades que comprueban `futuro.rs`, `rio.rs`, `cierre.rs` y `mostrador.rs`.
typedef Json = Map<String, dynamic>;

Decision _decision(Json d) {
  int n(String k) => d[k] as int;
  final String id = d['id'] as String;
  return switch (d['tipo']) {
    'compra' => Compra(
      id,
      n('mes'),
      precio: n('precio'),
      inicial: n('inicial'),
      tasaBp: n('tasaBp'),
      plazo: n('plazo'),
      mensual: n('mensual'),
    ),
    'trabajo' => Trabajo(id, n('mes'), ingreso: n('ingreso')),
    'pausa' => Pausa(id, n('mes'), meses: n('meses'), parteBp: n('parteBp')),
    'gasto' => Gasto(id, n('mes'), unico: n('unico'), mensual: n('mensual'), meses: n('meses')),
    'recorte' => Recorte(id, n('mes'), mensual: n('mensual')),
    _ => AbonoExtra(id, n('mes'), deuda: n('deuda'), unico: n('unico'), mensual: n('mensual')),
  };
}

Partida _partida(Json p) => Partida(
  aMano: p['aMano'] as int,
  ingreso: p['ingreso'] as int,
  gasto: p['gasto'] as int,
  variacion: p['variacion'] as int,
  rendimientoBp: p['rendimientoBp'] as int,
  deudas: <DeudaFutura>[
    for (final dynamic d in p['deudas'] as List<dynamic>)
      DeudaFutura(
        id: (d as Json)['id'] as int,
        nombre: d['nombre'] as String,
        saldo: d['saldo'] as int,
        tasaBp: d['tasaBp'] as int,
        cuota: d['cuota'] as int,
      ),
  ],
);

Json _punto(PuntoFuturo p) => <String, dynamic>{
  'mes': p.mes,
  'aMano': p.aMano,
  'deuda': p.deuda,
  'bajo': p.bajo,
  'alto': p.alto,
  'entra': p.entra,
  'sale': p.sale,
};

Json _evento(EventoDia e) => <String, dynamic>{
  'fecha': e.fecha,
  'nombre': e.nombre,
  'tipo': e.tipo,
  'monto': e.monto,
};

Json _dia(DiaFuturo d) => <String, dynamic>{
  'fecha': d.fecha,
  'saldo': d.saldo,
  'eventos': d.eventos.map(_evento).toList(),
};

const DecisionFutura _carro = DecisionFutura(
  tipo: 'purchase',
  plantilla: 'car',
  titulo: '  ',
  empieza: '2027-03',
  meses: 48,
  precio: 5000000,
  inicial: 1000000,
  tasaBp: 1900,
  mensual: 30000,
);

DecisionFutura _conCampos({
  int plan = 1,
  String tipo = 'purchase',
  int meses = 48,
  int inicial = 1000000,
  int? deuda,
  String empieza = '2027-03',
}) => DecisionFutura(
  plan: plan,
  tipo: tipo,
  plantilla: 'car',
  empieza: empieza,
  meses: meses,
  precio: 5000000,
  inicial: inicial,
  tasaBp: 1900,
  mensual: 30000,
  deuda: deuda,
);

Future<int> _mover(
  AppDatabase db,
  int monto,
  String fecha, {
  String tipo = 'expense',
  String lugar = '',
  String descripcion = '',
  int? categoria,
}) async {
  await db.cambiar(
    '''INSERT INTO transactions (account_id, kind, amount_minor, currency, occurred_on, description,
          merchant, category_id) VALUES (1, ?, ?, 'COP', ?, ?, ?, ?)''',
    <Object?>[tipo, monto, fecha, descripcion, lugar, categoria],
  );
  return db.entero('SELECT last_insert_rowid()');
}

Future<void> _deudaConCuota(AppDatabase db, int movimiento) async {
  await db.cambiar(
    '''INSERT INTO debts (name, kind, principal_minor, balance_minor, currency, annual_rate_bp,
          min_payment_minor, due_day, started_on)
       VALUES ('Carro', 'vehicle', 90000, 50000, 'COP', 1200, 7000, 12, '2026-01-01')''',
  );
  await db.cambiar(
    '''INSERT INTO debt_payments (debt_id, amount_minor, extra_minor, interest_minor, paid_on,
          transaction_id) VALUES (1, 7000, 0, 0, '2026-10-12', ?)''',
    <Object?>[movimiento],
  );
}

void main() {
  group('tu futuro', () {
    final Json vectores = jsonDecode(File('test/contratos/futuro.json').readAsStringSync()) as Json;

    for (final dynamic x in vectores['meses'] as List<dynamic>) {
      final Json caso = x as Json;
      test('da lo mismo que el escritorio: ${caso['nombre']}', () {
        final Futuro f = proyectar(_partida(caso['partida'] as Json), <Decision>[
          for (final dynamic d in caso['decisiones'] as List<dynamic>) _decision(d as Json),
        ], caso['meses'] as int);
        final Json r = caso['resultado'] as Json;
        expect(f.puntos.map(_punto).toList(), r['puntos']);
        expect(_punto(f.minimo), r['minimo']);
        expect(f.intereses, r['intereses']);
        expect(f.noBajan, r['noBajan']);
        expect(<Json>[
          for (final HitoFuturo h in f.hitos)
            <String, dynamic>{'tipo': h.tipo.name, 'mes': h.mes, 'nombre': ?h.nombre},
        ], r['hitos']);
      });
    }

    for (final dynamic x in vectores['dias'] as List<dynamic>) {
      final Json caso = x as Json;
      test('los próximos días dan lo mismo que en el escritorio: ${caso['nombre']}', () {
        final Cerca c = cerca(
          caso['saldo'] as int,
          caso['diario'] as int,
          (caso['fechas'] as List<dynamic>).cast<String>(),
          <EventoDia>[
            for (final dynamic e in caso['eventos'] as List<dynamic>)
              EventoDia(
                fecha: (e as Json)['fecha'] as String,
                nombre: e['nombre'] as String,
                tipo: e['tipo'] as String,
                monto: e['monto'] as int,
              ),
          ],
        );
        final Json r = caso['resultado'] as Json;
        expect(c.dias.map(_dia).toList(), r['dias']);
        expect(
          c.corto == null
              ? null
              : <String, dynamic>{'dia': _dia(c.corto!), 'causas': c.causas.map(_evento).toList()},
          r['corto'],
        );
        expect(_dia(c.minimo), r['minimo']);
      });
    }

    test('el mes normal es el del medio y no cuenta el de hoy ni las cuotas', () async {
      final AppDatabase db = await baseConPerfil();
      for (final (String mes, int gasto) in <(String, int)>[
        ('08', 100),
        ('09', 5000),
        ('10', 300),
      ]) {
        await _mover(db, 1000, '2026-$mes-05', tipo: 'income');
        await _mover(db, gasto, '2026-$mes-10');
      }
      await _mover(db, 99999, '2026-11-10');
      await _deudaConCuota(db, await _mover(db, 7000, '2026-10-12'));
      final PartidaFuturo p = await db.partidaDelFuturo();
      expect((p.ingreso, p.gasto, p.mesesVistos), (1000, 300, 3));
      expect(p.variacion, greaterThan(0));
      expect(p.deudas, hasLength(1));
      expect(
        <(String, int)>[
          for (final EventoDia e in p.eventos)
            if (e.tipo == 'deuda') (e.fecha, e.monto),
        ],
        <(String, int)>[('2026-12-12', -7000), ('2027-01-12', -7000)],
      );
    });

    test('la historia deshace lo que pasó después', () async {
      final AppDatabase db = await baseConPerfil();
      await _mover(db, 500, '2026-09-05', tipo: 'income');
      await _mover(db, 200, '2026-10-10');
      await _mover(db, 50, '2026-11-02');
      final PartidaFuturo p = await db.partidaDelFuturo();
      expect(p.aMano, 10000250);
      expect(
        <(String, int)>[for (final m in p.historia) (m.mes, m.aMano)],
        <(String, int)>[('2026-09', 10000500), ('2026-10', 10000300)],
      );
    });

    test('los sesenta días llevan sueldo y suscripciones', () async {
      final AppDatabase db = await baseConPerfil();
      await _mover(db, 2000, '2026-10-05', tipo: 'income');
      await suscribir(db);
      final PartidaFuturo p = await db.partidaDelFuturo();
      List<(String, int)> de(String t) => <(String, int)>[
        for (final EventoDia e in p.eventos)
          if (e.tipo == t) (e.fecha, e.monto),
      ];
      expect(de('ingreso'), <(String, int)>[
        ('2026-11-30', 1000),
        ('2026-12-15', 1000),
        ('2026-12-30', 1000),
        ('2027-01-15', 1000),
      ]);
      expect(de('suscripcion'), <(String, int)>[
        ('2026-12-01', -1690000),
        ('2027-01-01', -1690000),
      ]);
      expect((p.fechas.length, p.fechas.first), (61, '2026-11-20'));
    });

    test('sin historia no inventa nada', () async {
      final PartidaFuturo p = await (await baseConPerfil()).partidaDelFuturo();
      expect((p.ingreso, p.gasto, p.mesesVistos, p.aMano), (0, 0, 0, 10000000));
      expect(p.historia, isEmpty);
      expect(p.eventos, isEmpty);
    });

    test('una tarjeta resta y se paga su día, y una inversión no está a mano', () async {
      final AppDatabase db = await baseConPerfil();
      await db.cambiar(
        '''INSERT INTO accounts (name, kind, currency, opening_balance_minor, due_day)
           VALUES ('Tarjeta', 'credit_card', 'COP', -400, 5), ('Bolsa', 'investment', 'COP', 900, NULL),
                  ('Viaje', 'cash', 'USD', 100, NULL)''',
      );
      final PartidaFuturo p = await db.partidaDelFuturo();
      expect((p.disponible, p.aMano), (10000000, 9999600));
      expect(p.monedasSinTasa, <String>['USD']);
      expect((p.eventos.single.fecha, p.eventos.single.monto), ('2026-12-05', -400));
    });

    test('una decisión se guarda, se cambia y se quita', () async {
      final AppDatabase db = await baseConPerfil();
      final int id = await db.guardarDecision(_carro);
      DecisionFutura d = (await db.decisionesFuturas()).single;
      expect(
        (d.id, d.titulo, d.empieza, d.precio, d.inicial, d.tasaBp, d.mensual, d.meses, d.activa),
        (id, null, '2027-03', 5000000, 1000000, 1900, 30000, 48, true),
      );
      await db.guardarDecision(d.con(plan: 2, empieza: '2027-08', activa: false));
      d = (await db.decisionesFuturas()).single;
      expect((d.id, d.plan, d.empieza, d.activa), (id, 2, '2027-08', false));
      await db.borrarDecision(id);
      expect(await db.decisionesFuturas(), isEmpty);
    });

    test('una decisión a la que le falta algo no entra', () async {
      final AppDatabase db = await baseConPerfil();
      for (final DecisionFutura mala in <DecisionFutura>[
        _conCampos(empieza: '2027-13'),
        _conCampos(inicial: 6000000),
        _conCampos(meses: 0),
        _conCampos(plan: 3),
        _conCampos(tipo: 'prepay'),
      ]) {
        await expectLater(() => db.guardarDecision(mala), falla(CodigoError.datosInvalidos));
      }
      await expectLater(
        () => db.guardarDecision(_conCampos(deuda: 99)),
        falla(CodigoError.noExiste),
      );
      for (int i = 0; i < decisionesPorPlan; i++) {
        await db.guardarDecision(_carro);
      }
      await expectLater(() => db.guardarDecision(_carro), falla(CodigoError.datosInvalidos));
      expect(await db.guardarDecision(_conCampos(plan: 2)), greaterThan(0));
    });

    test('los supuestos son una sola fila y se pueden soltar', () async {
      final AppDatabase db = await baseConPerfil();
      await db.guardarSupuestos(const SupuestosFuturo(ingreso: 900, rendimientoBp: 800));
      SupuestosFuturo s = (await db.partidaDelFuturo()).supuestos;
      expect((s.ingreso, s.gasto, s.rendimientoBp), (900, null, 800));
      await db.guardarSupuestos(const SupuestosFuturo());
      s = (await db.partidaDelFuturo()).supuestos;
      expect(s.deFabrica, isTrue);
      expect(await db.entero('SELECT count(*) FROM future_assumptions'), 1);
    });
  });

  group('el río', () {
    Future<AppDatabase> sembrada() async {
      final AppDatabase db = await baseConPerfil();
      await _mover(db, 1000, '2026-09-01', tipo: 'income', categoria: 1);
      await _mover(db, 200, '2026-09-02', lugar: 'Tienda', categoria: 9);
      await _mover(db, 100, '2026-09-03', lugar: 'TIENDA', categoria: 9);
      await _mover(db, 50, '2026-09-04', descripcion: 'algo');
      await _deudaConCuota(db, await _mover(db, 300, '2026-10-04', lugar: 'Carro', categoria: 9));
      await _mover(db, 70, '2025-01-04', lugar: 'Viejo', categoria: 9);
      return db;
    }

    test('cada mes lleva sus entradas y sus ramas, y las deudas van aparte', () async {
      final Rio r = await (await sembrada()).rio(2026);
      List<(String, int)> ver(List<Corriente> v) => <(String, int)>[
        for (final Corriente c in v) (c.clave, c.monto),
      ];
      expect(r.anos, <int>[2026, 2025]);
      expect(r.meses, hasLength(2));
      expect(ver(r.meses[0].entradas), <(String, int)>[('1', 1000)]);
      expect(ver(r.meses[0].ramas), <(String, int)>[('9', 300), ('0', 50)]);
      expect(ver(r.meses[1].ramas), <(String, int)>[('deudas', 300)]);
    });

    test('al entrar en una rama se juntan los lugares', () async {
      final AppDatabase db = await sembrada();
      Future<List<(String, int, int)>> ver(String rama) async => <(String, int, int)>[
        for (final LugarDeRama l in await db.lugaresDeRama(rama, '2026-01-01', '2026-12-31'))
          (l.nombre.toLowerCase(), l.veces, l.monto),
      ];
      expect(await ver('9'), <(String, int, int)>[('tienda', 2, 300)]);
      expect(await ver('0'), <(String, int, int)>[('algo', 1, 50)]);
      expect(await ver('deudas'), <(String, int, int)>[('carro', 1, 300)]);
      await expectLater(() => ver('x'), falla(CodigoError.datosInvalidos));
    });
  });

  group('el cierre', () {
    test('toca el mes que terminó hasta que se cierra', () async {
      final AppDatabase db = await baseConPerfil();
      Future<String> cual() async => (await db.cierre()).mes;
      expect(await cual(), '2026-11');
      await _mover(db, 100, '2026-10-03', lugar: 'Tienda');
      expect(await cual(), '2026-10');
      await db.cerrarMes('2026-10', true);
      expect(await cual(), '2026-11');
      final Cierre c = await db.cierre('2026-10');
      expect((c.cerrado, c.meses.join(' ')), (true, '2026-11 2026-10'));
      await db.cerrarMes('2026-10', false);
      expect(await cual(), '2026-10');
      await expectLater(() => db.cierre('2026-1'), falla(CodigoError.datosInvalidos));
    });

    test('lo del mismo lugar va junto y con la categoría de siempre', () async {
      final AppDatabase db = await baseConPerfil();
      final int cat = await db.entero("SELECT min(id) FROM categories WHERE kind = 'expense'");
      await _mover(db, 10, '2026-08-01', lugar: 'Panaderia', categoria: cat);
      final int a = await _mover(db, 100, '2026-10-03', lugar: 'Panaderia');
      final int b = await _mover(db, 200, '2026-10-09', lugar: 'PANADERIA');
      await _mover(db, 300, '2026-10-09');
      await _mover(db, 300, '2026-10-10');
      final Cierre c = await db.cierre('2026-10');
      expect(c.sinCategoria, hasLength(3));
      final SinCategoria g = c.sinCategoria.firstWhere((SinCategoria s) => s.nombre.isNotEmpty);
      expect((g.movimientos.join(','), g.monto, g.sugerida), ('$b,$a', 300, cat));
      expect((c.gastos, c.gastosAntes), (900, null));
      await db.recategorizar(g.movimientos, cat);
      expect((await db.cierre('2026-10')).sinCategoria, hasLength(2));
    });

    test('un repetido que está bien no vuelve a salir, tampoco en Hoy', () async {
      final AppDatabase db = await baseConPerfil();
      for (int i = 0; i < 3; i++) {
        await _mover(db, 500, '2026-10-03', lugar: 'Bus');
      }
      Future<List<Repetido>> ver() async => (await db.cierre('2026-10')).repetidos;
      expect(await ver(), hasLength(2));
      await db.marcarRevisado((await ver()).first.huella);
      expect(await ver(), isEmpty);
      expect((await db.panel()).hallazgos.whereType<Duplicado>(), isEmpty);
      await expectLater(() => db.marcarRevisado('otra'), falla(CodigoError.datosInvalidos));
    });

    test('avisa si una suscripción cobró otra cosa', () async {
      final AppDatabase db = await baseConPerfil();
      await suscribir(db);
      await _mover(db, 1690000, '2026-09-01', lugar: 'Música');
      await _mover(db, 1990000, '2026-10-01', lugar: 'música');
      expect((await db.cierre('2026-09')).suscripciones, isEmpty);
      final SuscripcionDistinta s = (await db.cierre('2026-10')).suscripciones.single;
      expect((s.anotado, s.cobrado), (1690000, 1990000));
      await db.marcarRevisado(s.huella);
      expect((await db.cierre('2026-10')).suscripciones, isEmpty);
    });

    test('los pasos se guardan en orden y se pueden soltar', () async {
      final AppDatabase db = await baseConPerfil();
      Future<String> ver() async =>
          (await db.una('SELECT steps FROM month_closes'))!.read<String>('steps');
      await db.marcarPasoDelCierre('2026-10', 'pockets', true);
      await db.marcarPasoDelCierre('2026-10', 'summary', true);
      expect(await ver(), 'summary,pockets');
      await db.marcarPasoDelCierre('2026-10', 'pockets', false);
      expect(await ver(), 'summary');
      await expectLater(
        () => db.marcarPasoDelCierre('2026-10', 'otro', true),
        falla(CodigoError.datosInvalidos),
      );
    });
  });

  group('el mostrador', () {
    const String dia0 = '2026-11-20';
    const Articulo pan = Articulo(
      nombre: 'Pan',
      precio: 500,
      costo: 300,
      conExistencias: true,
      avisarEn: 2,
    );
    NuevaVenta vender(
      int? articulo,
      int cantidad,
      String metodo, {
      int descuento = 0,
      int? cliente,
      int cuotas = 1,
    }) => NuevaVenta(
      lineas: <LineaDeVenta>[(articulo: articulo, nombre: 'Pan', cantidad: cantidad, precio: 500)],
      metodo: metodo,
      descuento: descuento,
      cuenta: 1,
      cliente: cliente,
      cuotas: cuotas,
    );

    test('vender de contado suma a la cuenta y baja la mercancía', () async {
      final AppDatabase db = await baseConPerfil();
      final int id = await db.guardarArticulo(pan, iniciales: 10);
      final int venta = await db.registrarVenta(vender(id, 3, 'cash', descuento: 100));
      expect((await db.articulos()).single.existencias, 7);
      expect(await saldo(db), 10000000 + 1400);
      final ResumenDeVentas r = await db.resumenDeVentas(dia0, dia0);
      expect((r.ventas, r.total, r.ganancia), (1, 1400, 500));
      final Caja c = await db.caja(dia0);
      expect((c.efectivo, c.fiado), (1400, 0));
      expect((await db.ventas(dia0, dia0)).single.lineas.single.cantidad, 3);

      await db.anularVenta(venta);
      expect((await db.articulos()).single.existencias, 10);
      expect(await saldo(db), 10000000);
      expect((await db.resumenDeVentas(dia0, dia0)).ventas, 0);
      expect((await db.ventas(dia0, dia0)).single.anulada, isTrue);
      await expectLater(() => db.anularVenta(venta), falla(CodigoError.noExiste));
    });

    test('fiar crea el acuerdo en El Cuaderno y no mueve la cuenta', () async {
      final AppDatabase db = await baseConPerfil();
      await expectLater(
        () => db.registrarVenta(vender(null, 1, 'credit')),
        falla(CodigoError.datosInvalidos),
      );
      final int cliente = await db.guardarCliente('Ana');
      final int venta = await db.registrarVenta(
        vender(null, 4, 'credit', cliente: cliente, cuotas: 2),
      );
      final AcuerdoConAbonos a = (await db.acuerdos()).single;
      expect((a.fila.totalMinor, a.fila.description), (2000, '4 × Pan'));
      expect(await db.entero('SELECT count(*) FROM transactions'), 0);
      await db.abonar(a.fila.id, 100, dia0);
      await expectLater(() => db.anularVenta(venta), falla(CodigoError.datosInvalidos));
      await db.cambiar('DELETE FROM notebook_payments');
      await db.anularVenta(venta);
      expect(await db.entero('SELECT count(*) FROM notebook_deals'), 0);
    });

    test('la mercancía entra, se corrige y cambia el costo', () async {
      final AppDatabase db = await baseConPerfil();
      final int id = await db.guardarArticulo(pan, iniciales: 1);
      await db.registrarEntrada(id, 5, costo: 350);
      await db.registrarEntrada(id, -2, nota: 'Rotos');
      final Articulo a = (await db.articulos()).single;
      expect((a.existencias, a.costo), (4, 350));
      await expectLater(() => db.registrarEntrada(id, 0), falla(CodigoError.datosInvalidos));
      final int suelto = await db.guardarArticulo(const Articulo(nombre: 'Corte', precio: 900));
      await expectLater(() => db.registrarEntrada(suelto, 1), falla(CodigoError.noExiste));
    });

    test('sin costo no se inventa la ganancia', () async {
      final AppDatabase db = await baseConPerfil();
      await db.registrarVenta(vender(null, 2, 'transfer'));
      final ResumenDeVentas r = await db.resumenDeVentas(dia0, dia0);
      expect((r.ganancia, r.sinCosto, r.articulos.single.ganancia), (0, 2, null));
    });

    test('la caja empieza con lo que se contó la última vez', () async {
      final AppDatabase db = await baseConPerfil();
      await db.cerrarCaja('2026-11-18', base: 0, contado: 5000);
      await db.registrarVenta(vender(null, 2, 'cash'));
      Caja c = await db.caja(dia0);
      expect((c.base, c.contado, c.esperado), (5000, null, 6000));
      await db.cerrarCaja(dia0, base: 5000, contado: 5900, nota: 'Faltó cambio');
      await db.cerrarCaja(dia0, base: 5000, contado: 6000);
      c = await db.caja(dia0);
      expect((c.contado, c.nota), (6000, null));
      expect(await db.entero('SELECT count(*) FROM shop_day_closes'), 2);
    });

    test('el negocio es uno y su logo tiene que ser una imagen pequeña', () async {
      final AppDatabase db = await baseConPerfil();
      Negocio con(String? logo) => Negocio(nombre: 'La Esquina', logo: logo, cuenta: 1);
      await db.guardarNegocio(con('data:image/webp;base64,AAAA'));
      await db.guardarNegocio(con('data:image/webp;base64,BBBB'));
      expect(await db.entero('SELECT count(*) FROM shop_profiles'), 1);
      expect((await db.negocio())!.logo, endsWith('BBBB'));
      for (final String malo in <String>[
        'https://ejemplo.com/a.png',
        'data:text/html;base64,AAAA',
        'data:image/png;base64,<b>',
      ]) {
        await expectLater(() => db.guardarNegocio(con(malo)), falla(CodigoError.datosInvalidos));
      }
    });
  });
}
