import 'dart:math' as math;

import 'package:drift/drift.dart';

import '../database/app_database.dart';
import 'base.dart';
import 'cuentas.dart';
import 'dinero.dart';
import 'error.dart';
import 'fechas.dart';
import 'tasas.dart';

const List<String> tiposDeBolsillo = <String>['spending', 'savings', 'emergency', 'goal'];

class BolsilloConUso {
  const BolsilloConUso(this.fila, {required this.gastadoMes, required this.promedio});

  final Bolsillo fila;

  /// Gastado este mes desde el bolsillo.
  final int gastadoMes;

  /// Promedio mensual de los tres meses anteriores.
  final int promedio;
}

/// Una parte del reparto de la nómina: `fixed` (monto), `percent` (puntos básicos) o
/// `remainder` (lo que sobre).
class Regla {
  const Regla(this.bolsillo, this.modo, this.valor);

  final int bolsillo;
  final String modo;
  final int valor;
}

/// Un bolsillo y lo que le toca.
typedef ParteDeNomina = ({int bolsillo, int monto});

/// Fijos primero, hasta agotar; luego porcentajes sobre lo que queda; y el resto al bolsillo
/// marcado. Sin uno marcado, lo que sobra queda por asignar.
List<ParteDeNomina> repartir(int total, List<Regla> reglas) {
  int queda = math.max(0, total);
  final List<ParteDeNomina> v = <ParteDeNomina>[];
  void dar(Regla r, int monto) {
    final int x = math.min(monto, queda);
    queda -= x;
    if (x > 0) v.add((bolsillo: r.bolsillo, monto: x));
  }

  for (final Regla r in reglas.where((Regla r) => r.modo == 'fixed')) {
    dar(r, r.valor);
  }
  final int base = queda;
  for (final Regla r in reglas.where((Regla r) => r.modo == 'percent')) {
    dar(r, parteBp(base, r.valor));
  }
  for (final Regla r in reglas.where((Regla r) => r.modo == 'remainder').take(1)) {
    dar(r, queda);
  }
  return v;
}

/// Un bolsillo cuya meta se aleja de lo que de verdad se gasta.
class SugerenciaBolsillo {
  const SugerenciaBolsillo(this.bolsillo, this.metaSugerida);

  final Bolsillo bolsillo;
  final int metaSugerida;
}

const String _sumaBolsillo =
    'coalesce((SELECT sum(amount_minor) FROM pocket_movements m WHERE m.pocket_id = pockets.id), 0)';

extension Bolsillos on AppDatabase {
  /// Pone en cada bolsillo la suma de sus movimientos.
  Future<void> recalcularBolsillos() => cambiar(
    'UPDATE pockets SET balance_minor = $_sumaBolsillo WHERE balance_minor IS NOT $_sumaBolsillo',
  );

  Future<int> guardarBolsillo({
    required String nombre,
    required String tipo,
    required int metaMensual,
    required String icono,
    required bool acumula,
    int? id,
  }) async {
    exigirNombre(Value<String>(nombre), 40);
    exigir(tiposDeBolsillo.contains(tipo) && icono.isNotEmpty && icono.length <= 24);
    exigirMonto(metaMensual, cero: true);
    return guardar(
      pockets,
      PocketsCompanion(
        name: Value(nombre.trim()),
        kind: Value(tipo),
        monthlyTargetMinor: Value(metaMensual),
        icon: Value(icono),
        rollover: Value(acumula),
        sortOrder: id != null
            ? const Value.absent()
            : Value(await entero('SELECT coalesce(max(sort_order), 0) + 1 FROM pockets')),
      ),
      id,
    );
  }

  Future<void> archivarBolsillo(int id, bool archivar) =>
      escribir(() => editar(pockets, PocketsCompanion(archived: Value(archivar)), id));

  Future<List<BolsilloConUso>> bolsillos() async {
    final DateTime h = hoy();
    final String mes = clave(h).substring(0, 7);
    return <BolsilloConUso>[
      for (final QueryRow r in await consulta(
        '''SELECT p.*,
              coalesce((SELECT -sum(amount_minor) FROM pocket_movements m WHERE m.pocket_id = p.id
                  AND m.reason = 'spend' AND substr(m.occurred_on, 1, 7) = ?1), 0) AS mes,
              coalesce((SELECT -sum(amount_minor) FROM pocket_movements m WHERE m.pocket_id = p.id
                  AND m.reason = 'spend' AND m.occurred_on >= ?2
                  AND substr(m.occurred_on, 1, 7) < ?1), 0) / 3 AS promedio
           FROM pockets p ORDER BY p.archived, p.sort_order, p.id''',
        <Object?>[mes, clave(DateTime(h.year, h.month - 3))],
      ))
        BolsilloConUso(
          await pockets.mapFromRow(r),
          gastadoMes: r.read<int>('mes'),
          promedio: r.read<int>('promedio'),
        ),
    ];
  }

