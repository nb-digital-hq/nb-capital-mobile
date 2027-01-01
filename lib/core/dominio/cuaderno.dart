import 'dart:math' as math;

import 'package:drift/drift.dart';

import '../database/app_database.dart';
import 'base.dart';
import 'dinero.dart';
import 'error.dart';
import 'fechas.dart';

/// Una cuota del calendario, con lo ya pagado de ella.
class Cuota {
  const Cuota(this.numero, this.fecha, this.monto, this.pagado);

  final int numero;
  final String fecha;
  final int monto;
  final int pagado;

  bool get pendiente => pagado < monto;
  int get falta => monto - pagado;
}

/// El calendario se calcula, no se guarda: los abonos se aplican a las cuotas en orden y la
/// última absorbe el redondeo.
List<Cuota> calendario(int aCobrar, int cuotas, int cadaDias, DateTime inicio, int pagado) {
  final int n = math.max(cuotas, 1);
  final int base = aCobrar ~/ n;
  int queda = pagado;
  return <Cuota>[
    for (int i = 0; i < n; i++)
      () {
        final int monto = i == n - 1 ? aCobrar - base * (n - 1) : base;
        final int suyo = queda.clamp(0, monto);
        queda -= suyo;
        return Cuota(i + 1, clave(masDias(inicio, i * cadaDias)), monto, suyo);
      }(),
  ];
}

/// El total más un interés simple en puntos básicos.
int conInteres(int total, int interesBp) => total + parteBp(total, interesBp);

class AcuerdoConAbonos {
  AcuerdoConAbonos(this.fila, this.cliente, this.abonos)
    : aCobrar = conInteres(fila.totalMinor, fila.interestBp),
      pagado = abonos.fold(0, (int s, Abono a) => s + a.amountMinor);

  final Acuerdo fila;
  final String cliente;
  final List<Abono> abonos;

  /// El total con interés.
  final int aCobrar;
  final int pagado;

  int get saldo => aCobrar - pagado;
  bool get cerrado => fila.closedAt != null;

  late final List<Cuota> cuotas = calendario(
    aCobrar,
    fila.installments,
    fila.frequencyDays,
    deClave(fila.startOn) ?? hoy(),
    pagado,
  );

  /// La primera cuota sin pagar.
  Cuota? get proxima => cuotas.where((Cuota c) => c.pendiente).firstOrNull;

  int vencidas(String hoy) =>
      cuotas.where((Cuota c) => c.pendiente && c.fecha.compareTo(hoy) < 0).length;
}

class ClienteConSaldo {
  const ClienteConSaldo(this.fila, this.saldos, this.vencidas);

  final Cliente fila;

  /// Lo que debe en sus acuerdos abiertos, por moneda: pesos y dólares no se suman.
  final Map<String, int> saldos;
  final int vencidas;
}

extension Cuaderno on AppDatabase {
  /// Los acuerdos, de un cliente o de todos; los abiertos primero.
  Future<List<AcuerdoConAbonos>> acuerdos({int? cliente}) async {
    final Map<int, List<Abono>> abonos = <int, List<Abono>>{};
    for (final QueryRow r in await consulta(
      'SELECT * FROM notebook_payments ORDER BY paid_on, id',
    )) {
      final Abono a = await notebookPayments.mapFromRow(r);
      (abonos[a.dealId] ??= <Abono>[]).add(a);
    }
    return <AcuerdoConAbonos>[
      for (final QueryRow r in await consulta(
        '''SELECT d.*, c.name AS cliente FROM notebook_deals d
           JOIN notebook_clients c ON c.id = d.client_id WHERE (?1 IS NULL OR d.client_id = ?1)
           ORDER BY d.closed_at IS NOT NULL, d.start_on DESC, d.id DESC''',
        <Object?>[cliente],
      ))
        () {
          final Acuerdo a = notebookDeals.map(r.data);
          return AcuerdoConAbonos(a, r.read<String>('cliente'), abonos[a.id] ?? const <Abono>[]);
        }(),
    ];
  }

