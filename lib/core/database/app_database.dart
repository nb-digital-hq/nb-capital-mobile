import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqlite3/common.dart' show CommonDatabase;

import '../l10n/idioma.dart';
import '../sync/esquema_compartido.dart';
import 'categorias_de_fabrica.dart';
import 'respaldo_de_migracion.dart';

part 'app_database.g.dart';

/// Base de datos de NB Capital Mobile.
///
/// Las tablas de la persona son las del escritorio, creadas con su mismo SQL: una copia o
/// un enlace entre los dos equipos no traduce nada (ADR-004). Drift solo aporta los tipos.
@DriftDatabase(include: {'tablas.drift', 'preferencias.drift'})
class AppDatabase extends _$AppDatabase {
  /// La versión del esquema compartido con el escritorio.
  static const versionDelEsquema = 4;

  AppDatabase([QueryExecutor? executor])
    : _autoSeed = executor == null,
      super(executor ?? _openConnection());

  final bool _autoSeed;

  @override
  int get schemaVersion => versionDelEsquema;

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'nb_capital',
      native: const DriftNativeOptions(shareAcrossIsolates: true, setup: prepararMigracion),
    );
  }

  static void prepararMigracion(CommonDatabase base) {
    respaldarAntesDeMigrar(base, versionDestino: versionDelEsquema);
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (OpeningDetails details) async {
      await customStatement('PRAGMA foreign_keys = ON;');
      await customStatement('PRAGMA journal_mode = WAL;');
      if (_autoSeed) await sembrarCategorias(this, localeDe(Idioma.sistema).languageCode);
    },
    onCreate: (Migrator m) async {
      await customStatement(esquemaInicial);
      await _alDia(1);
      await m.createTable(uiPreferences);
    },
    onUpgrade: (Migrator m, int from, int to) => _alDia(from),
  );

  /// Aplica en orden las migraciones del escritorio posteriores a [desde].
  Future<void> _alDia(int desde) async {
    final List<String> migraciones = <String>[
      esquemaSincronizacion,
      ...migracionesPosterioresSincronizacion,
    ];
    for (int v = desde + 1; v <= versionDelEsquema; v++) {
      await customStatement(migraciones[v - 2]);
    }
  }

  /// Exporta una copia íntegra con `VACUUM INTO`, sin bloquear la interfaz.
  Future<File> exportCleanDatabaseBackup(
    String targetDirectoryPath, {
    required DateTime stamp,
  }) async {
    final String dateStr = stamp.toIso8601String().split('T').first.replaceAll('-', '');
    final String backupPath = '$targetDirectoryPath/nb_capital_backup_$dateStr.sqlite';
    final File file = File(backupPath);
    if (file.existsSync()) {
      file.deleteSync();
    }

    await customStatement('VACUUM INTO ?', <Object>[backupPath]);
    return file;
  }

  /// Lee una preferencia de la interfaz (tema, tablero de Hoy, navegación).
  Future<String?> readUiPreference(String key) async {
    final UiPreference? row = await (select(
      uiPreferences,
    )..where((UiPreferences t) => t.prefKey.equals(key))).getSingleOrNull();
    return row?.prefValue;
  }

  /// Guarda una preferencia de la interfaz.
  Future<void> writeUiPreference(String key, String value) async {
    await into(uiPreferences)
        .insertOnConflictUpdate(UiPreferencesCompanion.insert(prefKey: key, prefValue: value));
  }
}

/// La base de datos única de la app.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final AppDatabase db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
