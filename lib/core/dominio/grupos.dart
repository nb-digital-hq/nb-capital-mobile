import 'dart:math' as math;

import 'package:drift/drift.dart';

import '../database/app_database.dart';
import 'base.dart';
import 'dinero.dart';
import 'error.dart';
import 'fechas.dart';

class IntegranteConSaldo {
  const IntegranteConSaldo(this.fila, this.pagado, this.leToca);

  final Integrante fila;
  final int pagado;
  final int leToca;

  /// Positivo: le deben. Negativo: debe.
  int get saldo => pagado - leToca;
}

class Transferencia {
  const Transferencia(this.de, this.para, this.monto);

  final int de;
  final int para;
  final int monto;
}

class GrupoConCuentas {
  GrupoConCuentas(this.fila, this.integrantes, this.gastos)
    : transferencias = simplificar(<int, int>{
        for (final IntegranteConSaldo i in integrantes) i.fila.id: i.saldo,
      });

  final Grupo fila;
  final List<IntegranteConSaldo> integrantes;
  final List<GastoGrupal> gastos;
  final List<Transferencia> transferencias;

  int get total => gastos.fold(0, (int s, GastoGrupal g) => s + g.amountMinor);
  bool get cerrado => fila.closedAt != null;

  Integrante? integrante(int id) =>
      integrantes.where((IntegranteConSaldo i) => i.fila.id == id).firstOrNull?.fila;

  /// Lo mío: positivo si me deben.
  int get miSaldo => integrantes
      .where((IntegranteConSaldo i) => i.fila.isMe)
      .fold(0, (int s, IntegranteConSaldo i) => s + i.saldo);
}

/// Reparte [monto] en [n] partes iguales; las primeras absorben el residuo.
List<int> partesIguales(int monto, int n) {
  final int partes = math.max(n, 1);
  final int base = monto ~/ partes, resto = monto % partes;
  return <int>[for (int i = 0; i < partes; i++) base + (i < resto ? 1 : 0)];
}

/// Pocas transferencias para quedar a paz y salvo: el que más debe paga al que más le deben.
List<Transferencia> simplificar(Map<int, int> saldos) {
  final Map<int, int> quedan = Map<int, int>.of(saldos);
  final List<Transferencia> v = <Transferencia>[];
  while (true) {
    int? debe, cobra;
    for (final MapEntry<int, int> e in quedan.entries) {
      if (e.value < 0 && (debe == null || e.value < quedan[debe]!)) debe = e.key;
      if (e.value > 0 && (cobra == null || e.value > quedan[cobra]!)) cobra = e.key;
    }
    if (debe == null || cobra == null) return v;
    final int x = math.min(-quedan[debe]!, quedan[cobra]!);
    v.add(Transferencia(debe, cobra, x));
    quedan[debe] = quedan[debe]! + x;
    quedan[cobra] = quedan[cobra]! - x;
  }
}

extension Grupos on AppDatabase {
  Future<List<GrupoConCuentas>> grupos() async {
    final Map<int, List<IntegranteConSaldo>> integrantes = <int, List<IntegranteConSaldo>>{};
    for (final QueryRow r in await consulta('''SELECT m.*,
            coalesce((SELECT sum(amount_minor) FROM split_expenses e WHERE e.payer_id = m.id), 0)
                AS pagado,
            coalesce((SELECT sum(share_minor) FROM split_shares s WHERE s.member_id = m.id), 0)
                AS toca
         FROM split_members m ORDER BY m.is_me DESC, m.id''')) {
      final Integrante i = await splitMembers.mapFromRow(r);
      (integrantes[i.groupId] ??= <IntegranteConSaldo>[]).add(
        IntegranteConSaldo(i, r.read<int>('pagado'), r.read<int>('toca')),
      );
    }
    final Map<int, List<GastoGrupal>> gastos = <int, List<GastoGrupal>>{};
    for (final QueryRow r in await consulta(
      'SELECT * FROM split_expenses ORDER BY occurred_on DESC, id DESC',
    )) {
      final GastoGrupal g = await splitExpenses.mapFromRow(r);
      (gastos[g.groupId] ??= <GastoGrupal>[]).add(g);
    }
    return <GrupoConCuentas>[
      for (final QueryRow r in await consulta(
        'SELECT * FROM split_groups ORDER BY closed_at IS NOT NULL, id DESC',
      ))
        () {
          final Grupo g = splitGroups.map(r.data);
          return GrupoConCuentas(
            g,
            integrantes[g.id] ?? const <IntegranteConSaldo>[],
            gastos[g.id] ?? const <GastoGrupal>[],
          );
        }(),
    ];
  }