  Future<List<ClienteConSaldo>> clientes() async {
    final String h = clave(hoy());
    final List<AcuerdoConAbonos> todos = await acuerdos();
    return <ClienteConSaldo>[
      for (final QueryRow r in await consulta(
        'SELECT * FROM notebook_clients ORDER BY archived, name COLLATE NOCASE, id',
      ))
        () {
          final Cliente c = notebookClients.map(r.data);
          final Map<String, int> saldos = <String, int>{};
          int vencidas = 0;
          for (final AcuerdoConAbonos a in todos) {
            if (a.fila.clientId != c.id || a.cerrado) continue;
            saldos[a.fila.currency] = (saldos[a.fila.currency] ?? 0) + a.saldo;
            vencidas += a.vencidas(h);
          }
          return ClienteConSaldo(c, saldos, vencidas);
        }(),
    ];
  }

  Future<int> guardarCliente(String nombre, {String? telefono, String? notas, int? id}) {
    exigirNombre(Value<String>(nombre), 60);
    final String? tel = limpio(telefono);
    exigir(tel == null || RegExp(r'^[0-9 +()-]{1,24}$').hasMatch(tel));
    return guardar(
      notebookClients,
      NotebookClientsCompanion(
        name: Value(nombre.trim()),
        phone: Value(tel),
        notes: Value(limpio(notas)),
      ),
      id,
    );
  }

  Future<void> archivarCliente(int id, bool archivar) => escribir(
    () => editar(notebookClients, NotebookClientsCompanion(archived: Value(archivar)), id),
  );

  Future<int> crearAcuerdo({
    required int cliente,
    required String tipo,
    required String descripcion,
    required int total,
    required String moneda,
    required int interesBp,
    required int cuotas,
    required int cadaDias,
    required String inicio,
  }) {
    exigirNombre(Value<String>(descripcion), 120);
    exigirMonto(total);
    exigir(
      (tipo == 'loan' || tipo == 'sale') &&
          monedaValida(moneda) &&
          interesBp >= 0 &&
          interesBp <= 100000 &&
          cuotas >= 1 &&
          cuotas <= 120 &&
          cadaDias >= 1 &&
          cadaDias <= 366 &&
          deClave(inicio) != null,
    );
    return guardar(
      notebookDeals,
      NotebookDealsCompanion.insert(
        clientId: cliente,
        kind: tipo,
        description: descripcion.trim(),
        totalMinor: total,
        currency: moneda,
        interestBp: Value(interesBp),
        installments: Value(cuotas),
        frequencyDays: Value(cadaDias),
        startOn: inicio,
      ),
      null,
    );
  }

  Future<void> borrarAcuerdo(int id) => borrarDe(notebookDeals, id);

  Future<void> _actualizarCierre(int acuerdo) async {
    final QueryRow r =
        await una(
          '''SELECT total_minor, interest_bp, closed_at,
                coalesce((SELECT sum(amount_minor) FROM notebook_payments WHERE deal_id = d.id), 0)
                    AS pagado
             FROM notebook_deals d WHERE id = ?''',
          <Object?>[acuerdo],
        ) ??
        (throw const ErrorCapital(CodigoError.noExiste));
    final bool saldado =
        r.read<int>('pagado') >= conInteres(r.read<int>('total_minor'), r.read<int>('interest_bp'));
    await editar(
      notebookDeals,
      NotebookDealsCompanion(
        closedAt: Value(saldado ? r.read<String?>('closed_at') ?? textoHora(ahora()) : null),
      ),
      acuerdo,
    );
  }

  /// Registra un abono y cierra el acuerdo si queda saldado.
  Future<void> abonar(int acuerdo, int monto, String fecha, {String? nota}) {
    exigirMonto(monto);
    exigir(deClave(fecha) != null);
    return escribir(() async {
      await into(notebookPayments).insert(
        NotebookPaymentsCompanion.insert(
          dealId: acuerdo,
          amountMinor: monto,
          paidOn: fecha,
          note: Value(limpio(nota)),
        ),
      );
      await _actualizarCierre(acuerdo);
    });
  }

  Future<void> borrarAbono(int id) => escribir(() async {
    final QueryRow r =
        await una('SELECT deal_id FROM notebook_payments WHERE id = ?', <Object?>[id]) ??
        (throw const ErrorCapital(CodigoError.noExiste));
    await cambiar('DELETE FROM notebook_payments WHERE id = ?', <Object?>[id]);
    await _actualizarCierre(r.read<int>('deal_id'));
  });
}
