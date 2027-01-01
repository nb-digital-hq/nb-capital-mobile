import 'package:drift/drift.dart';

import '../database/app_database.dart';
import 'base.dart';
import 'dinero.dart';
import 'error.dart';
import 'fechas.dart';
import 'movimientos.dart';

/// El Mostrador: para quien vende. Las mismas reglas de `mostrador.rs` en el escritorio.
///
/// Las existencias no se guardan en ninguna parte: son lo que entró menos lo vendido. Así el
/// teléfono y el PC pueden vender a la vez sin pisarse la cuenta.
const List<String> metodosDePago = <String>['cash', 'transfer', 'card', 'credit'];
const int cantidadMaxima = 100000;
const int lineasMaximas = 60;

/// Lo que cabe en una imagen que viaja al otro equipo, ya como texto.
const int imagenPequenaMaxima = 48 * 1024;
final RegExp _imagen = RegExp(r'^data:image/(webp|jpeg|png);base64,[A-Za-z0-9+/=]+$');

/// Si una foto pequeña se puede guardar y sincronizar.
bool imagenPequenaOk(String? i) =>
    i == null || i.length <= imagenPequenaMaxima && _imagen.hasMatch(i);

const String _existencias =
    '''coalesce((SELECT sum(quantity) FROM shop_stock_entries e WHERE e.product_id = p.id), 0)
    - coalesce((SELECT sum(i.quantity) FROM shop_sale_items i JOIN shop_sales s ON s.id = i.sale_id
                WHERE i.product_id = p.id AND s.voided_at IS NULL), 0)''';

class Negocio {
  const Negocio({required this.nombre, this.contacto, this.logo, this.cuenta});

  final String nombre;

  /// Teléfono, dirección o lo que se quiera en el recibo.
  final String? contacto;

  /// `data:` de una imagen pequeña.
  final String? logo;

  /// A dónde entra el dinero de las ventas de contado.
  final int? cuenta;
}

class Articulo {
  const Articulo({
    required this.nombre,
    required this.precio,
    this.id = 0,
    this.costo,
    this.moneda = 'COP',
    this.conExistencias = false,
    this.existencias = 0,
    this.avisarEn = 0,
    this.foto,
    this.icono = 'etiqueta',
    this.archivado = false,
    this.vendidos30d = 0,
  });

  final int id;
  final String nombre;
  final int precio;
  final int? costo;
  final String moneda;

  /// Si se cuenta cuántos quedan.
  final bool conExistencias;
  final int existencias;

  /// Avisar cuando queden estos o menos.
  final int avisarEn;
  final String? foto;
  final String icono;
  final bool archivado;
  final int vendidos30d;

  bool get quedaPoco => conExistencias && existencias <= avisarEn;
}

/// Lo que se vende. Sin [articulo], algo suelto que no está en el catálogo.
typedef LineaDeVenta = ({int? articulo, String nombre, int cantidad, int precio});

class NuevaVenta {
  const NuevaVenta({
    required this.lineas,
    required this.metodo,
    this.descuento = 0,
    this.cuenta,
    this.cliente,
    this.cuotas = 1,
    this.cadaDias = 30,
    this.nota,
  });

  final List<LineaDeVenta> lineas;

  /// `cash`, `transfer`, `card` o `credit` (fiado).
  final String metodo;
  final int descuento;

  /// La cuenta a la que entra. `null` deja la venta sin movimiento.
  final int? cuenta;

  /// Quién compra. En una venta fiada hace falta.
  final int? cliente;
  final int cuotas;
  final int cadaDias;
  final String? nota;
}

class Venta {
  const Venta({
    required this.id,
    required this.cuando,
    required this.moneda,
    required this.total,
    required this.descuento,
    required this.metodo,
    required this.cliente,
    required this.nota,
    required this.anulada,
    required this.lineas,
  });

  final int id;

  /// `AAAA-MM-DDTHH:MM:SS.mmm ±HH:MM`, en la hora de quien vendió.
  final String cuando;
  final String moneda;
  final int total;
  final int descuento;
  final String metodo;
  final String? cliente;
  final String? nota;
  final bool anulada;
  final List<LineaDeVenta> lineas;
}

