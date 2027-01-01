import 'package:drift/drift.dart';

import '../database/app_database.dart';
import 'base.dart';
import 'error.dart';
import 'fechas.dart';

class CategoriaConUso {
  const CategoriaConUso(this.fila, this.usos);

  final Categoria fila;

  /// Movimientos de los últimos cuatro meses.
  final int usos;
}

extension Categorias on AppDatabase {
  Future<List<CategoriaConUso>> categorias() async => <CategoriaConUso>[
    for (final QueryRow r in await consulta(
      '''SELECT c.*, (SELECT count(*) FROM transactions t WHERE t.category_id = c.id
             AND t.occurred_on >= ?) AS usos
         FROM categories c
         ORDER BY archived, kind DESC, system_key IS NULL, name COLLATE NOCASE''',
      <Object?>[clave(masDias(hoy(), -120))],
    ))
      CategoriaConUso(await categories.mapFromRow(r), r.read<int>('usos')),
  ];

  Future<int> guardarCategoria({
    required String nombre,
    required String tipo,
    required String icono,
    int? id,
  }) {
    exigirNombre(Value<String>(nombre), 40);
    exigir(tipo == 'income' || tipo == 'expense');
    exigir(RegExp(r'^[a-z_]{1,24}$').hasMatch(icono));
    return guardar(
      categories,
      CategoriesCompanion(name: Value(nombre.trim()), kind: Value(tipo), icon: Value(icono)),
      id,
    );
  }

  Future<void> archivarCategoria(int id, bool archivar) =>
      escribir(() => editar(categories, CategoriesCompanion(archived: Value(archivar)), id));

  /// Id de una categoría de fábrica por su clave.
  Future<int?> categoriaPorClave(String c) async =>
      (await una('SELECT id FROM categories WHERE system_key = ?', <Object?>[c]))?.read<int>('id');
}
