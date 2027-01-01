import 'dart:math';

import 'package:drift/drift.dart' show Value;

import '../../../core/database/app_database.dart';
import '../../../core/dominio/activos.dart';
import '../../../core/dominio/bolsillos.dart';
import '../../../core/dominio/cuaderno.dart';
import '../../../core/dominio/cuentas.dart';
import '../../../core/dominio/deseos.dart';
import '../../../core/dominio/deudas.dart';
import '../../../core/dominio/dinero.dart';
import '../../../core/dominio/fechas.dart';
import '../../../core/dominio/grupos.dart';
import '../../../core/dominio/inversiones.dart';
import '../../../core/dominio/mercado.dart';
import '../../../core/dominio/metas.dart';
import '../../../core/dominio/mostrador.dart';
import '../../../core/dominio/movimientos.dart';
import '../../../core/dominio/partida_futuro.dart';
import '../../../core/dominio/perfil.dart';
import '../../../core/dominio/plantillas_futuro.dart';
import '../../../core/dominio/productos.dart';
import '../../../core/dominio/suscripciones.dart';
import '../../../core/dominio/tasas.dart';
import '../../../core/services/suite_service.dart';

/// Los textos de ejemplo en inglés y portugués. Son datos, no interfaz: se escriben en la
/// base como lo haría la persona. Los nombres propios no se traducen.
const Map<String, (String, String)> _traducido = <String, (String, String)>{
  'Cuenta de nómina': ('Payroll account', 'Conta salário'),
  'Efectivo': ('Cash', 'Dinheiro'),
  'Ahorros': ('Savings', 'Poupança'),
  'Tarjeta Platino': ('Platinum card', 'Cartão Platina'),
  'Billetera digital': ('Digital wallet', 'Carteira digital'),
  'Mercado': ('Groceries', 'Mercado'),
  'Hogar y servicios': ('Home and utilities', 'Casa e contas'),
  'Transporte': ('Transport', 'Transporte'),
  'Salidas': ('Going out', 'Passeios'),
  'Fondo de emergencia': ('Emergency fund', 'Reserva de emergência'),
  'Viaje a la playa': ('Beach trip', 'Viagem à praia'),
  'Nómina': ('Paycheck', 'Salário'),
  'Arriendo apartamento': ('Apartment rent', 'Aluguel do apartamento'),
  'Inquilino': ('Tenant', 'Inquilino'),
  'Arriendo': ('Rent', 'Aluguel'),
  'Energía': ('Electricity', 'Energia'),
  'Agua': ('Water', 'Água'),
  'Internet hogar': ('Home internet', 'Internet de casa'),
  'Mercado quincenal': ('Biweekly groceries', 'Compras da quinzena'),
  'Plaza de mercado': ('Farmers market', 'Feira'),
  'Gasolina': ('Gas', 'Gasolina'),
  'Cena': ('Dinner', 'Jantar'),
  'Cine': ('Movies', 'Cinema'),
  'Farmacia': ('Pharmacy', 'Farmácia'),
  'Café de la oficina': ('Office coffee', 'Café do escritório'),
  'Ahorro del mes': ('Monthly savings', 'Poupança do mês'),
  'Recarga de la billetera': ('Wallet top-up', 'Recarga da carteira'),
  'Retiro en cajero': ('ATM withdrawal', 'Saque no caixa'),
  'Portátil': ('Laptop', 'Notebook'),
  'Colchón inicial': ('Initial cushion', 'Reserva inicial'),
  'Una semana con la familia en vacaciones.': (
    'A week with the family on vacation.',
    'Uma semana com a família nas férias.',
  ),
  'Tiquetes': ('Tickets', 'Passagens'),
  'Hotel': ('Hotel', 'Hotel'),
  'Fondo de seis meses': ('Six-month fund', 'Reserva de seis meses'),
  'Dormir tranquilo si algo pasa.': (
    'Sleep well if something happens.',
    'Dormir tranquilo se algo acontecer.',
  ),
  'Cuota inicial de vivienda': ('Home down payment', 'Entrada da casa'),
  'Dejar de pagar arriendo.': ('Stop paying rent.', 'Parar de pagar aluguel.'),
  'Curso de inglés': ('Language course', 'Curso de inglês'),
  'Silla ergonómica': ('Ergonomic chair', 'Cadeira ergonômica'),
  'Audífonos inalámbricos': ('Wireless headphones', 'Fones sem fio'),
  'Bicicleta': ('Bicycle', 'Bicicleta'),
  'Consola de videojuegos': ('Game console', 'Videogame'),
  'Crédito de libre inversión': ('Personal loan', 'Empréstimo pessoal'),
  'Crédito del carro': ('Car loan', 'Financiamento do carro'),
  'Préstamo de mi hermana': ("My sister's loan", 'Empréstimo da minha irmã'),
  'Familia': ('Family', 'Família'),
  'Apartamento Laureles': ('Laureles apartment', 'Apartamento Laureles'),
  'Administración': ('Building fee', 'Condomínio'),
  'Predial': ('Property tax', 'IPTU'),
  'Carro': ('Car', 'Carro'),
  'Nevera de segunda': ('Second-hand fridge', 'Geladeira usada'),
  'Préstamo para el taller': ('Workshop loan', 'Empréstimo para a oficina'),
  'Pagó dos cuotas': ('Paid two installments', 'Pagou duas parcelas'),
  'Celular': ('Phone', 'Celular'),
  'Paseo a la laguna': ('Lake trip', 'Passeio à lagoa'),
  'Cabaña dos noches': ('Two-night cabin', 'Chalé por duas noites'),
  'Mercado del paseo': ('Trip groceries', 'Compras do passeio'),
  'Gasolina y peajes': ('Gas and tolls', 'Gasolina e pedágios'),
  'Lancha': ('Boat ride', 'Lancha'),
  'Yo': ('Me', 'Eu'),
  'Nube de fotos': ('Photo cloud', 'Nuvem de fotos'),
  'Gimnasio': ('Gym', 'Academia'),
  'Antivirus': ('Antivirus', 'Antivírus'),
  'Café molido': ('Ground coffee', 'Café moído'),
  'Aceite': ('Oil', 'Óleo'),
  'Huevos': ('Eggs', 'Ovos'),
  'Torta de zanahoria': ('Carrot cake', 'Bolo de cenoura'),
  'Galletas x 6': ('Cookies x 6', 'Biscoitos x 6'),
  'Café': ('Coffee', 'Café'),
  'Domicilio': ('Delivery', 'Entrega'),
};