/// Lo que dejó un artículo. Sin ganancia si alguna de sus ventas no tenía costo.
typedef GananciaDeArticulo = ({String nombre, int cantidad, int vendido, int? ganancia});

class ResumenDeVentas {
  const ResumenDeVentas({
    required this.ventas,
    required this.total,
    required this.ganancia,
    required this.sinCosto,
    required this.articulos,
  });

  final int ventas;
  final int total;
  final int ganancia;

  /// Unidades vendidas sin costo anotado: la ganancia no las cuenta.
  final int sinCosto;
  final List<GananciaDeArticulo> articulos;
}

class Caja {
  const Caja({
    required this.dia,
    required this.ventas,
    required this.total,
    required this.efectivo,
    required this.transferencias,
    required this.tarjetas,
    required this.fiado,
    required this.base,
    this.contado,
    this.nota,
  });

  final String dia;
  final int ventas;
  final int total;
  final int efectivo;
  final int transferencias;
  final int tarjetas;
  final int fiado;

  /// Con lo que se empezó: lo último que se contó, si no se ha cerrado este día.
  final int base;

  /// Lo contado al cerrar; `null` si aún no se cierra.
  final int? contado;
  final String? nota;

  int get esperado => base + efectivo;
}

bool _texto(String? t, int maximo) {
  final String s = (t ?? '').trim();
  return s.isNotEmpty &&
      s.runes.length <= maximo &&
      !s.runes.any((int c) => (c < 32 || c >= 127 && c < 160) && c != 10);
}

bool _opcional(String? t, int maximo) => limpio(t) == null || _texto(t, maximo);
bool _cantidad(int n) => n >= 0 && n <= cantidadMaxima;

/// Lo que se cobra: la suma de las líneas menos el descuento.
int totalDeVenta(NuevaVenta v) {
  int suma = 0;
  for (final LineaDeVenta l in v.lineas) {
    exigir(
      l.cantidad >= 1 && _cantidad(l.cantidad) && montoValido(l.precio) && _texto(l.nombre, 60),
    );
    // Dentro de 64 bits: 100.000 unidades por el monto máximo se comprueba antes.
    exigir(l.precio == 0 || l.cantidad <= montoMaximo ~/ l.precio);
    suma += l.cantidad * l.precio;
    exigir(suma <= montoMaximo);
  }
  exigir(v.descuento >= 0 && suma - v.descuento > 0);
  return suma - v.descuento;
}

/// «2 × Pan, Café»: lo que se ve en Movimientos o en El Cuaderno.
String descripcionDeVenta(NuevaVenta v) {
  final String t = <String>[
    for (final LineaDeVenta l in v.lineas)
      l.cantidad == 1 ? l.nombre.trim() : '${l.cantidad} × ${l.nombre.trim()}',
  ].join(', ');
  return t.runes.length <= 118 ? t : '${String.fromCharCodes(t.runes.take(117))}…';
}

extension Mostrador on AppDatabase {
  Future<Negocio?> negocio() async {
    final QueryRow? r = await una('SELECT * FROM shop_profiles ORDER BY id LIMIT 1');
    return r == null
        ? null
        : Negocio(
            nombre: r.read<String>('name'),
            contacto: r.read<String?>('contact'),
            logo: r.read<String?>('logo'),
            cuenta: r.read<int?>('account_id'),
          );
  }

  Future<void> guardarNegocio(Negocio n) {
    exigir(_texto(n.nombre, 60) && _opcional(n.contacto, 160) && imagenPequenaOk(n.logo));
    return escribir(() async {
      final List<Object?> valores = <Object?>[
        n.nombre.trim(),
        limpio(n.contacto),
        n.logo,
        n.cuenta,
      ];
      await cambiar(
        await negocio() != null
            ? 'UPDATE shop_profiles SET name = ?, contact = ?, logo = ?, account_id = ?'
            : '''INSERT INTO shop_profiles (name, contact, logo, account_id, currency)
                 VALUES (?, ?, ?, ?, ?)''',
        <Object?>[...valores, if (await negocio() == null) await moneda()],
      );
    });
  }

