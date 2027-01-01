import 'package:drift/drift.dart';

import '../database/app_database.dart';
import 'base.dart';
import 'dinero.dart';
import 'error.dart';
import 'fechas.dart';

extension Tasas on AppDatabase {
  /// Cuántas unidades de [base] vale una de [moneda], hoy.
  Future<void> fijarTasa(String moneda, String base, double tasa, {String origen = 'manual'}) {
    exigir(
      monedaValida(moneda) && monedaValida(base) && tasa.isFinite && tasa > 0 && moneda != base,
    );
    return escribir(
      () => cambiar(
        '''INSERT INTO exchange_rates (currency, base, rate, as_of, source) VALUES (?, ?, ?, ?, ?)
           ON CONFLICT (currency, base, as_of)
           DO UPDATE SET rate = excluded.rate, source = excluded.source''',
        <Object?>[moneda, base, tasa, clave(hoy()), origen],
      ),
    );
  }

  /// La tasa más reciente de cada par.
  Future<List<Tasa>> tasas() async => <Tasa>[
    for (final QueryRow r in await consulta(
      '''SELECT * FROM exchange_rates r WHERE as_of = (SELECT max(as_of) FROM exchange_rates x
             WHERE x.currency = r.currency AND x.base = r.base) ORDER BY currency''',
    ))
      await exchangeRates.mapFromRow(r),
  ];

  /// La tasa vigente de [de] a [a]: directa, inversa o cruzada por una tercera moneda.
  Future<double?> tasaEntre(String de, String a) async =>
      de == a ? 1 : Cambio(await tasas()).entre(de, a);

  Future<int?> convertir(int monto, String de, String a) async {
    if (de == a) return monto;
    return Cambio(await tasas()).convertir(monto, de, a);
  }
}

/// Las tasas ya leídas, para convertir muchos montos sin volver a la base.
class Cambio {
  const Cambio(this.tasas);

  final List<Tasa> tasas;

  double? _directa(String x, String y) {
    for (final Tasa t in tasas) {
      if (t.currency == x && t.base == y) return t.rate;
    }
    return null;
  }

  double? _ida(String x, String y) {
    final double? directa = _directa(x, y);
    if (directa != null) return directa;
    final double? vuelta = _directa(y, x);
    return vuelta == null ? null : 1 / vuelta;
  }

  double? entre(String de, String a) {
    if (de == a) return 1;
    final double? recta = _ida(de, a);
    if (recta != null) return recta;
    for (final Tasa t in tasas) {
      if (t.currency != de && t.base != de) continue;
      final String puente = t.currency == de ? t.base : t.currency;
      final double? y = _ida(puente, a);
      if (y != null) return (t.currency == de ? t.rate : 1 / t.rate) * y;
    }
    return null;
  }

  int? convertir(int monto, String de, String a) {
    if (de == a) return monto;
    final double? t = entre(de, a);
    return t == null ? null : (monto * t).round();
  }
}
