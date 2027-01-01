import '../../core/dominio/panel.dart';
import '../../core/l10n/l10n.dart';

/// Un renglón de una lámina; [parte] va de 0 a 1 respecto al mayor.
typedef Barra = ({String nombre, String valor, double parte});

/// Una lámina de «Tu año en dinero» contado como historia.
class Lamina {
  const Lamina(this.rotulo, this.grande, {this.detalle, this.barras = const <Barra>[]});

  final String rotulo;
  final String grande;
  final String? detalle;
  final List<Barra> barras;

  /// Lo que dice el lector de pantalla.
  String get lectura => <String>[
    '$rotulo: $grande',
    ?detalle,
    for (final Barra b in barras) '${b.nombre}: ${b.valor}',
  ].join('. ');
}

class FormatoDeLaminas {
  const FormatoDeLaminas({
    required this.monto,
    required this.pct,
    required this.mes,
    required this.dia,
    required this.sinCategoria,
  });

  final String Function(int minor) monto;
  final String Function(num bp) pct;
  final String Function(String clave) mes;
  final String Function(int n) dia;
  final String sinCategoria;
}

/// Las láminas del año. Sin [montos], solo porcentajes, nombres y veces: se puede compartir
/// sin contar cuánto dinero hay.
List<Lamina> laminas(TuAno d, TextosExperienciasAno t, FormatoDeLaminas f, {required bool montos}) {
  num parte(int n) => d.gastos > 0 ? n * 10000 / d.gastos : 0;
  String nombre(GastoPorCategoria g) => g.nombre.isEmpty ? f.sinCategoria : g.nombre;
  final GastoPorCategoria? cat = d.categorias.firstOrNull;
  final (String, int)? lugar = d.comercios.firstOrNull;
  final List<String> logros = <String>[
    if (d.metasLogradas > 0) t.metas(d.metasLogradas),
    if (d.deudasLiquidadas > 0) t.deudas(d.deudasLiquidadas),
  ];
  return <Lamina>[
    Lamina(t.inicio, '${d.ano}', detalle: t.anotaste(d.movimientos)),
    if (cat != null)
      Lamina(
        t.masPeso,
        nombre(cat),
        detalle: montos ? f.monto(cat.monto) : t.deLoQueSalio(f.pct(parte(cat.monto))),
        barras: <Barra>[
          for (final GastoPorCategoria g in d.categorias.take(5))
            (
              nombre: nombre(g),
              valor: montos ? f.monto(g.monto) : f.pct(parte(g.monto)),
              parte: cat.monto > 0 ? g.monto / cat.monto : 0,
            ),
        ],
      ),
    if (lugar != null)
      Lamina(
        t.lugar,
        lugar.$1,
        detalle: t.veces(lugar.$2),
        barras: <Barra>[
          for (final (String quien, int n) in d.comercios.take(5))
            (nombre: quien, valor: t.veces(n), parte: lugar.$2 > 0 ? n / lugar.$2 : 0),
        ],
      ),
    if (d.ahorroBp > 0)
      Lamina(
        t.guardaste,
        f.pct(d.ahorroBp),
        detalle: montos ? f.monto(d.ingresos - d.gastos) : null,
      )
    else
      Lamina(t.sinGuardar, '${d.ano}', detalle: t.sinGuardarDetalle),
    if (d.mesMasAhorrador case final String m)
      Lamina(
        t.mesTranquilo,
        f.mes(m),
        detalle: d.diaFavorito == null ? null : t.dia(f.dia(d.diaFavorito!)),
      ),
    if (logros.isNotEmpty)
      Lamina(t.logros, logros.first, detalle: logros.length > 1 ? logros[1] : null),
    Lamina(
      t.fin,
      '${d.ano}',
      barras: <Barra>[
        if (montos) ...<Barra>[
          (nombre: t.entro, valor: f.monto(d.ingresos), parte: 0),
          (nombre: t.salio, valor: f.monto(d.gastos), parte: 0),
        ],
        if (d.ahorroBp > 0) (nombre: t.guardado, valor: f.pct(d.ahorroBp), parte: 0),
        if (cat != null) (nombre: t.masPeso, valor: nombre(cat), parte: 0),
        if (lugar != null) (nombre: t.lugar, valor: lugar.$1, parte: 0),
      ],
    ),
  ];
}