  /// La moneda en la que vende: la que tenía al empezar, o la del perfil.
  Future<String> monedaDelNegocio() async =>
      (await una('SELECT currency FROM shop_profiles ORDER BY id LIMIT 1'))
          ?.read<String>('currency') ??
      await moneda();

  /// El catálogo; lo que más sale va primero.
  Future<List<Articulo>> articulos() async => <Articulo>[
    for (final QueryRow r in await consulta(
      '''SELECT p.*, $_existencias AS existencias,
            coalesce((SELECT sum(i.quantity) FROM shop_sale_items i JOIN shop_sales s
                          ON s.id = i.sale_id
                      WHERE i.product_id = p.id AND s.voided_at IS NULL AND s.sold_at >= ?), 0)
                AS vendidos
         FROM shop_products p ORDER BY p.archived, vendidos DESC, p.name COLLATE NOCASE''',
      <Object?>[clave(masDias(hoy(), -30))],
    ))
      Articulo(
        id: r.read<int>('id'),
        nombre: r.read<String>('name'),
        precio: r.read<int>('price_minor'),
        costo: r.read<int?>('cost_minor'),
        moneda: r.read<String>('currency'),
        conExistencias: r.read<bool>('tracks_stock'),
        existencias: r.read<int>('existencias'),
        avisarEn: r.read<int>('low_stock'),
        foto: r.read<String?>('photo'),
        icono: r.read<String>('icon'),
        archivado: r.read<bool>('archived'),
        vendidos30d: r.read<int>('vendidos'),
      ),
  ];

  /// Crea un artículo con los [iniciales] que ya haya, o cambia el de su id.
  Future<int> guardarArticulo(Articulo a, {int iniciales = 0}) {
    exigir(
      _texto(a.nombre, 60) &&
          montoValido(a.precio) &&
          a.precio > 0 &&
          (a.costo == null || montoValido(a.costo!)) &&
          _cantidad(a.avisarEn) &&
          _cantidad(iniciales) &&
          _texto(a.icono, 30) &&
          imagenPequenaOk(a.foto),
    );
    return escribir(() async {
      final List<Object?> valores = <Object?>[
        a.nombre.trim(),
        a.precio,
        a.costo,
        if (a.conExistencias) 1 else 0,
        a.avisarEn,
        a.foto,
        a.icono,
      ];
      if (a.id != 0) {
        await _exigirArticulo(a.id);
        await cambiar(
          '''UPDATE shop_products SET name = ?, price_minor = ?, cost_minor = ?, tracks_stock = ?,
                low_stock = ?, photo = ?, icon = ? WHERE id = ?''',
          <Object?>[...valores, a.id],
        );
        return a.id;
      }
      await cambiar(
        '''INSERT INTO shop_products (name, price_minor, cost_minor, tracks_stock, low_stock, photo,
              icon, currency) VALUES (?, ?, ?, ?, ?, ?, ?, ?)''',
        <Object?>[...valores, await monedaDelNegocio()],
      );
      final int id = await entero('SELECT last_insert_rowid()');
      if (a.conExistencias && iniciales > 0) await _entrar(id, iniciales, a.costo, null);
      return id;
    });
  }

  Future<void> _exigirArticulo(int id, {bool conExistencias = false}) async {
    if (await una(
          'SELECT 1 FROM shop_products WHERE id = ? AND (tracks_stock = 1 OR ? = 0)',
          <Object?>[id, if (conExistencias) 1 else 0],
        ) ==
        null) {
      throw const ErrorCapital(CodigoError.noExiste);
    }
  }

  /// Lo quita del mostrador sin perder sus ventas.
  Future<void> archivarArticulo(int id, bool archivar) => escribir(() async {
    await _exigirArticulo(id);
    await cambiar('UPDATE shop_products SET archived = ? WHERE id = ?', <Object?>[
      if (archivar) 1 else 0,
      id,
    ]);
  });

