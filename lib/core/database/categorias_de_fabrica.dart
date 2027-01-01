import 'package:drift/drift.dart';

import 'app_database.dart';

/// Una categoría de fábrica, con el nombre en los tres idiomas de la app.
class CategoriaDeFabrica {
  const CategoriaDeFabrica(this.clave, this.tipo, this.icono, this.es, this.en, this.pt);

  final String clave;
  final String tipo;
  final String icono;
  final String es;
  final String en;
  final String pt;

  String nombre(String idioma) => switch (idioma) {
    'es' => es,
    'pt' => pt,
    _ => en,
  };
}

/// Las mismas del escritorio, con las mismas claves: al sincronizar son una sola.
const List<CategoriaDeFabrica> categoriasDeFabrica = <CategoriaDeFabrica>[
  CategoriaDeFabrica('salary', 'income', 'nomina', 'Salario', 'Salary', 'Salário'),
  CategoriaDeFabrica(
    'freelance',
    'income',
    'maletin',
    'Trabajos independientes',
    'Freelance',
    'Trabalhos autônomos',
  ),
  CategoriaDeFabrica('sales', 'income', 'etiqueta', 'Ventas', 'Sales', 'Vendas'),
  CategoriaDeFabrica(
    'interest',
    'income',
    'porcentaje',
    'Intereses y rendimientos',
    'Interest and returns',
    'Juros e rendimentos',
  ),
  CategoriaDeFabrica(
    'gifts_in',
    'income',
    'regalo',
    'Regalos recibidos',
    'Gifts received',
    'Presentes recebidos',
  ),
  CategoriaDeFabrica(
    'other_in',
    'income',
    'otros',
    'Otros ingresos',
    'Other income',
    'Outras receitas',
  ),
  CategoriaDeFabrica('groceries', 'expense', 'carrito', 'Mercado', 'Groceries', 'Mercado'),
  CategoriaDeFabrica(
    'restaurants',
    'expense',
    'cubiertos',
    'Restaurantes y domicilios',
    'Restaurants and delivery',
    'Restaurantes e delivery',
  ),
  CategoriaDeFabrica('housing', 'expense', 'casa', 'Vivienda', 'Housing', 'Moradia'),
  CategoriaDeFabrica(
    'utilities',
    'expense',
    'bombilla',
    'Servicios públicos',
    'Utilities',
    'Contas de consumo',
  ),
  CategoriaDeFabrica(
    'internet',
    'expense',
    'senal',
    'Internet y telefonía',
    'Internet and phone',
    'Internet e telefone',
  ),
  CategoriaDeFabrica('transport', 'expense', 'bus', 'Transporte', 'Transport', 'Transporte'),
  CategoriaDeFabrica(
    'vehicle',
    'expense',
    'carro',
    'Vehículo y combustible',
    'Vehicle and fuel',
    'Veículo e combustível',
  ),
  CategoriaDeFabrica('health', 'expense', 'corazon', 'Salud', 'Health', 'Saúde'),
  CategoriaDeFabrica('education', 'expense', 'birrete', 'Educación', 'Education', 'Educação'),
  CategoriaDeFabrica(
    'subscriptions',
    'expense',
    'repetir',
    'Suscripciones',
    'Subscriptions',
    'Assinaturas',
  ),
  CategoriaDeFabrica(
    'clothing',
    'expense',
    'camisa',
    'Ropa y cuidado personal',
    'Clothing and personal care',
    'Roupas e cuidado pessoal',
  ),
  CategoriaDeFabrica('leisure', 'expense', 'boleto', 'Ocio y salidas', 'Leisure', 'Lazer'),
  CategoriaDeFabrica('pets', 'expense', 'huella', 'Mascotas', 'Pets', 'Animais de estimação'),
  CategoriaDeFabrica(
    'gifts_out',
    'expense',
    'regalo',
    'Regalos y donaciones',
    'Gifts and donations',
    'Presentes e doações',
  ),
  CategoriaDeFabrica(
    'fees',
    'expense',
    'banco',
    'Comisiones y cuotas de manejo',
    'Bank fees',
    'Tarifas bancárias',
  ),
  CategoriaDeFabrica(
    'interest_paid',
    'expense',
    'porcentaje',
    'Intereses pagados',
    'Interest paid',
    'Juros pagos',
  ),
  CategoriaDeFabrica('taxes', 'expense', 'documento', 'Impuestos', 'Taxes', 'Impostos'),
  CategoriaDeFabrica(
    'other_out',
    'expense',
    'otros',
    'Otros gastos',
    'Other expenses',
    'Outras despesas',
  ),
];

/// Crea las categorías de fábrica que falten.
Future<void> sembrarCategorias(AppDatabase db, String idioma) async {
  final Set<String> hay =
      (await (db.selectOnly(db.categories)..addColumns([db.categories.systemKey])).get())
          .map((TypedResult f) => f.read(db.categories.systemKey))
          .nonNulls
          .toSet();
  final List<CategoriaDeFabrica> faltan = categoriasDeFabrica
      .where((CategoriaDeFabrica c) => !hay.contains(c.clave))
      .toList();
  if (faltan.isEmpty) return;
  await db.batch((Batch b) {
    b.insertAll(db.categories, [
      for (final CategoriaDeFabrica c in faltan)
        CategoriesCompanion.insert(
          name: c.nombre(idioma),
          kind: c.tipo,
          icon: Value(c.icono),
          systemKey: Value(c.clave),
        ),
    ]);
  });
}

/// Traduce las de fábrica que nadie ha renombrado a mano.
Future<void> traducirCategorias(AppDatabase db, String idioma) => db.transaction(() async {
  final Map<String, CategoriaDeFabrica> porClave = <String, CategoriaDeFabrica>{
    for (final CategoriaDeFabrica c in categoriasDeFabrica) c.clave: c,
  };
  final List<Categoria> filas = await (db.select(
    db.categories,
  )..where((Categories t) => t.systemKey.isNotNull())).get();
  for (final Categoria f in filas) {
    final CategoriaDeFabrica? c = porClave[f.systemKey];
    if (c == null || !<String>{c.es, c.en, c.pt}.contains(f.name)) continue;
    if (f.name == c.nombre(idioma)) continue;
    await (db.update(db.categories)..where((Categories t) => t.id.equals(f.id))).write(
      CategoriesCompanion(name: Value(c.nombre(idioma))),
    );
  }
});
