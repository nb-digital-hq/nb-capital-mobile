import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:nb_capital/core/dominio/base.dart';
import 'package:nb_capital/core/dominio/categorias.dart';
import 'package:nb_capital/core/dominio/fechas.dart';
import 'package:nb_capital/core/dominio/importar.dart';
import 'package:nb_capital/core/dominio/movimientos.dart';
import 'package:nb_capital/core/importar/extracto.dart';
import 'package:nb_capital/core/importar/factura.dart';
import 'package:nb_capital/core/importar/pdf.dart';

import '../dominio/base_de_prueba.dart';

const ContextoExtracto _cuenta = ContextoExtracto();
const ContextoExtracto _tarjeta = ContextoExtracto(tarjeta: true);

List<int> _montos(List<FilaCruda> v) => <int>[for (final FilaCruda f in v) f.monto];
List<int> _csv(String t, [ContextoExtracto c = _cuenta]) => _montos(leerCsv(t, c).$1);
Uint8List _bytes(String t) => utf8.encode(t);
Uint8List _muestra(String n) => File('test/importar/muestras/$n').readAsBytesSync();

void main() {
  test('lee montos en formatos de banco', () {
    const Map<String, int?> v = <String, int?>{
      '1.234.567,89': 123456789,
      '1,234,567.89': 123456789,
      r'-$ 12.000': -1200000,
      '(500.00)': -50000,
      '12.000-': -1200000,
      '45,5': 4550,
      r'US$ -45.20': -4520,
      r'$ -1.250': -125000,
      '\u221245,20': -4520,
      '45.20 DB': -4520,
      '+ 300': 30000,
      '1250.500': 125050,
      '1.250': 125000,
      'abc': null,
      // Una fecha o una hora no son un monto.
      '01/12/2026': null,
      '2026-12-01': null,
      '12:30': null,
    };
    v.forEach((String t, int? m) => expect(leerMonto(t), m, reason: t));
  });

  test('lee fechas en formatos de banco', () {
    for (final String t in <String>[
      '2026-12-01', '01/12/2026', '01-12-26', '20261201120000[-5:COT]', '1 dic 2026', //
      '01-DEC-2026', '1 de diciembre de 2026', 'Dec 1, 2026', '2026-12-01T10:30:00', //
    ]) {
      expect(leerFecha(t), DateTime(2026, 12), reason: t);
    }
    expect(leerFecha('31/02/2026'), isNull);
    expect(leerFecha('hola'), isNull);
  });

  group('CSV', () {
    test('con débito y crédito', () {
      final (List<FilaCruda> v, int malas) = leerCsv(
        'Banco X\nFecha;Descripción;Débito;Crédito;Saldo\n'
        '01/12/2026;"Netflix; plan";38.900,00;;1.000.000\n'
        '02/12/2026;Nómina;;2.500.000,00;3.500.000\nbasura;;;;\n',
        _cuenta,
      );
      expect(malas, 1);
      expect(v.first.descripcion, 'Netflix; plan');
      expect(_montos(v), <int>[-3890000, 250000000]);
    });

    test('con datos del titular y campos de varias líneas', () {
      final (List<FilaCruda> v, int malas) = leerCsv(
        'Titular;PERSONA DEMO\nFecha de corte;15/12/2026\n\n'
        'Fecha;Oficina;Descripción;Monto débito;Monto crédito;Saldo\n'
        '01/12/2026;Centro;COMPRA;45.000,00;0,00;955.000,00\n'
        '02/12/2026;Centro;"PAGO\nDE NÓMINA";0,00;2.500.000,00;3.455.000,00\n',
        _cuenta,
      );
      expect(malas, 0);
      expect(_montos(v), <int>[-4500000, 250000000]);
      expect(v[1].descripcion, 'PAGO DE NÓMINA');
    });

    test('el mes delante se reconoce por el conjunto', () {
      final List<FilaCruda> v = leerCsv(
        'Posting Date,Description,Amount,Balance\n12/03/2026,GROCERY STORE,-45.20,954.80\n'
        '12/25/2026,PAYROLL,"1,200.00","2,154.80"\n',
        _cuenta,
      ).$1;
      expect(v.first.fecha, DateTime(2026, 12, 3));
      expect(_montos(v), <int>[-4520, 120000]);
      const String corto = 'Date,Description,Amount\n03/04/2026,X,-1.00\n';
      expect(leerCsv(corto, _cuenta).$1.first.fecha, DateTime(2026, 4, 3));
      expect(
        leerCsv(corto, const ContextoExtracto(mesPrimero: true)).$1.first.fecha,
        DateTime(2026, 3, 4),
      );
    });

    test('el lado puede venir en otra columna', () {
      for (final (String cab, String d, String c) in <(String, String, String)>[
        ('Tipo', 'Débito', 'Crédito'),
        ('Débito/Crédito', 'D', 'C'),
        ('Type', 'Purchase', 'Refund'),
      ]) {
        expect(
          _csv('Fecha,Concepto,Valor,$cab\n01/12/2026,A,100.00,$d\n02/12/2026,B,50.00,$c\n'),
          <int>[-10000, 5000],
          reason: cab,
        );
      }
    });

    test('sin signo ni lado manda el saldo, en cualquier orden', () {
      const String a = '01/12/2026,A,100.00,900.00\n', b = '02/12/2026,B,40.00,860.00\n';
      const String c = '03/12/2026,C,500.00,1360.00\n', cab = 'Fecha,Detalle,Valor,Saldo\n';
      expect(_csv('$cab$a$b$c').skip(1), <int>[-4000, 50000]);
      expect(_csv('$cab$c$b$a').take(2), <int>[50000, -4000]);
    });

    test('sin cabecera se entiende por su contenido', () {
      final List<FilaCruda> v = leerCsv(
        '2026-12-01,8841,PANADERIA LA ESPIGA,-12500.00,987500.00\n'
        '2026-12-02,8842,NOMINA,2500000.00,3487500.00\n',
        _cuenta,
      ).$1;
      expect(v.first.descripcion, 'PANADERIA LA ESPIGA');
      expect(_montos(v), <int>[-1250000, 250000000]);
    });

    test('la fecha valor no se toma por el monto', () {
      for (final String cab in <String>[
        'Date,Value date,Description,Amount',
        'Booking date,Value date,Details,Amount (EUR)',
        'Fecha,Fecha valor,Descripción,Valor',
      ]) {
        final List<FilaCruda> v = leerCsv('$cab\n01/12/2026,03/12/2026,Libro,-12.50\n', _cuenta).$1;
        expect(_montos(v), <int>[-1250], reason: cab);
        expect(v.first.fecha, DateTime(2026, 12), reason: cab);
      }
    });

    test('en una tarjeta lo que va sin signo son compras', () {
      const String cab = 'Date,Description,Amount\n';
      const List<int> bien = <int>[-4520, -800, 50000];
      expect(
        _csv(
          '${cab}2026-12-01,STORE,45.20\n2026-12-02,CAFE,8.00\n2026-12-03,PAID,-500.00\n',
          _tarjeta,
        ),
        bien,
      );
      expect(
        _csv(
          '${cab}2026-12-01,STORE,-45.20\n2026-12-02,CAFE,-8.00\n2026-12-03,PAID,500.00\n',
          _tarjeta,
        ),
        bien,
      );
    });

    test('UTF-16 y Latin-1 conservan las tildes', () {
      const String t = 'Fecha;Descripción;Valor\n01/12/2026;Panadería;-5,00\n';
      final Uint8List utf16 = Uint8List.fromList(<int>[
        0xFF, 0xFE, //
        for (final int u in t.codeUnits) ...<int>[u & 0xFF, u >> 8],
      ]);
      for (final Uint8List b in <Uint8List>[_bytes(t), utf16, latin1.encode(t)]) {
        expect(leerCsv(comoTexto(b), _cuenta).$1.first.descripcion, 'Panadería');
      }
    });
  });

  test('un OFX en SGML', () {
    final (List<FilaCruda> v, int malas) = leerOfx(
      'OFXHEADER:100\n<OFX><BANKTRANLIST>\n<STMTTRN>\n<TRNTYPE>DEBIT\n<DTPOSTED>20261203\n'
      '<TRNAMT>-45000.50\n<FITID>abc1\n<NAME>Éxito &amp; Calle 80\n</STMTTRN>\n'
      '<STMTTRN><TRNTYPE>CREDIT<DTPOSTED>20261204<TRNAMT>100<FITID>abc2<MEMO>Pago recibido'
      '</STMTTRN></BANKTRANLIST></OFX>',
    );
    expect(malas, 0);
    expect(_montos(v), <int>[-4500050, 10000]);
    expect(v.first.descripcion, 'Éxito & Calle 80');
    expect(v.first.externo, 'ABC1');
    expect(v[1].descripcion, 'Pago recibido');
  });

  group('líneas de un PDF', () {
    test('valor, saldo y texto que dice que entró', () {
      final List<FilaCruda> v = leerLineas(
        'EXTRACTO\n03 DIC 2026 COMPRA EXITO CALLE 80 45.000,00 955.000,00\n'
        '05/12/2026 ABONO NOMINA 2.500.000,00\nTotal 1\n',
        _cuenta,
      );
      expect(v.first.descripcion, 'COMPRA EXITO CALLE 80');
      expect(_montos(v), <int>[-4500000, 250000000]);
    });

    test('las fechas sin año toman el del extracto', () {
      final List<FilaCruda> v = leerLineas(
        'Período: 16/12/2025 a 15/01/2026\nSALDO ANTERIOR \$ 1.000.000,00\n'
        '28 DIC 28 DIC COMPRA LA ESPIGA \$ 45.000,00 \$ 955.000,00\n'
        '02/01 TRANSF DE MARTA 200.000,00 1.155.000,00\n'
        '03 de enero de 2026 RETIRO 100.000,00 1.055.000,00\n'
        '04 ENE VITAMINA C 45.000,00 1.010.000,00\n',
        _cuenta,
      );
      expect(
        <String>[for (final FilaCruda f in v) clave(f.fecha)],
        <String>['2025-12-28', '2026-01-02', '2026-01-03', '2026-01-04'],
      );
      expect(_montos(v), <int>[-4500000, 20000000, -10000000, -4500000]);
      expect(v.first.descripcion, 'COMPRA LA ESPIGA');
      expect(v.last.descripcion, 'VITAMINA C');
    });

    test('columnas de débito, crédito y saldo', () {
      expect(
        _montos(
          leerLineas(
            '01/12/2026 COMPRA 45.000,00 0,00 955.000,00\n'
            '02/12/2026 TRASLADO 0,00 80.000,00 1.035.000,00\n'
            '03/12/2026 AJUSTE 5.000,00 CR\n',
            _cuenta,
          ),
        ),
        <int>[-4500000, 8000000, 500000],
      );
    });

    test('una tarjeta con cuotas y su pago', () {
      expect(
        _montos(
          leerLineas(
            'CORTE 28/12/2026\n03 DIC RESTAURANTE 96.000,00\n05 DIC ALMACÉN 1/12 54.000,00\n'
            '10 DIC PAGO POR PSE 500.000,00-\n',
            _tarjeta,
          ),
        ),
        <int>[-9600000, -5400000, 50000000],
      );
    });
  });

  group('PDF', () {
    void bien(Uint8List b, {String? clave, String? que}) {
      final List<FilaCruda> v = leerLineas(textoDePdf(b, clave: clave), _cuenta);
      expect(
        <String>[for (final FilaCruda f in v) f.descripcion],
        <String>['COMPRA LA ESPIGA', 'TRASLADO DE MARTA'],
        reason: que,
      );
      expect(_montos(v), <int>[-4500000, 8000000], reason: que);
    }

    test('hecho de celdas se lee por renglones, también apaisado', () {
      bien(_muestra('celdas.pdf'));
      bien(_muestra('apaisado.pdf'));
    });

    test('con los objetos comprimidos y recortado', () {
      final Uint8List b = _muestra('comprimido.pdf');
      bien(b);
      // Sin el índice del final, como queda una descarga cortada.
      bien(Uint8List.sublistView(_muestra('celdas.pdf'), 0, _muestra('celdas.pdf').length - 40));
    });

    test('con clave la pide y se abre con ella, en los cuatro cifrados', () {
      for (final String n in <String>['rc4-40', 'rc4-128', 'aes-128', 'aes-256']) {
        final Uint8List b = _muestra('$n.pdf');
        expect(() => textoDePdf(b), throwsA(isA<PdfConClave>()), reason: n);
        expect(() => textoDePdf(b, clave: 'mala'), throwsA(isA<PdfConClave>()), reason: n);
        bien(b, clave: '1020304050', que: n);
      }
    });

    test('con objetos anidados sin fin no cierra la app', () {
      final Uint8List b = _bytes(
        '%PDF-1.4\n1 0 obj\n<< /Type /Catalog /Pages 2 0 R /X ${'[' * 200000} >>\nendobj\n'
        'trailer\n<< /Root 1 0 R >>\n%%EOF\n',
      );
      expect(leerLineas(textoDePdf(b), _cuenta), isEmpty);
      expect(() => textoDePdf(_bytes('hola')), throwsFormatException);
    });
  });

  test('la categoría se sugiere por palabras enteras', () {
    expect(nombra('coffee house', 'fee'), isFalse);
    expect(nombra('epson tintas', 'eps'), isFalse);
    expect(nombra('combustibles norte', 'combustible'), isTrue);
    expect(claveSugerida('taxi libre', ingreso: false), 'transport');
    expect(claveSugerida('nomina', ingreso: true), 'salary');
    expect(claveSugerida('nada conocido', ingreso: true), 'other_in');
  });

  test('el QR de una factura y un ticket', () {
    final Factura f = leerQrDian(
      'NumFac: SETP990000002\nFecFac: 2026-12-10\nHorFac: 10:00:00-05:00\nNitFac: 900373115\n'
      'ValFac: 100000.00\nValIva: 19000.00\nValTolFac: 119000.00\nCUFE: abc123\n'
      'QRCode: https://catalogo-vpfe.dian.gov.co/document/searchqr?documentkey=abc123',
    )!;
    expect((f.total, f.iva, f.fecha, f.cufe), (11900000, 1900000, '2026-12-10', 'abc123'));
    expect(leerQrDian('hola'), isNull);
    final Factura t = leerTicket(
      'SUPERMERCADO LA ESQUINA\nNIT 900.123.456-7\nFecha: 15/11/2026 10:32\n'
      'Arroz 1kg      6.000\nSUBTOTAL      10.500\nIVA 19%        1.995\n'
      'TOTAL A PAGAR \$ 12.495\n',
    )!;
    expect((t.comercio, t.nit), ('SUPERMERCADO LA ESQUINA', '900.123.456-7'));
    expect((t.fecha, t.total, t.iva), ('2026-11-15', 1249500, 199500));
    expect(leerTicket('Hola\nSubtotal 1.000'), isNull);
  });

  group('en la base', () {
    late AppDatabase db;
    const int cuenta = 1;
    setUp(() async => db = await baseConPerfil());

    test('importar dos veces el mismo extracto no duplica', () async {
      final Uint8List b = _bytes(
        'fecha,descripcion,valor\n2026-11-01,Netflix,-38900\n2026-11-01,Netflix,-38900\n'
        '2026-11-02,Nomina,2500000\n',
      );
      final VistaPrevia v = await db.analizarExtracto(b, 'extracto.csv', cuenta);
      expect(v.filas, hasLength(3));
      List<Eleccion> todas(VistaPrevia v) => <Eleccion>[
        for (final FilaImportada f in v.filas) Eleccion(f, categoria: f.categoria),
      ];
      expect(await db.confirmarExtracto(v, todas(v)), 3);
      final VistaPrevia otra = await db.analizarExtracto(b, 'extracto.csv', cuenta);
      expect(otra.filas.every((FilaImportada f) => f.duplicada), isTrue);
      expect(await db.confirmarExtracto(otra, todas(otra)), 0);
      expect(v.filas.first.categoria, await db.categoriaPorClave('subscriptions'));
    });

    test('la huella es la misma que calcula el escritorio', () {
      expect(
        huellaDeMovimiento('2026-11-01', -3890000, ' NETFLIX ', 0),
        'a76de2554b9c971ceb0f16b429e6d31e',
      );
    });

    test('lo que ya se anotó a mano se reconoce una sola vez', () async {
      await db.guardarMovimiento(
        movimientoNuevo(
          1850000,
          fecha: '2026-12-01',
        ).copyWith(description: const Value<String>('Café con Marta')),
      );
      final VistaPrevia v = await db.analizarExtracto(
        _bytes(
          'Fecha,Descripcion,Valor\n2026-12-03,CAFETALES,-18500.00\n'
          '2026-12-03,CAFETALES,-18500.00\n2026-12-09,CAFETALES,-18500.00\n'
          '2026-12-01,ABONO,18500.00\n',
        ),
        'x.csv',
        cuenta,
      );
      expect(
        <String?>[for (final FilaImportada f in v.filas) f.anotada],
        <String?>['Café con Marta', null, null, null],
      );
    });

    test('un banco que repite el identificador no pierde movimientos', () async {
      String fila(String n) =>
          '<STMTTRN><DTPOSTED>20261203<TRNAMT>-10.00<FITID>0<NAME>$n</STMTTRN>';
      final VistaPrevia v = await db.analizarExtracto(
        _bytes('<OFX>${fila('Pan')}${fila('Taxi')}</OFX>'),
        'x.ofx',
        cuenta,
      );
      expect(v.filas[0].huella, isNot(v.filas[1].huella));
    });

    test('al invertir un signo no queda la categoría del otro tipo', () async {
      final VistaPrevia v = await db.analizarExtracto(
        _bytes('fecha,descripcion,valor\n2026-11-01,Netflix,-38900\n'),
        'x.csv',
        cuenta,
      );
      await db.confirmarExtracto(v, <Eleccion>[
        Eleccion(v.filas.first, categoria: v.filas.first.categoria, invertir: true),
      ]);
      final QueryRow r = (await db.una('SELECT kind, category_id FROM transactions'))!;
      expect(r.read<String>('kind'), 'income');
      expect(r.readNullable<int>('category_id'), isNull);
    });

    test('un archivo sin movimientos se explica y un PDF pide su clave', () async {
      await expectLater(
        db.analizarExtracto(_bytes('hola'), 'x.csv', cuenta),
        falla(CodigoError.archivoIlegible),
      );
      await expectLater(
        db.analizarExtracto(_muestra('aes-256.pdf'), 'x.pdf', cuenta),
        falla(CodigoError.pideClave),
      );
      expect(
        (await db.analizarExtracto(
          _muestra('aes-256.pdf'),
          'x.pdf',
          cuenta,
          clavePdf: '1020304050',
        )).filas,
        hasLength(2),
      );
    });
  });
}