  Future<void> _entrar(int articulo, int cantidad, int? costo, String? nota) => cambiar(
    '''INSERT INTO shop_stock_entries (product_id, quantity, unit_cost_minor, occurred_on, note)
       VALUES (?, ?, ?, ?, ?)''',
    <Object?>[articulo, cantidad, costo, clave(hoy()), limpio(nota)],
  );

  /// Entra mercancía (positiva) o se corrige la cuenta (negativa: rota, perdida). Un costo
  /// nuevo pasa a ser el del artículo.
  Future<void> registrarEntrada(int articulo, int cantidad, {int? costo, String? nota}) {
    exigir(
      cantidad != 0 &&
          cantidad.abs() <= cantidadMaxima &&
          (costo == null || montoValido(costo)) &&
          _opcional(nota, 120),
    );
    return escribir(() async {
      await _exigirArticulo(articulo, conExistencias: true);
      await _entrar(articulo, cantidad, costo, nota);
      if (costo != null && cantidad > 0) {
        await cambiar('UPDATE shop_products SET cost_minor = ? WHERE id = ?', <Object?>[
          costo,
          articulo,
        ]);
      }
    });
  }

  /// Registra una venta con todo lo que arrastra: el ingreso si es de contado, o el acuerdo
  /// de El Cuaderno si es fiada. O entra todo o no entra nada.
  Future<int> registrarVenta(NuevaVenta v) {
    final bool fiada = v.metodo == 'credit';
    exigir(
      v.lineas.isNotEmpty &&
          v.lineas.length <= lineasMaximas &&
          metodosDePago.contains(v.metodo) &&
          (!fiada ||
              v.cliente != null &&
                  v.cuotas >= 1 &&
                  v.cuotas <= 120 &&
                  v.cadaDias >= 1 &&
                  v.cadaDias <= 366) &&
          _opcional(v.nota, 200),
    );
    final int total = totalDeVenta(v);
    return escribir(() async {
      final String m = await monedaDelNegocio();
      final String dia = clave(hoy());
      if (v.cliente != null &&
          await una('SELECT 1 FROM notebook_clients WHERE id = ?', <Object?>[v.cliente]) == null) {
        throw const ErrorCapital(CodigoError.noExiste);
      }
      int? movimiento;
      int? acuerdo;
      if (fiada) {
        await cambiar(
          '''INSERT INTO notebook_deals (client_id, kind, description, total_minor, currency,
                interest_bp, installments, frequency_days, start_on)
             VALUES (?, 'sale', ?, ?, ?, 0, ?, ?, ?)''',
          <Object?>[v.cliente, descripcionDeVenta(v), total, m, v.cuotas, v.cadaDias, dia],
        );
        acuerdo = await entero('SELECT last_insert_rowid()');
      } else if (v.cuenta case final int cuenta) {
        final QueryRow? ventas = await una("SELECT id FROM categories WHERE system_key = 'sales'");
        movimiento = await insertarMovimiento(
          TransactionsCompanion.insert(
            accountId: cuenta,
            kind: 'income',
            amountMinor: await enMonedaDeCuenta(total, m, cuenta),
            currency: m,
            occurredOn: dia,
            description: Value(descripcionDeVenta(v)),
            categoryId: Value(ventas?.read<int>('id')),
          ),
        );
      }
      await cambiar(
        '''INSERT INTO shop_sales (sold_at, currency, total_minor, discount_minor, method, client_id,
              deal_id, transaction_id, note) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)''',
        <Object?>[
          textoHora(ahora()),
          m,
          total,
          v.descuento,
          v.metodo,
          v.cliente,
          acuerdo,
          movimiento,
          limpio(v.nota),
        ],
      );
      final int venta = await entero('SELECT last_insert_rowid()');
      for (final LineaDeVenta l in v.lineas) {
        int? costo;
        if (l.articulo case final int a) {
          await _exigirArticulo(a);
          costo = (await una('SELECT cost_minor FROM shop_products WHERE id = ?', <Object?>[
            a,
          ]))?.read<int?>('cost_minor');
        }
        await cambiar(
          '''INSERT INTO shop_sale_items (sale_id, product_id, name, quantity, unit_price_minor,
                unit_cost_minor) VALUES (?, ?, ?, ?, ?, ?)''',
          <Object?>[venta, l.articulo, l.nombre.trim(), l.cantidad, l.precio, costo],
        );
      }
      return venta;
    });
  }

