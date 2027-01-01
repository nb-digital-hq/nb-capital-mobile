import 'dart:math' as math;

import 'package:drift/drift.dart';

import '../database/app_database.dart';
import 'base.dart';
import 'dinero.dart';
import 'error.dart';
import 'fechas.dart';
import 'mostrador.dart';
import 'tasas.dart';

/// Las ilustraciones que saben dibujar las dos aplicaciones.
const List<String> escenasDeMeta = <String>[
  'travel',
  'home',
  'car',
  'study',
  'tech',
  'family',
  'rainy',
  'business',
];

class MetaConAvance {
  const MetaConAvance({
    required this.fila,
    required this.ahorrado,
    required this.hitos,
    this.periodos,
  });

  final Meta fila;

  /// Lo que hay en su bolsillo, en la moneda de la meta; `null` si falta la tasa.
  final int? ahorrado;
  final List<Hito> hitos;

  /// Semanas o meses que quedan hasta la fecha límite.
  final int? periodos;

  bool get sinTasa => ahorrado == null;

  /// Cuánto ahorrar por semana o por mes para llegar a tiempo.
  int? get aporteSugerido =>
      ahorrado == null || periodos == null ? null : aporte(fila.targetMinor - ahorrado!, periodos!);

  double get avance => ((ahorrado ?? 0) / fila.targetMinor).clamp(0, 1).toDouble();
}

/// Lo que hay que aportar en cada periodo para cubrir [falta].
int aporte(int falta, int periodos) {
  final int p = math.max(periodos, 1);
  return falta <= 0 ? 0 : (falta + p - 1) ~/ p;
}

extension Metas on AppDatabase {
  Future<List<MetaConAvance>> metas() async {
    final DateTime h = hoy();
    final String base = await moneda();
    final Cambio cambio = Cambio(await tasas());
    final Map<int, List<Hito>> hitos = <int, List<Hito>>{};
    for (final QueryRow r in await consulta(
      "SELECT * FROM goal_milestones ORDER BY coalesce(due_on, '9999'), id",
    )) {
      final Hito x = await goalMilestones.mapFromRow(r);
      (hitos[x.goalId] ??= <Hito>[]).add(x);
    }
    return <MetaConAvance>[
      for (final QueryRow r in await consulta(
        '''SELECT g.*, coalesce(p.balance_minor, 0) AS ahorrado
           FROM goals g LEFT JOIN pockets p ON p.id = g.pocket_id
           WHERE g.archived = 0 ORDER BY g.achieved_at IS NOT NULL, g.id''',
      ))
        () {
          final Meta m = goals.map(r.data);
          final DateTime? limite = deClave(m.deadlineOn);
          final int largo = m.cadence == 'weekly' ? 7 : 30;
          return MetaConAvance(
            fila: m,
            // El saldo del bolsillo está en la moneda principal.
            ahorrado: m.pocketId == null
                ? 0
                : cambio.convertir(r.read<int>('ahorrado'), base, m.currency),
            hitos: hitos[m.id] ?? const <Hito>[],
            periodos: limite == null
                ? null
                : math.max(1, (math.max(0, diasEntre(h, limite)) + largo - 1) ~/ largo),
          );
        }(),
    ];
  }

  Future<int> guardarMeta({
    required String titulo,
    required int objetivo,
    required String moneda,
    required String ritmo,
    String? historia,
    String? fechaLimite,
    int? bolsillo,
    String? foto,
    String? escena,
    int? id,
  }) async {
    exigirNombre(Value<String>(titulo), 80);
    exigirMonto(objetivo);
    exigir(
      monedaValida(moneda) &&
          (historia == null || historia.runes.length <= 4000) &&
          (fechaLimite == null || deClave(fechaLimite) != null) &&
          (ritmo == 'weekly' || ritmo == 'monthly') &&
          imagenPequenaOk(foto) &&
          (escena == null || escenasDeMeta.contains(escena)),
    );
    // En el tablero del escritorio se colocan en rejilla por su centro; allí se arrastran.
    final int n = id == null ? await entero('SELECT count(*) FROM goals') : 0;
    return guardar(
      goals,
      GoalsCompanion(
        title: Value(titulo.trim()),
        story: Value(limpio(historia)),
        targetMinor: Value(objetivo),
        currency: Value(moneda),
        deadlineOn: Value(fechaLimite),
        pocketId: Value(bolsillo),
        cadence: Value(ritmo),
        photo: Value(foto),
        scene: Value(escena),
        boardX: id == null ? Value((n % 3) * 0.33 + 0.17) : const Value.absent(),
        boardY: id == null ? Value((n ~/ 3 % 2) * 0.5 + 0.24) : const Value.absent(),
      ),
      id,
    );
  }

  Future<void> lograrMeta(int id, bool lograda) => escribir(
    () => editar(goals, GoalsCompanion(achievedAt: Value(lograda ? textoHora(ahora()) : null)), id),
  );

  Future<void> borrarMeta(int id) => borrarDe(goals, id);

  Future<int> guardarHito(int meta, String titulo, int monto, {String? fecha}) {
    exigirNombre(Value<String>(titulo), 80);
    exigirMonto(monto, cero: true);
    exigir(fecha == null || deClave(fecha) != null);
    return guardar(
      goalMilestones,
      GoalMilestonesCompanion.insert(
        goalId: meta,
        title: titulo.trim(),
        amountMinor: Value(monto),
        dueOn: Value(fecha),
      ),
      null,
    );
  }

  Future<void> marcarHito(int id, bool hecho) => escribir(
    () => editar(
      goalMilestones,
      GoalMilestonesCompanion(doneAt: Value(hecho ? textoHora(ahora()) : null)),
      id,
    ),
  );

  Future<void> borrarHito(int id) => borrarDe(goalMilestones, id);
}
