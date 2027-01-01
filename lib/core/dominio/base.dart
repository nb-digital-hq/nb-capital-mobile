import 'package:drift/drift.dart';

import '../database/app_database.dart';
import 'dinero.dart';
import 'error.dart';

/// Lo común de las reglas: consultas con el mismo SQL del escritorio y escrituras en una
/// sola transacción que avisan a las pantallas.
extension Reglas on AppDatabase {
  Future<List<QueryRow>> consulta(String sql, [List<Object?> args = const <Object?>[]]) =>
      customSelect(
        sql,
        variables: <Variable<Object>>[for (final Object? a in args) Variable<Object>(a)],
      ).get();

  Future<QueryRow?> una(String sql, [List<Object?> args = const <Object?>[]]) async {
    final List<QueryRow> filas = await consulta(sql, args);
    return filas.isEmpty ? null : filas.first;
  }

  /// Un número entero suelto; cero si no hay fila.
  Future<int> entero(String sql, [List<Object?> args = const <Object?>[]]) async =>
      (await una(sql, args))?.data.values.first as int? ?? 0;

  /// Ejecuta un cambio dentro de [escribir].
  Future<void> cambiar(String sql, [List<Object?> args = const <Object?>[]]) =>
      customStatement(sql, args);

  /// Todo o nada: si [f] falla, no queda nada a medias.
  Future<T> escribir<T>(Future<T> Function() f) async {
    final T r = await transaction(f);
    notifyUpdates(<TableUpdate>{
      for (final TableInfo<Table, Object?> t in allTables) TableUpdate.onTable(t),
    });
    return r;
  }

  /// Edita la fila [id] o crea una nueva. Devuelve su id.
  Future<int> guardar<T extends Table, D>(TableInfo<T, D> tabla, Insertable<D> datos, int? id) =>
      escribir(() async {
        if (id == null) return into(tabla).insert(datos);
        await editar(tabla, datos, id);
        return id;
      });

  Future<void> editar<T extends Table, D>(
    TableInfo<T, D> tabla,
    Insertable<D> datos,
    int id,
  ) async {
    final Expression<int> clave = tabla.columnsByName['id']! as GeneratedColumn<int>;
    final int n = await (update(tabla)..where((_) => clave.equals(id))).write(datos);
    if (n == 0) throw const ErrorCapital(CodigoError.noExiste);
  }

  Future<void> borrarDe(TableInfo<Table, Object?> tabla, int id) =>
      escribir(() => cambiar('DELETE FROM "${tabla.actualTableName}" WHERE id = ?', <Object?>[id]));

  /// La moneda principal; `COP` si aún no hay perfil.
  Future<String> moneda() async =>
      (await una('SELECT base_currency AS m FROM user_profiles ORDER BY id LIMIT 1'))
          ?.read<String>('m') ??
      'COP';
}

/// El texto recortado, o `null` si queda vacío.
String? limpio(String? t) {
  final String? s = t?.trim();
  return s == null || s.isEmpty ? null : s;
}

/// Un nombre obligatorio de hasta [maximo] letras.
void exigirNombre(Value<String> nombre, int maximo) {
  final String n = nombre.value.trim();
  exigir(n.isNotEmpty && n.runes.length <= maximo);
}

void exigirMonto(int m, {bool cero = false}) => exigir(montoValido(m) && (cero || m > 0));