  /// Anula una venta: se va su ingreso o su acuerdo y vuelve la mercancía. La venta se queda,
  /// tachada. Una fiada que ya recibió abonos se resuelve antes en El Cuaderno.
  Future<void> anularVenta(int id) => escribir(() async {
    final QueryRow? r = await una(
      'SELECT transaction_id, deal_id FROM shop_sales WHERE id = ? AND voided_at IS NULL',
      <Object?>[id],
    );
    if (r == null) throw const ErrorCapital(CodigoError.noExiste);
    if (r.read<int?>('deal_id') case final int acuerdo) {
      exigir(
        await entero('SELECT count(*) FROM notebook_payments WHERE deal_id = ?', <Object?>[
              acuerdo,
            ]) ==
            0,
      );
      await cambiar('DELETE FROM notebook_deals WHERE id = ?', <Object?>[acuerdo]);
    }
    if (r.read<int?>('transaction_id') case final int m) await quitarMovimientos(<int>[m]);
    await cambiar('UPDATE shop_sales SET voided_at = ? WHERE id = ?', <Object?>[
      textoHora(ahora()),
      id,
    ]);
  });

  List<Object?> _rango(String desde, String hasta) {
    exigir(deClave(desde) != null && deClave(hasta) != null && desde.compareTo(hasta) <= 0);
    return <Object?>[desde, '${hasta}T99'];
  }

  /// Las ventas entre dos días, de la más nueva a la más vieja.
  Future<List<Venta>> ventas(String desde, String hasta) async {
    final List<Object?> rango = _rango(desde, hasta);
    final Map<int, List<LineaDeVenta>> lineas = <int, List<LineaDeVenta>>{};
    for (final QueryRow r in await consulta(
      '''SELECT i.* FROM shop_sale_items i JOIN shop_sales s ON s.id = i.sale_id
         WHERE s.sold_at BETWEEN ? AND ? ORDER BY i.id''',
      rango,
    )) {
      (lineas[r.read<int>('sale_id')] ??= <LineaDeVenta>[]).add((
        articulo: r.read<int?>('product_id'),
        nombre: r.read<String>('name'),
        cantidad: r.read<int>('quantity'),
        precio: r.read<int>('unit_price_minor'),
      ));
    }
    return <Venta>[
      for (final QueryRow r in await consulta('''SELECT s.*, c.name AS cliente FROM shop_sales s
           LEFT JOIN notebook_clients c ON c.id = s.client_id
           WHERE s.sold_at BETWEEN ? AND ? ORDER BY s.sold_at DESC, s.id DESC LIMIT 500''', rango))
        Venta(
          id: r.read<int>('id'),
          cuando: r.read<String>('sold_at'),
          moneda: r.read<String>('currency'),
          total: r.read<int>('total_minor'),
          descuento: r.read<int>('discount_minor'),
          metodo: r.read<String>('method'),
          cliente: r.read<String?>('cliente'),
          nota: r.read<String?>('note'),
          anulada: r.read<String?>('voided_at') != null,
          lineas: lineas[r.read<int>('id')] ?? const <LineaDeVenta>[],
        ),
    ];
  }

