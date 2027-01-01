import 'dart:math' as math;

import 'rio.dart';

/// Qué corrientes tiene «El río del dinero» y cuánto lleva cada una. Las mismas reglas de
/// `rio.ts` en el escritorio.
///
/// Las corrientes son las mismas todo el año y en el mismo orden, aunque un mes no lleven
/// nada: así, al reproducirlo, crecen y menguan en su sitio en vez de saltar.
const int ramasPropias = 8;
const int fuentesPropias = 4;
const String claveResto = 'resto';
const String claveQueda = 'queda';
const String claveAhorros = 'ahorros';

typedef Cauce = ({String clave, String nombre, String icono});

/// Las corrientes de todo un año, de la más ancha a la más fina.
List<Cauce> cauces(Iterable<List<Corriente>> listas, int propias) {
  final List<Corriente> orden = juntarCorrientes(listas.expand((List<Corriente> l) => l));
  // Una sola de sobra se enseña con su nombre: «lo demás» no diría nada más.
  final int caben = orden.length == propias + 1 ? orden.length : math.min(propias, orden.length);
  return <Cauce>[
    for (final Corriente c in orden.take(caben)) (clave: c.clave, nombre: c.nombre, icono: c.icono),
    if (orden.length > caben) (clave: claveResto, nombre: '', icono: 'otros'),
  ];
}

/// Cuánto lleva cada cauce; lo que no tiene cauce propio va al resto.
List<int> caudales(List<Cauce> orden, Iterable<List<Corriente>> listas) {
  final Map<String, int> sitio = <String, int>{
    for (final (int i, Cauce c) in orden.indexed) c.clave: i,
  };
  final List<int> v = List<int>.filled(orden.length, 0);
  for (final Corriente c in listas.expand((List<Corriente> l) => l)) {
    final int? i = sitio[c.clave] ?? sitio[claveResto];
    if (i != null) v[i] += c.monto;
  }
  return v;
}

/// Lo que lleva cada fuente (la última es lo que se tomó de los ahorros) y cada rama (la
/// última es lo que quedó). Los dos lados suman lo mismo.
typedef Reparto = ({List<int> fuentes, List<int> ramas, int entra, int sale});

Reparto repartir(List<Cauce> fuentes, List<Cauce> ramas, Iterable<MesDeRio> meses) {
  final List<int> f = caudales(fuentes, meses.map((MesDeRio m) => m.entradas));
  final List<int> r = caudales(ramas, meses.map((MesDeRio m) => m.ramas));
  int suma(List<int> v) => v.fold(0, (int s, int x) => s + x);
  final int entra = suma(f), sale = suma(r);
  return (
    fuentes: <int>[...f, math.max(0, sale - entra)],
    ramas: <int>[...r, math.max(0, entra - sale)],
    entra: entra,
    sale: sale,
  );
}
