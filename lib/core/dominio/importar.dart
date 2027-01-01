import 'dart:convert';
import 'dart:isolate';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../importar/extracto.dart';
import '../importar/pdf.dart';
import 'base.dart';
import 'categorias.dart';
import 'error.dart';
import 'fechas.dart';
import 'movimientos.dart';
import 'perfil.dart';

const int _maximoArchivo = 30 * 1024 * 1024;
const int _maximoFilas = 20000;

class FilaImportada {
  const FilaImportada({
    required this.fecha,
    required this.descripcion,
    required this.monto,
    required this.categoria,
    required this.duplicada,
    required this.anotada,
    required this.huella,
  });

  final String fecha;
  final String descripcion;

  /// Con signo: negativo es un gasto.
  final int monto;
  final int? categoria;

  /// Ya entró con otro extracto.
  final bool duplicada;

  /// El movimiento que ya estaba anotado con ese monto en esas fechas, si lo hay.
  final String? anotada;
  final String huella;
}

class VistaPrevia {
  const VistaPrevia({
    required this.archivo,
    required this.formato,
    required this.cuenta,
    required this.filas,
    required this.ignoradas,
  });

  final String archivo;
  final String formato;
  final int cuenta;
  final List<FilaImportada> filas;

  /// Filas que no se pudieron leer.
  final int ignoradas;
}

class Eleccion {
  const Eleccion(this.fila, {this.categoria, this.invertir = false});

  final FilaImportada fila;
  final int? categoria;

  /// Si la persona invirtió el signo en la vista previa.
  final bool invertir;
}

/// Identifica un movimiento importado. La misma cuenta que hace el escritorio: así un
/// extracto importado en los dos no se duplica al sincronizar.
String huellaDeMovimiento(String fecha, int monto, String descripcion, int ordinal) => sha256
    .convert(utf8.encode('$fecha\u{1f}$monto\u{1f}${normalizar(descripcion)}\u{1f}$ordinal'))
    .toString()
    .substring(0, 32);

Future<Leido> _leerAparte(Uint8List b, String nombre, ContextoExtracto c, String? clave) =>
    Isolate.run(() => leerExtracto(b, nombre, c, clave: clave));

extension Importar on AppDatabase {
  Future<int?> _sugerir(String descripcion, bool ingreso) async {
    final String d = normalizar(descripcion);
    final int? previa = (await una(
      '''SELECT t.category_id AS id FROM transactions t JOIN categories c ON c.id = t.category_id
         WHERE lower(coalesce(t.merchant, t.description)) = ? AND c.kind = ?
         ORDER BY t.occurred_on DESC LIMIT 1''',
      <Object?>[d, ingreso ? 'income' : 'expense'],
    ))?.read<int>('id');
    return previa ?? await categoriaPorClave(claveSugerida(d, ingreso: ingreso));
  }

  /// Lo que la persona ya había anotado y el banco repite: el mismo monto en la misma cuenta,
  /// con unos días de margen porque el banco lo asienta después. Si ya vino de otro extracto,
  /// tiene que ser el mismo día. Cada movimiento responde por una sola fila.
  Future<String?> _yaAnotado(int cuenta, String fecha, int monto, Set<int> usados) async {
    final bool entra = monto > 0;
    final List<QueryRow> v = await consulta(
      '''SELECT id, description, ABS(julianday(occurred_on) - julianday(?4)) AS dias
         FROM transactions
         WHERE amount_minor = ?2
           AND ((account_id = ?1 AND kind = CASE WHEN ?3 THEN 'income' ELSE 'expense' END)
             OR (kind = 'transfer'
                 AND ?1 = CASE WHEN ?3 THEN counter_account_id ELSE account_id END))
           AND ABS(julianday(occurred_on) - julianday(?4))
             <= CASE WHEN fingerprint IS NULL THEN 4 ELSE 0 END
         ORDER BY dias, id''',
      <Object?>[cuenta, monto.abs(), entra ? 1 : 0, fecha],
    );
    for (final QueryRow r in v) {
      if (usados.add(r.read<int>('id'))) return r.read<String>('description');
    }
    return null;
  }