  /// Cuánto se vendió y qué dejó cada artículo. El descuento de una venta se resta de la
  /// ganancia de todo, no de un artículo.
  Future<ResumenDeVentas> resumenDeVentas(String desde, String hasta) async {
    final List<Object?> rango = _rango(desde, hasta);
    final QueryRow t = (await una('''SELECT count(*) AS n, coalesce(sum(total_minor), 0) AS total,
            coalesce(sum(discount_minor), 0) AS descuentos
         FROM shop_sales WHERE voided_at IS NULL AND sold_at BETWEEN ? AND ?''', rango))!;
    int ganancia = -t.read<int>('descuentos');
    int sinCosto = 0;
    final List<GananciaDeArticulo> v = <GananciaDeArticulo>[];
    for (final QueryRow r in await consulta(
      '''SELECT coalesce(max(p.name), max(i.name)) AS nombre, sum(i.quantity) AS cantidad,
            sum(i.quantity * i.unit_price_minor) AS vendido,
            coalesce(sum(i.quantity * (i.unit_price_minor - i.unit_cost_minor)), 0) AS ganancia,
            sum(CASE WHEN i.unit_cost_minor IS NULL THEN i.quantity ELSE 0 END) AS sin_costo
         FROM shop_sale_items i JOIN shop_sales s ON s.id = i.sale_id
         LEFT JOIN shop_products p ON p.id = i.product_id
         WHERE s.voided_at IS NULL AND s.sold_at BETWEEN ? AND ?
         GROUP BY coalesce('p' || i.product_id, lower(i.name)) ORDER BY 3 DESC LIMIT 200''',
      rango,
    )) {
      final int g = r.read<int>('ganancia');
      final int s = r.read<int>('sin_costo');
      ganancia += g;
      sinCosto += s;
      v.add((
        nombre: r.read<String>('nombre'),
        cantidad: r.read<int>('cantidad'),
        vendido: r.read<int>('vendido'),
        ganancia: s == 0 ? g : null,
      ));
    }
    return ResumenDeVentas(
      ventas: t.read<int>('n'),
      total: t.read<int>('total'),
      ganancia: ganancia,
      sinCosto: sinCosto,
      articulos: v,
    );
  }

  Future<Caja> caja(String dia) async {
    final List<Object?> rango = _rango(dia, dia);
    final QueryRow? cierre = await una('SELECT * FROM shop_day_closes WHERE day = ?', <Object?>[
      dia,
    ]);
    final QueryRow r = (await una('''SELECT count(*) AS n, coalesce(sum(total_minor), 0) AS total,
            coalesce(sum(CASE method WHEN 'cash' THEN total_minor END), 0) AS efectivo,
            coalesce(sum(CASE method WHEN 'transfer' THEN total_minor END), 0) AS transferencias,
            coalesce(sum(CASE method WHEN 'card' THEN total_minor END), 0) AS tarjetas,
            coalesce(sum(CASE method WHEN 'credit' THEN total_minor END), 0) AS fiado
         FROM shop_sales WHERE voided_at IS NULL AND sold_at BETWEEN ? AND ?''', rango))!;
    return Caja(
      dia: dia,
      ventas: r.read<int>('n'),
      total: r.read<int>('total'),
      efectivo: r.read<int>('efectivo'),
      transferencias: r.read<int>('transferencias'),
      tarjetas: r.read<int>('tarjetas'),
      fiado: r.read<int>('fiado'),
      base:
          cierre?.read<int>('opening_minor') ??
          await entero(
            'SELECT counted_minor FROM shop_day_closes WHERE day < ? ORDER BY day DESC LIMIT 1',
            <Object?>[dia],
          ),
      contado: cierre?.read<int>('counted_minor'),
      nota: cierre?.read<String?>('note'),
    );
  }

  /// Cierra la caja de un día, o corrige un cierre anterior.
  Future<void> cerrarCaja(String dia, {required int base, required int contado, String? nota}) {
    exigir(montoValido(base) && montoValido(contado) && _opcional(nota, 200));
    return escribir(() async {
      final int esperado = base + (await caja(dia)).efectivo;
      await cambiar(
        '''INSERT INTO shop_day_closes (day, currency, opening_minor, expected_minor, counted_minor,
              note, closed_at) VALUES (?, ?, ?, ?, ?, ?, ?)
           ON CONFLICT (day) DO UPDATE SET opening_minor = excluded.opening_minor,
              expected_minor = excluded.expected_minor, counted_minor = excluded.counted_minor,
              note = excluded.note, closed_at = excluded.closed_at''',
        <Object?>[
          dia,
          await monedaDelNegocio(),
          base,
          esperado,
          contado,
          limpio(nota),
          textoHora(ahora()),
        ],
      );
    });
  }
}
