import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nb_capital/core/database/app_database.dart';
import 'package:nb_capital/core/services/backup_service.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

import '../support/app_harness.dart';

/// Al menos una fila en cada tabla: la persona de ejemplo y, donde no llega, una mínima.
Future<void> _populateEveryTable(AppDatabase db) async {
  final AppDatabase demo = await baseSembrada(SeedProfile.typical, 'capital_boveda_esmeralda');
  final File copia = await demo.exportCleanDatabaseBackup(
    Directory.systemTemp.createTempSync('nb_siembra_').path,
    stamp: DateTime(2026, 10, 26),
  );
  await demo.close();
  await db.customSelect('SELECT 1').get();
  final Directory trabajo = copia.parent;
  final bool listo = await BackupService(
    db,
    temporaryDirectory: () async => trabajo,
  ).restoreDatabaseFromFile(copia.path);
  trabajo.deleteSync(recursive: true);
  if (!listo) throw StateError('No se pudo sembrar');
  for (final TableInfo<Table, Object?> t in db.allTables) {
    final String tabla = t.actualTableName;
    if ((await db.customSelect('SELECT 1 FROM "$tabla" LIMIT 1').get()).isNotEmpty) continue;
    final Map<String, String> referencias = <String, String>{
      for (final QueryRow r in await db.customSelect("PRAGMA foreign_key_list('$tabla')").get())
        r.read<String>('from'): r.read<String>('table'),
    };
    // Una columna con lista cerrada se siembra con el primer valor que admite.
    final String creacion = await db
        .customSelect("SELECT sql FROM sqlite_master WHERE name = '$tabla'")
        .map((QueryRow r) => r.read<String>('sql'))
        .getSingle();
    final Map<String, String> admitidos = <String, String>{
      for (final RegExpMatch m in RegExp(r'CHECK \("(\w+)" IN \(.([^\x27]*)').allMatches(creacion))
        m[1]!: m[2]!,
    };
    final List<String> columnas = <String>[], valores = <String>[];
    for (final QueryRow c in await db.customSelect("PRAGMA table_info('$tabla')").get()) {
      final String nombre = c.read<String>('name');
      if (c.read<int>('pk') == 1 && c.read<String>('type') == 'INTEGER') continue;
      if (c.read<int>('notnull') == 0 || c.readNullable<String>('dflt_value') != null) continue;
      columnas.add('"$nombre"');
      valores.add(
        referencias.containsKey(nombre)
            ? '(SELECT min(id) FROM "${referencias[nombre]}")'
            : admitidos.containsKey(nombre)
            ? "'${admitidos[nombre]}'"
            : c.read<String>('type') == 'TEXT'
            ? "'x'"
            : '1',
      );
    }
    await db.customStatement(
      'INSERT INTO "$tabla" (${columnas.join(', ')}) VALUES (${valores.join(', ')})',
    );
  }
}

Future<Map<String, int>> _rowCounts(AppDatabase db) async {
  final Map<String, int> counts = <String, int>{};
  for (final TableInfo<Table, Object?> table in db.allTables) {
    final QueryRow row = await db
        .customSelect('SELECT COUNT(*) AS cnt FROM "${table.actualTableName}"')
        .getSingle();
    counts[table.actualTableName] = row.read<int>('cnt');
  }
  return counts;
}