  /// Lee un extracto y prepara la vista previa contra una cuenta. Un PDF con clave la pide
  /// con [CodigoError.pideClave]; la clave solo se usa para abrirlo y no se guarda.
  Future<VistaPrevia> analizarExtracto(
    Uint8List bytes,
    String nombre,
    int cuenta, {
    String? clavePdf,
  }) async {
    exigir(bytes.length <= _maximoArchivo);
    final Cuenta c =
        await (select(accounts)..where((Accounts t) => t.id.equals(cuenta))).getSingleOrNull() ??
        (throw const ErrorCapital(CodigoError.noExiste));
    final Leido leido;
    try {
      leido = await _leerAparte(
        bytes,
        nombre,
        ContextoExtracto(
          mesPrimero: (await perfil())?.countryCode == 'US',
          tarjeta: c.kind == 'credit_card',
        ),
        clavePdf,
      );
    } on PdfConClave {
      throw const ErrorCapital(CodigoError.pideClave);
    } on FormatException {
      throw const ErrorCapital(CodigoError.archivoIlegible);
    }
    if (leido.filas.isEmpty || leido.filas.length > _maximoFilas) {
      throw const ErrorCapital(CodigoError.archivoIlegible);
    }
    // Hay bancos que repiten el identificador en todas las filas: el ordinal evita que un
    // movimiento de verdad se tome por repetido.
    final Map<(String, int, String), int> vistas = <(String, int, String), int>{};
    final Map<String, int> yaEstan = <String, int>{
      for (final QueryRow r in await consulta(
        'SELECT id, fingerprint FROM transactions WHERE account_id = ? AND fingerprint IS NOT NULL',
        <Object?>[cuenta],
      ))
        r.read<String>('fingerprint'): r.read<int>('id'),
    };
    final List<String> huellas = <String>[];
    for (final FilaCruda f in leido.filas) {
      final String fecha = clave(f.fecha);
      final (String, int, String) k = (fecha, f.monto, f.externo ?? normalizar(f.descripcion));
      final int ordinal = vistas[k] ?? 0;
      vistas[k] = ordinal + 1;
      huellas.add(huellaDeMovimiento(fecha, f.monto, f.externo ?? f.descripcion, ordinal));
    }
    final Set<int> usados = <int>{for (final String h in huellas) ?yaEstan[h]};
    final Map<(String, bool), int?> sugeridas = <(String, bool), int?>{};
    final List<FilaImportada> filas = <FilaImportada>[];
    for (final (int i, FilaCruda f) in leido.filas.indexed) {
      final String fecha = clave(f.fecha);
      final bool duplicada = yaEstan.containsKey(huellas[i]);
      final (String, bool) k = (normalizar(f.descripcion), f.monto > 0);
      if (!sugeridas.containsKey(k)) sugeridas[k] = await _sugerir(f.descripcion, f.monto > 0);
      filas.add(
        FilaImportada(
          fecha: fecha,
          descripcion: String.fromCharCodes(f.descripcion.runes.take(200)),
          monto: f.monto,
          categoria: sugeridas[k],
          duplicada: duplicada,
          anotada: duplicada ? null : await _yaAnotado(cuenta, fecha, f.monto, usados),
          huella: huellas[i],
        ),
      );
    }
    return VistaPrevia(
      archivo: nombre,
      formato: leido.formato,
      cuenta: cuenta,
      filas: filas,
      ignoradas: leido.ignoradas,
    );
  }

  /// Guarda las filas elegidas. Devuelve cuántas entraron.
  Future<int> confirmarExtracto(VistaPrevia v, List<Eleccion> elegidas) => escribir(() async {
    final int lote = await into(importBatches).insert(
      ImportBatchesCompanion(
        fileName: Value<String>(v.archivo),
        format: Value<String>(v.formato),
        accountId: Value<int?>(v.cuenta),
        rowsTotal: Value<int>(v.filas.length),
      ),
    );
    final Map<int, String> tipos = <int, String>{
      for (final CategoriaConUso c in await categorias()) c.fila.id: c.fila.kind,
    };
    int entraron = 0, repetidas = 0;
    for (final Eleccion e in elegidas) {
      final FilaImportada f = e.fila;
      if (await una(
            'SELECT 1 FROM transactions WHERE account_id = ? AND fingerprint = ?',
            <Object?>[v.cuenta, f.huella],
          ) !=
          null) {
        repetidas++;
        continue;
      }
      final int monto = e.invertir ? -f.monto : f.monto;
      final String tipo = monto > 0 ? 'income' : 'expense';
      await insertarMovimiento(
        TransactionsCompanion(
          accountId: Value<int>(v.cuenta),
          kind: Value<String>(tipo),
          amountMinor: Value<int>(monto.abs()),
          occurredOn: Value<String>(f.fecha),
          description: Value<String>(f.descripcion),
          merchant: Value<String?>(f.descripcion),
          categoryId: Value<int?>(tipos[e.categoria] == tipo ? e.categoria : null),
          importBatchId: Value<int?>(lote),
          fingerprint: Value<String?>(f.huella),
        ),
        origen: 'import',
      );
      entraron++;
    }
    await editar(
      importBatches,
      ImportBatchesCompanion(
        rowsImported: Value<int>(entraron),
        rowsDuplicated: Value<int>(repetidas),
      ),
      lote,
    );
    return entraron;
  });
}