  /// [yo] es el nombre de quien usa la app; se añade solo.
  Future<int> crearGrupo(String nombre, String moneda, String tipo, List<String> otros, String yo) {
    exigirNombre(Value<String>(nombre), 60);
    exigir(
      monedaValida(moneda) &&
          const <String>{'trip', 'outing', 'home'}.contains(tipo) &&
          otros.isNotEmpty &&
          otros.length <= 50 &&
          otros.every((String n) => n.trim().isNotEmpty && n.trim().runes.length <= 40),
    );
    return escribir(() async {
      final int id = await into(splitGroups).insert(
        SplitGroupsCompanion.insert(name: nombre.trim(), currency: moneda, kind: Value(tipo)),
      );
      await into(splitMembers)
          .insert(SplitMembersCompanion.insert(groupId: id, name: yo, isMe: const Value(true)));
      for (final String n in otros) {
        await into(splitMembers).insert(SplitMembersCompanion.insert(groupId: id, name: n.trim()));
      }
      return id;
    });
  }

  Future<int> agregarIntegrante(int grupo, String nombre) {
    exigirNombre(Value<String>(nombre), 40);
    return guardar(
      splitMembers,
      SplitMembersCompanion.insert(groupId: grupo, name: nombre.trim()),
      null,
    );
  }

  Future<void> cerrarGrupo(int id, bool cerrar) => escribir(
    () => editar(
      splitGroups,
      SplitGroupsCompanion(closedAt: Value(cerrar ? textoHora(ahora()) : null)),
      id,
    ),
  );

  Future<void> borrarGrupo(int id) => borrarDe(splitGroups, id);

  /// Con [partes] exactas deben sumar el monto; sin ellas se reparte en partes iguales entre
  /// [entre], o entre todos si está vacío.
  Future<int> gastarEnGrupo({
    required int grupo,
    required int pagador,
    required String descripcion,
    required int monto,
    required String fecha,
    Map<int, int> partes = const <int, int>{},
    List<int> entre = const <int>[],
  }) {
    exigirNombre(Value<String>(descripcion), 120);
    exigirMonto(monto);
    exigir(
      deClave(fecha) != null &&
          partes.values.every((int p) => p >= 0) &&
          (partes.isEmpty || partes.values.fold(0, (int a, int b) => a + b) == monto),
    );
    return escribir(() async {
      final List<int> todos = <int>[
        for (final QueryRow r in await consulta(
          'SELECT id FROM split_members WHERE group_id = ? ORDER BY id',
          <Object?>[grupo],
        ))
          r.read<int>('id'),
      ];
      exigir(<int>[pagador, ...partes.keys, ...entre].every(todos.contains));
      final int gasto = await into(splitExpenses).insert(
        SplitExpensesCompanion.insert(
          groupId: grupo,
          payerId: pagador,
          description: descripcion.trim(),
          amountMinor: monto,
          occurredOn: fecha,
          splitMode: Value(partes.isEmpty ? 'equal' : 'exact'),
        ),
      );
      final List<int> quienes = entre.isEmpty ? todos : entre;
      final Map<int, int> reparto = partes.isEmpty
          ? Map<int, int>.fromIterables(quienes, partesIguales(monto, quienes.length))
          : partes;
      for (final MapEntry<int, int> p in reparto.entries) {
        await into(splitShares).insert(
          SplitSharesCompanion.insert(expenseId: gasto, memberId: p.key, shareMinor: p.value),
        );
      }
      return gasto;
    });
  }

  Future<void> borrarGastoGrupal(int id) => borrarDe(splitExpenses, id);
}