  /// Lo que ya se gastó de los bolsillos y todavía no salió de las cuentas: los pendientes y
  /// las compras con tarjeta que aún se deben. Sin esta reserva, esa plata parecería libre
  /// hasta pagar la tarjeta.
  Future<int> _enCamino(String base) async {
    int total = await entero('''SELECT coalesce(-sum(m.amount_minor), 0) FROM pocket_movements m
         JOIN transactions t ON t.id = m.transaction_id WHERE t.pending = 1''');
    for (final QueryRow r in await consulta('''SELECT a.currency AS moneda, $saldoSql AS saldo,
            coalesce((SELECT -sum(m.amount_minor) FROM pocket_movements m
                JOIN transactions t ON t.id = m.transaction_id
                WHERE t.account_id = a.id AND t.pending = 0), 0) AS de_bolsillos
         FROM accounts a WHERE a.kind = 'credit_card' AND a.archived = 0''')) {
      // Nunca más de lo que se debe: al pagar la tarjeta la reserva desaparece.
      final int deuda =
          await convertir(math.max(0, -r.read<int>('saldo')), r.read<String>('moneda'), base) ?? 0;
      total += math.min(deuda, math.max(0, r.read<int>('de_bolsillos')));
    }
    return total;
  }

  /// Dinero de las cuentas líquidas que aún no tiene bolsillo ni está comprometido.
  Future<int> porAsignar() async {
    final String base = await moneda();
    final int liquido = await entero(
      '''SELECT coalesce(sum($saldoSql), 0) FROM accounts a WHERE a.archived = 0
           AND a.currency = ? AND a.kind IN ('cash', 'bank', 'savings', 'digital_wallet')''',
      <Object?>[base],
    );
    return liquido - await enBolsillos() - await _enCamino(base);
  }

  /// Lo que hay en los bolsillos, todos o los de un tipo.
  Future<int> enBolsillos([String? tipo]) => entero(
    '''SELECT coalesce(sum(balance_minor), 0) FROM pockets
       WHERE archived = 0 AND (?1 IS NULL OR kind = ?1)''',
    <Object?>[tipo],
  );

  Future<void> _anotar(int bolsillo, int monto, String razon, [String? nota]) => cambiar(
    '''INSERT INTO pocket_movements (pocket_id, amount_minor, occurred_on, reason, note)
       VALUES (?, ?, ?, ?, ?)''',
    <Object?>[bolsillo, monto, clave(hoy()), razon, limpio(nota)],
  );

  /// Mueve dinero entre bolsillos; `null` es «por asignar».
  Future<void> moverDinero(int? desde, int? hacia, int monto, {String? nota}) {
    exigirMonto(monto);
    exigir(desde != hacia);
    final String razon = desde == null
        ? 'assign'
        : hacia == null
        ? 'unassign'
        : 'move';
    return escribir(() async {
      if (desde != null) await _anotar(desde, -monto, razon, nota);
      if (hacia != null) await _anotar(hacia, monto, razon, nota);
      await recalcularBolsillos();
    });
  }

  Future<List<Regla>> reglasDeNomina() async => <Regla>[
    for (final QueryRow r in await consulta(
      'SELECT pocket_id, mode, value FROM payroll_rules ORDER BY sort_order, id',
    ))
      Regla(r.read<int>('pocket_id'), r.read<String>('mode'), r.read<int>('value')),
  ];

  Future<void> guardarReglas(List<Regla> reglas) {
    int suma = 0, restos = 0;
    for (final Regla r in reglas) {
      exigir(r.valor >= 0 && const <String>{'fixed', 'percent', 'remainder'}.contains(r.modo));
      if (r.modo == 'percent') suma += r.valor;
      if (r.modo == 'remainder') restos++;
    }
    exigir(suma <= 10000 && restos <= 1);
    return escribir(() async {
      await cambiar('DELETE FROM payroll_rules');
      for (int i = 0; i < reglas.length; i++) {
        await cambiar(
          'INSERT INTO payroll_rules (pocket_id, mode, value, sort_order) VALUES (?, ?, ?, ?)',
          <Object?>[reglas[i].bolsillo, reglas[i].modo, reglas[i].valor, i],
        );
      }
    });
  }

  /// Reparte un ingreso según las reglas guardadas.
  Future<List<ParteDeNomina>> distribuirNomina(int total) {
    exigirMonto(total);
    return escribir(() async {
      final List<ParteDeNomina> v = repartir(total, await reglasDeNomina());
      for (final ParteDeNomina p in v) {
        await _anotar(p.bolsillo, p.monto, 'payroll');
      }
      await recalcularBolsillos();
      return v;
    });
  }

  /// Bolsillos de gasto cuya meta se aleja más de un 15 % del promedio real.
  Future<List<SugerenciaBolsillo>> sugerenciasDeBolsillos() async {
    // Cifras redondas en la moneda de la persona: de a cien pesos, de a un dólar.
    final int paso = decimales(await moneda()) == 0 ? 10000 : 100;
    return <SugerenciaBolsillo>[
      for (final BolsilloConUso b in await bolsillos())
        if (!b.fila.archived &&
            b.fila.kind == 'spending' &&
            b.promedio > 0 &&
            (b.promedio - b.fila.monthlyTargetMinor).abs() * 100 >
                math.max(b.fila.monthlyTargetMinor, 1) * 15)
          SugerenciaBolsillo(b.fila, math.max((b.promedio + paso ~/ 2) ~/ paso * paso, paso)),
    ];
  }
}