/// Llena una base vacía con la persona de demostración de la suite: las mismas cuentas,
/// deudas y sueños que la demostración del escritorio. Todo pasa por las reglas de la app.
///
/// No hace nada si ya hay un perfil: nunca se mezcla con datos de verdad.
Future<void> sembrarDemo(AppDatabase db, {required DateTime ahora, required String idioma}) async {
  if (await db.perfil() != null) return;
  String t(String es) => switch (idioma) {
    'en' => _traducido[es]?.$1 ?? es,
    'pt' => _traducido[es]?.$2 ?? es,
    _ => es,
  };
  int pesos(num n) => n.round() * 100;
  String hace(int n) => clave(masDias(ahora, -n));
  String en(int n) => hace(-n);

  AccountsCompanion cuenta(String nombre, String tipo, String? entidad, int saldo) =>
      AccountsCompanion(
        name: Value(t(nombre)),
        kind: Value(tipo),
        institution: Value(entidad),
        currency: const Value('COP'),
        openingBalanceMinor: Value(pesos(saldo)),
      );
  await db.completarBienvenida(
    nombre: 'Nathan Blackwood',
    moneda: 'COP',
    pais: 'CO',
    dias: const <int>[15, 30],
    idioma: idioma,
    cuentas: <AccountsCompanion>[
      cuenta('Cuenta de nómina', 'bank', 'Banco Andino', 2350000),
      cuenta('Efectivo', 'cash', null, 180000),
      cuenta('Ahorros', 'savings', 'Banco Andino', 6400000),
      cuenta('Tarjeta Platino', 'credit_card', 'Banco Andino', 0).copyWith(
        creditLimitMinor: Value(pesos(8000000)),
        statementDay: const Value(25),
        dueDay: const Value(10),
        annualRateBp: const Value(2890),
        handlingFeeMinor: Value(pesos(32900)),
        lastFour: const Value('9034'),
      ),
      cuenta('Billetera digital', 'digital_wallet', null, 95000),
    ],
  );
  await db.cambiarPerfil(avisosDiscretos: false);
  final Map<String, int> cuentas = <String, int>{
    for (final CuentaConSaldo c in await db.cuentas()) c.fila.name: c.fila.id,
  };
  final int nomina = cuentas[t('Cuenta de nómina')]!;
  final int efectivo = cuentas[t('Efectivo')]!;
  final int ahorros = cuentas[t('Ahorros')]!;
  final int tarjeta = cuentas[t('Tarjeta Platino')]!;
  final int billetera = cuentas[t('Billetera digital')]!;
  final Map<String?, int> cat = <String?, int>{
    for (final Categoria c in await db.select(db.categories).get()) c.systemKey: c.id,
  };

  Future<int> bolsillo(String nombre, String tipo, int meta, String icono) => db.guardarBolsillo(
    nombre: t(nombre),
    tipo: tipo,
    metaMensual: pesos(meta),
    icono: icono,
    acumula: tipo != 'spending',
  );
  final int mercado = await bolsillo('Mercado', 'spending', 900000, 'carrito');
  final int hogar = await bolsillo('Hogar y servicios', 'spending', 1450000, 'casa');
  final int transporte = await bolsillo('Transporte', 'spending', 380000, 'carro');
  final int salidas = await bolsillo('Salidas', 'spending', 300000, 'boleto');
  final int emergencias = await bolsillo('Fondo de emergencia', 'emergency', 500000, 'billetera');
  final int viaje = await bolsillo('Viaje a la playa', 'goal', 350000, 'metas');
  await db.guardarReglas(<Regla>[
    Regla(hogar, 'fixed', pesos(1450000)),
    Regla(mercado, 'fixed', pesos(900000)),
    Regla(transporte, 'fixed', pesos(380000)),
    Regla(emergencias, 'percent', 1500),
    Regla(viaje, 'percent', 1000),
    Regla(salidas, 'remainder', 0),
  ]);

  Future<void> mover(
    int cuenta,
    String tipo,
    num monto,
    int dias,
    String descripcion, {
    String? comercio,
    String? categoria,
    int? bolsillo,
    int? hacia,
    int cuotas = 1,
  }) => db.guardarMovimiento(
    TransactionsCompanion(
      accountId: Value(cuenta),
      kind: Value(tipo),
      amountMinor: Value(pesos(monto)),
      occurredOn: Value(hace(dias)),
      description: Value(t(descripcion)),
      merchant: Value(comercio == null ? null : t(comercio)),
      categoryId: Value(cat[categoria]),
      pocketId: Value(bolsillo),
      counterAccountId: Value(hacia),
      installments: Value(cuotas),
    ),
  );

  // Variación con semilla fija: la demostración sale igual cada vez.
  final Random azar = Random(7);
  final List<(int, int, int, String, String, String, int?)> gastos =
      <(int, int, int, String, String, String, int?)>[
        (1, nomina, 1150000, 'Arriendo', 'Inmobiliaria Centro', 'housing', hogar),
        (3, nomina, 186000, 'Energía', 'Luz del Valle', 'utilities', hogar),
        (4, nomina, 92000, 'Agua', 'Acueducto', 'utilities', hogar),
        (5, billetera, 79900, 'Internet hogar', 'Fibra Total', 'internet', hogar),
        (2, tarjeta, 312000, 'Mercado quincenal', 'La Cosecha', 'groceries', mercado),
        (16, tarjeta, 287000, 'Mercado quincenal', 'La Cosecha', 'groceries', mercado),
        (9, efectivo, 64000, 'Plaza de mercado', 'Plaza', 'groceries', mercado),
        (6, billetera, 120000, 'Gasolina', 'Estación Norte', 'vehicle', transporte),
        (20, billetera, 118000, 'Gasolina', 'Estación Norte', 'vehicle', transporte),
        (12, tarjeta, 96000, 'Cena', 'Restaurante Brasa', 'restaurants', salidas),
        (23, tarjeta, 54000, 'Cine', 'Cine Plaza', 'leisure', salidas),
        (26, efectivo, 38000, 'Farmacia', 'Droguería Sol', 'health', null),
      ];
  for (int mes = 5; mes >= 0; mes--) {
    final int base = mes * 30;
    for (final int n in <int>[base + 15, base]) {
      if (n < 1) continue;
      await mover(
        nomina,
        'income',
        3250000,
        n,
        'Nómina',
        comercio: 'Empresa Demo',
        categoria: 'salary',
      );
      await db.distribuirNomina(pesos(3250000));
    }
    if (mes.isEven) {
      await mover(
        nomina,
        'income',
        1200000,
        base + 9,
        'Arriendo apartamento',
        comercio: 'Inquilino',
        categoria: 'other_in',
      );
    }
    for (final (int dia, int c, int monto, String que, String donde, String clase, int? b)
        in gastos) {
      final double variacion = 1 + (azar.nextDouble() - 0.5) * 0.18 + (5 - mes) * 0.012;
      await mover(
        c,
        'expense',
        (monto * variacion / 100).round() * 100,
        base + dia,
        que,
        comercio: donde,
        categoria: clase,
        bolsillo: b,
      );
    }
    // Una fuga invisible: un cobro pequeño que se repite.
    for (final int dia in const <int>[7, 14, 21, 28]) {
      await mover(
        billetera,
        'expense',
        6900,
        base + dia,
        'Café de la oficina',
        comercio: 'Café Origen',
        categoria: 'restaurants',
      );
    }
    await mover(nomina, 'transfer', 400000, base + 18, 'Ahorro del mes', hacia: ahorros);
    await mover(nomina, 'transfer', 450000, base + 1, 'Recarga de la billetera', hacia: billetera);
    await mover(nomina, 'transfer', 150000, base + 2, 'Retiro en cajero', hacia: efectivo);
  }
  await mover(
    tarjeta,
    'expense',
    1890000,
    24,
    'Portátil',
    comercio: 'Tienda Tecno',
    categoria: 'other_out',
    cuotas: 12,
  );
  // Un cobro duplicado reciente, para que las señales tengan algo que decir.
  for (int i = 0; i < 2; i++) {
    await mover(
      tarjeta,
      'expense',
      44900,
      3,
      'StreamPlus',
      comercio: 'StreamPlus',
      categoria: 'subscriptions',
    );
  }
  await db.moverDinero(null, emergencias, pesos(2600000), nota: t('Colchón inicial'));

  Future<int> meta(
    String titulo,
    String? historia,
    int objetivo,
    int dias,
    int? bolsillo, [
    String? escena,
    String ritmo = 'monthly',
  ]) => db.guardarMeta(
    titulo: t(titulo),
    historia: historia == null ? null : t(historia),
    objetivo: pesos(objetivo),
    moneda: 'COP',
    ritmo: ritmo,
    fechaLimite: en(dias),
    bolsillo: bolsillo,
    escena: escena,
  );
  final int playa = await meta(
    'Viaje a la playa',
    'Una semana con la familia en vacaciones.',
    4800000,
    190,
    viaje,
    'travel',
  );
  await db.guardarHito(playa, t('Tiquetes'), pesos(1600000), fecha: en(60));
  await db.guardarHito(playa, t('Hotel'), pesos(2200000), fecha: en(120));
  await meta(
    'Fondo de seis meses',
    'Dormir tranquilo si algo pasa.',
    18000000,
    540,
    emergencias,
    'rainy',
  );
  await meta('Cuota inicial de vivienda', 'Dejar de pagar arriendo.', 60000000, 1460, null, 'home');
  await meta('Curso de inglés', null, 2400000, 120, null, 'study', 'weekly');
  for (final (String titulo, int precio, int prioridad, String nivel, int? dias)
      in const <(String, int, int, String, int?)>[
        ('Silla ergonómica', 890000, 1, 'need', 45),
        ('Audífonos inalámbricos', 420000, 2, 'want', 30),
        ('Bicicleta', 2300000, 3, 'want', 150),
        ('Consola de videojuegos', 2900000, 3, 'want', null),
      ]) {
    await db.guardarDeseo(
      titulo: t(titulo),
      precio: pesos(precio),
      moneda: 'COP',
      prioridad: prioridad,
      nivel: nivel,
      paraCuando: dias == null ? null : en(dias),
    );
  }

  Future<int> deuda(
    String nombre,
    String acreedor,
    String tipo,
    int capital,
    int saldo,
    int tasaBp,
    int cuota,
    int dia,
    int? plazo,
    int inicio,
  ) => db.guardarDeuda(
    DebtsCompanion(
      name: Value(t(nombre)),
      lender: Value(t(acreedor)),
      kind: Value(tipo),
      principalMinor: Value(pesos(capital)),
      balanceMinor: Value(pesos(saldo)),
      currency: const Value('COP'),
      annualRateBp: Value(tasaBp),
      minPaymentMinor: Value(pesos(cuota)),
      dueDay: Value(dia),
      termMonths: Value(plazo),
      startedOn: Value(hace(inicio)),
    ),
  );
  final int libre = await deuda(
    'Crédito de libre inversión',
    'Banco Andino',
    'loan',
    15000000,
    11420000,
    2140,
    520000,
    5,
    36,
    330,
  );
  await deuda(
    'Crédito del carro',
    'Financiera Ruta',
    'vehicle',
    32000000,
    24800000,
    1690,
    890000,
    12,
    60,
    600,
  );
  await deuda(
    'Préstamo de mi hermana',
    'Familia',
    'personal',
    1500000,
    900000,
    0,
    150000,
    28,
    null,
    120,
  );
  await db.pagarDeuda(libre, pesos(520000), extra: pesos(200000), fecha: hace(14), cuenta: nomina);
  await db.guardarCdt(
    TermDepositsCompanion(
      institution: const Value('Banco Andino'),
      principalMinor: Value(pesos(10000000)),
      currency: const Value('COP'),
      annualRateBp: const Value(1050),
      termDays: const Value(180),
      withholdingBp: const Value(400),
      openedOn: Value(hace(160)),
    ),
  );

  Future<int> inversion(String simbolo, String nombre, String tipo, String moneda) =>
      db.guardarInversion(
        simbolo: simbolo,
        nombre: nombre,
        tipo: tipo,
        moneda: moneda,
        enLinea: false,
      );
  Future<void> operar(int inv, String lado, String cantidad, String precio, int dias) =>
      db.operarInversion(
        inversion: inv,
        lado: lado,
        cantidad: cantidad,
        precio: precio,
        comision: 0,
        fecha: hace(dias),
      );
  final int fondo = await inversion('ANDX', 'Índice Andino', 'etf', 'USD');
  await operar(fondo, 'buy', '2', '455.2', 170);
  await operar(fondo, 'buy', '1.5', '492.8', 60);
  await db.fijarPrecio(fondo, aE8('521.4')!);
  final int lumen = await inversion('LUMEN', 'Lumen', 'crypto', 'USD');
  await operar(lumen, 'buy', '0.012', '61500', 140);
  await db.fijarPrecio(lumen, aE8('68900')!);
  final int cafetal = await inversion('CAFETAL', 'Cafetales del Sur', 'stock', 'COP');
  await operar(cafetal, 'buy', '40', '34200', 200);
  await operar(cafetal, 'sell', '10', '38900', 30);
  await operar(cafetal, 'dividend', '1', '42000', 20);
  await db.fijarPrecio(cafetal, aE8('37450')!);
  await db.fijarTasa('USD', 'COP', 4050);
  await db.fijarTasa('EUR', 'COP', 4420);

  final int apto = await db.guardarActivo(
    nombre: t('Apartamento Laureles'),
    tipo: 'property',
    valor: pesos(240000000),
    moneda: 'COP',
    enArriendo: true,
    adquirido: '2019-06-01',
  );
  for (int mes = 0; mes < 6; mes++) {
    await db.registrarEnActivo(apto, 'income', pesos(1200000), hace(mes * 30 + 9));
  }
  await db.registrarEnActivo(apto, 'fee', pesos(210000), hace(40), nota: t('Administración'));
  await db.registrarEnActivo(apto, 'tax', pesos(1150000), hace(100), nota: t('Predial'));
  await db.guardarActivo(
    nombre: t('Carro'),
    tipo: 'vehicle',
    valor: pesos(48000000),
    moneda: 'COP',
    enArriendo: false,
    adquirido: '2023-02-10',
  );

  Future<int> acuerdo(
    int cliente,
    String tipo,
    String descripcion,
    int total,
    int interes,
    int cuotas,
    int cada,
    int inicio,
  ) => db.crearAcuerdo(
    cliente: cliente,
    tipo: tipo,
    descripcion: t(descripcion),
    total: pesos(total),
    moneda: 'COP',
    interesBp: interes,
    cuotas: cuotas,
    cadaDias: cada,
    inicio: hace(inicio),
  );
  final int marta = await db.guardarCliente('Marta Ríos', telefono: '300 555 0101');
  final int venta = await acuerdo(marta, 'sale', 'Nevera de segunda', 1200000, 1000, 6, 30, 100);
  await db.abonar(venta, pesos(220000), hace(70));
  await db.abonar(venta, pesos(220000), hace(40));
  final int jorge = await db.guardarCliente('Jorge Peña', telefono: '301 555 0202');
  final int prestamo = await acuerdo(
    jorge,
    'loan',
    'Préstamo para el taller',
    800000,
    0,
    8,
    15,
    75,
  );
  await db.abonar(prestamo, pesos(300000), hace(45), nota: t('Pagó dos cuotas'));
  final int lucia = await db.guardarCliente('Lucía Gómez');
  await acuerdo(lucia, 'sale', 'Celular', 650000, 500, 4, 30, 10);

  final int paseo = await db.crearGrupo(t('Paseo a la laguna'), 'COP', 'trip', const <String>[
    'Ana',
    'Camilo',
    'Sofía',
  ], t('Yo'));
  final List<Integrante> gente = <Integrante>[
    for (final GrupoConCuentas g in await db.grupos())
      if (g.fila.id == paseo)
        for (final IntegranteConSaldo i in g.integrantes) i.fila,
  ];
  int persona(String? nombre) =>
      gente.firstWhere((Integrante i) => nombre == null ? i.isMe : i.name == nombre).id;
  for (final (String? quien, String que, int monto, int dias)
      in const <(String?, String, int, int)>[
        (null, 'Cabaña dos noches', 960000, 12),
        ('Ana', 'Mercado del paseo', 248000, 12),
        ('Camilo', 'Gasolina y peajes', 186000, 11),
        ('Sofía', 'Lancha', 160000, 11),
      ]) {
    await db.gastarEnGrupo(
      grupo: paseo,
      pagador: persona(quien),
      descripcion: t(que),
      monto: pesos(monto),
      fecha: hace(dias),
      entre: <int>[for (final Integrante i in gente) i.id],
    );
  }

  for (final (String nombre, int monto, String ciclo, int dias, int? prueba, int cuenta)
      in <(String, int, String, int, int?, int)>[
        ('StreamPlus', 44900, 'monthly', 4, null, tarjeta),
        ('Música Libre', 16900, 'monthly', 11, null, tarjeta),
        ('Nube de fotos', 9900, 'monthly', 19, null, billetera),
        ('Gimnasio', 119000, 'monthly', 2, null, nomina),
        ('Diseño Pro', 89000, 'monthly', 6, 5, tarjeta),
        ('Antivirus', 149000, 'yearly', 140, null, tarjeta),
      ]) {
    await db.guardarSuscripcion(
      nombre: t(nombre),
      monto: pesos(monto),
      moneda: 'COP',
      ciclo: ciclo,
      proximoCobro: en(dias),
      finPrueba: prueba == null ? null : en(prueba),
      cuenta: cuenta,
      categoria: cat['subscriptions'],
      avisarDiasAntes: 3,
    );
  }

  for (final (String producto, String unidad, List<(String, int, double, int)> precios)
      in const <(String, String, List<(String, int, double, int)>)>[
        (
          'Café molido',
          'g',
          <(String, int, double, int)>[
            ('La Cosecha', 18900, 500, 120),
            ('La Cosecha', 21400, 500, 30),
            ('Tienda Barrio', 12500, 250, 20),
            ('Mayorista', 38900, 1000, 10),
          ],
        ),
        (
          'Aceite',
          'ml',
          <(String, int, double, int)>[
            ('La Cosecha', 15900, 1000, 90),
            ('Mayorista', 42000, 3000, 15),
          ],
        ),
        (
          'Huevos',
          'unit',
          <(String, int, double, int)>[('Plaza', 16500, 30, 60), ('La Cosecha', 19800, 30, 7)],
        ),
      ]) {
    int? id;
    for (final (String tienda, int precio, double cantidad, int dias) in precios) {
      id = await db.registrarPrecio(
        producto: id,
        nombre: t(producto),
        unidad: unidad,
        tienda: tienda,
        precio: pesos(precio),
        moneda: 'COP',
        cantidad: cantidad,
        fecha: hace(dias),
      );
    }
  }
  // Tu futuro: un plan con carro y otro con viaje.
  final String mes = clave(ahora).substring(0, 7);
  for (final DecisionFutura d in <DecisionFutura>[
    decisionNueva('car', plan: 1, empieza: sumarMeses(mes, 8), ingreso: 0).con(
      precio: pesos(52000000),
      inicial: pesos(12000000),
      tasaBp: 1750,
      meses: 48,
      mensual: pesos(350000),
    ),
    decisionNueva(
      'job',
      plan: 1,
      empieza: sumarMeses(mes, 4),
      ingreso: 0,
    ).con(ingreso: pesos(9200000)),
    decisionNueva(
      'trip',
      plan: 2,
      empieza: sumarMeses(mes, 6),
      ingreso: 0,
    ).con(unico: pesos(4800000), mensual: 0, meses: 0),
  ]) {
    await db.guardarDecision(d);
  }

  // El Mostrador: una repostería pequeña.
  await db.guardarNegocio(
    Negocio(nombre: 'Dulce Nube', contacto: '300 555 0147', cuenta: billetera),
  );
  Future<int> articulo(String nombre, int precio, int? costo, String icono, [int? hay]) =>
      db.guardarArticulo(
        Articulo(
          nombre: t(nombre),
          precio: pesos(precio),
          costo: costo == null ? null : pesos(costo),
          conExistencias: hay != null,
          avisarEn: 6,
          icono: icono,
        ),
        iniciales: hay ?? 0,
      );
  final int torta = await articulo('Torta de zanahoria', 58000, 27000, 'regalo', 6);
  final int galletas = await articulo('Galletas x 6', 14000, 5200, 'cubiertos', 24);
  final int brownie = await articulo('Brownie', 6500, 2400, 'cubiertos', 30);
  final int cafe = await articulo('Café', 4000, 1100, 'corazon');
  await articulo('Domicilio', 7000, null, 'bus');
  LineaDeVenta linea(int id, String nombre, int cantidad, int precio) =>
      (articulo: id, nombre: t(nombre), cantidad: cantidad, precio: pesos(precio));
  for (final NuevaVenta v in <NuevaVenta>[
    NuevaVenta(
      lineas: <LineaDeVenta>[linea(brownie, 'Brownie', 4, 6500), linea(cafe, 'Café', 4, 4000)],
      metodo: 'cash',
      cuenta: billetera,
    ),
    NuevaVenta(
      lineas: <LineaDeVenta>[linea(torta, 'Torta de zanahoria', 1, 58000)],
      metodo: 'transfer',
      cuenta: billetera,
    ),
    NuevaVenta(
      lineas: <LineaDeVenta>[linea(galletas, 'Galletas x 6', 3, 14000)],
      metodo: 'card',
      descuento: pesos(2000),
      cuenta: billetera,
    ),
    NuevaVenta(
      lineas: <LineaDeVenta>[linea(torta, 'Torta de zanahoria', 2, 58000)],
      metodo: 'credit',
      cliente: marta,
      cuotas: 2,
    ),
  ]) {
    await db.registrarVenta(v);
  }

  await db.writeUiPreference(SuiteService.prefPublicar, '1');
  await db.writeUiPreference(SuiteService.prefMontos, '1');
}