void main() {
  late Directory workDir;
  late AppDatabase source;
  late AppDatabase target;

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    workDir = Directory.systemTemp.createTempSync('nb_backup_roundtrip_');
    source = AppDatabase(NativeDatabase(File('${workDir.path}/source.sqlite')));
    target = AppDatabase(NativeDatabase(File('${workDir.path}/target.sqlite')));
  });

  tearDown(() async {
    await source.close();
    await target.close();
    workDir.deleteSync(recursive: true);
  });

  BackupService serviceFor(AppDatabase db) =>
      BackupService(db, temporaryDirectory: () async => workDir);

  test('Restaura las filas de todas las tablas del esquema, sin excepción', () async {
    await _populateEveryTable(source);
    await source.writeUiPreference('hoy_layout', '["mes"]');
    final Map<String, int> expected = await _rowCounts(source);
    expect(
      expected.values.every((int c) => c > 0),
      isTrue,
      reason: 'El fixture debe cubrir todas las tablas: $expected',
    );

    final File backup = await source.exportCleanDatabaseBackup(
      workDir.path,
      stamp: DateTime(2026, 10, 26),
    );

    // El destino tiene datos distintos que deben desaparecer tras restaurar.
    for (final String nombre in <String>['Deseo de aquí', 'Otro deseo de aquí']) {
      await target
          .into(target.wishes)
          .insert(WishesCompanion.insert(title: nombre, priceMinor: 100, currency: 'COP'));
    }

    expect(await serviceFor(target).restoreDatabaseFromFile(backup.path), isTrue);
    expect(await _rowCounts(target), expected);

    final List<Deseo> deseos = await target.select(target.wishes).get();
    expect(deseos.map((Deseo d) => d.title), isNot(contains('Deseo de aquí')));
    expect(await target.readUiPreference('hoy_layout'), '["mes"]');

    final List<QueryRow> fkViolations = await target.customSelect('PRAGMA foreign_key_check').get();
    expect(fkViolations, isEmpty);
  });

  test('una copia del escritorio entra y deja las preferencias y la foto de aquí', () async {
    await _populateEveryTable(source);
    await source.customStatement("UPDATE user_profiles SET avatar_path = '/home/otra/foto.png'");
    final File backup = await source.exportCleanDatabaseBackup(
      workDir.path,
      stamp: DateTime(2026, 11, 25),
    );
    // El escritorio guarda sus preferencias en otra tabla.
    sqlite.sqlite3.open(backup.path)
      ..execute('DROP TABLE ui_preferences')
      ..execute('CREATE TABLE preferencias (clave TEXT PRIMARY KEY, valor TEXT NOT NULL)')
      ..close();
    final File foto = File('${workDir.path}/mia.png')..writeAsBytesSync(<int>[1]);
    await target
        .into(target.userProfiles)
        .insert(UserProfilesCompanion.insert(name: 'Antes', avatarPath: Value(foto.path)));
    await target.writeUiPreference('idioma', 'pt');

    expect(await serviceFor(target).restoreDatabaseFromFile(backup.path), isTrue);
    final UserProfile perfil = await target.select(target.userProfiles).getSingle();
    expect(perfil.name, 'Nathan Blackwood');
    expect(perfil.avatarPath, foto.path);
    expect(await target.readUiPreference('idioma'), 'pt');
  });

  test('una copia incompleta no borra las tablas que faltan en el archivo', () async {
    await _populateEveryTable(source);
    final backup = await source.exportCleanDatabaseBackup(
      workDir.path,
      stamp: DateTime(2026, 11, 25),
    );
    final copia = sqlite.sqlite3.open(backup.path);
    copia.execute('DROP TABLE wishes');
    copia.close();
    await _populateEveryTable(target);
    final antes = await _rowCounts(target);
    expect(await serviceFor(target).restoreDatabaseFromFile(backup.path), isFalse);
    expect(await _rowCounts(target), antes);
  });

  test('la instantánea del origen incluye el WAL sin modificar el archivo seleccionado', () async {
    await _populateEveryTable(source);
    await source.writeUiPreference('dato_en_wal', 'conservado');
    final origen = File('${workDir.path}/source.sqlite');
    expect(File('${origen.path}-wal').existsSync(), isTrue);
    expect(await serviceFor(target).restoreDatabaseFromFile(origen.path), isTrue);
    expect(await target.readUiPreference('dato_en_wal'), 'conservado');
    expect(await source.readUiPreference('dato_en_wal'), 'conservado');
    expect(await _rowCounts(target), await _rowCounts(source));
  });

  test('Rechaza respaldos de una versión de esquema futura', () async {
    await _populateEveryTable(source);
    final File backup = await source.exportCleanDatabaseBackup(
      workDir.path,
      stamp: DateTime(2026, 10, 26),
    );
    final AppDatabase raw = AppDatabase(NativeDatabase(backup));
    await raw.customStatement('PRAGMA user_version = ${source.schemaVersion + 1};');
    await raw.close();

    final BackupInspection inspection = serviceFor(target).inspectBackup(backup.path);
    expect(inspection.isValid, isFalse);
    expect(inspection.schemaVersion, source.schemaVersion + 1);
  });

  test('Rechaza archivos que no son respaldos de NB Capital', () async {
    final File junk = File('${workDir.path}/junk.sqlite')
      ..writeAsBytesSync(List<int>.filled(8192, 7));
    expect(await serviceFor(target).restoreDatabaseFromFile(junk.path), isFalse);
  });

  test('Un fallo a mitad de la restauración no deja la base a medias', () async {
    await _populateEveryTable(source);
    await _populateEveryTable(target);
    final Map<String, int> before = await _rowCounts(target);

    // Un deseo sin nombre viola NOT NULL: la copia falla dentro de la transacción y todo
    // debe revertirse.
    final File backup = await source.exportCleanDatabaseBackup(
      workDir.path,
      stamp: DateTime(2026, 10, 26),
    );
    final AppDatabase poisoned = AppDatabase(NativeDatabase(backup));
    await poisoned.customStatement('PRAGMA legacy_alter_table = ON');
    await poisoned.customStatement('ALTER TABLE wishes RENAME TO wishes_old');
    await poisoned.customStatement(
      'CREATE TABLE wishes (id INTEGER PRIMARY KEY, title TEXT, price_minor INTEGER, '
      'currency TEXT, priority INTEGER, need_level TEXT, pocket_id INTEGER, wanted_by TEXT, '
      'bought_at TEXT, discarded_at TEXT, created_at TEXT)',
    );
    await poisoned.customStatement('INSERT INTO wishes (price_minor) VALUES (1)');
    await poisoned.close();

    expect(await serviceFor(target).restoreDatabaseFromFile(backup.path), isFalse);
    expect(await _rowCounts(target), before);
    expect(
      (await target.customSelect('PRAGMA foreign_keys').getSingle()).read<int>('foreign_keys'),
      1,
    );
    expect(
      (await target.customSelect('PRAGMA database_list').get()).any(
        (r) => r.read<String>('name') == 'ext_backup',
      ),
      isFalse,
    );
  });

  test(
    'cada restauración conserva una copia íntegra del estado anterior sin sobrescribirla',
    () async {
      await _populateEveryTable(source);
      // Sembrar pasa por una restauración: lo suyo no cuenta.
      for (final Directory d in workDir.listSync().whereType<Directory>()) {
        d.deleteSync(recursive: true);
      }
      final backup = await source.exportCleanDatabaseBackup(
        workDir.path,
        stamp: DateTime(2026, 11, 25),
      );
      for (final valor in ['primero', 'segundo']) {
        await target.writeUiPreference('estado_anterior', valor);
        expect(await serviceFor(target).restoreDatabaseFromFile(backup.path), isTrue);
      }
      final respaldos = workDir
          .listSync()
          .whereType<Directory>()
          .where(
            (d) =>
                d.path.split(Platform.pathSeparator).last.startsWith('.nb-capital-restauracion-'),
          )
          .toList();
      expect(respaldos, hasLength(2));
      final estados = <String>[];
      for (final carpeta in respaldos) {
        final copia = sqlite.sqlite3.open(
          '${carpeta.path}/respaldo.sqlite',
          mode: sqlite.OpenMode.readOnly,
        );
        try {
          expect(copia.select('PRAGMA integrity_check').single.values.single, 'ok');
          estados.add(
            copia
                    .select(
                      "SELECT pref_value FROM ui_preferences WHERE pref_key = 'estado_anterior'",
                    )
                    .single['pref_value']
                as String,
          );
        } finally {
          copia.close();
        }
      }
      expect(estados, unorderedEquals(['primero', 'segundo']));

      // Y la más reciente se puede recuperar: deshace la última restauración.
      final antes = await serviceFor(target).estadoAnterior();
      expect(antes, isNotNull);
      expect(await serviceFor(target).restoreDatabaseFromFile(antes!.path), isTrue);
    },
  );

  test('una copia con referencias rotas se rechaza antes de sustituir el destino', () async {
    await _populateEveryTable(source);
    final backup = await source.exportCleanDatabaseBackup(
      workDir.path,
      stamp: DateTime(2026, 11, 25),
    );
    final copia = sqlite.sqlite3.open(backup.path);
    copia
      ..execute('PRAGMA foreign_keys = OFF')
      ..execute('UPDATE goal_milestones SET goal_id = 9999')
      ..close();
    await target.writeUiPreference('estado_anterior', 'conservar');
    expect(serviceFor(target).inspectBackup(backup.path).isValid, isFalse);
    expect(await serviceFor(target).restoreDatabaseFromFile(backup.path), isFalse);
    expect(await target.readUiPreference('estado_anterior'), 'conservar');
  });

  test(
    'una copia que omite sus restricciones tampoco introduce referencias rotas en el destino',
    () async {
      await _populateEveryTable(source);
      final backup = await source.exportCleanDatabaseBackup(
        workDir.path,
        stamp: DateTime(2026, 11, 25),
      );
      final copia = sqlite.sqlite3.open(backup.path);
      copia
        ..execute('DROP TABLE goal_milestones')
        ..execute(
          'CREATE TABLE goal_milestones (id INTEGER PRIMARY KEY, goal_id INTEGER, title TEXT, '
          'amount_minor INTEGER, due_on TEXT, done_at TEXT)',
        )
        ..execute("INSERT INTO goal_milestones VALUES (1, 9999, 'Pasajes', 100, NULL, NULL)")
        ..close();
      await _populateEveryTable(target);
      await target.writeUiPreference('estado_anterior', 'conservar');
      final antes = await _rowCounts(target);
      expect(await serviceFor(target).restoreDatabaseFromFile(backup.path), isFalse);
      expect(await _rowCounts(target), antes);
      expect(await target.readUiPreference('estado_anterior'), 'conservar');
      expect(
        (await target.customSelect('PRAGMA foreign_keys').getSingle()).read<int>('foreign_keys'),
        1,
      );
    },
  );
}
