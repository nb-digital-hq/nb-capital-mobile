import 'dart:math' as math;

import 'partida_futuro.dart';

/// Las decisiones que se sueltan sobre «Tu futuro», con sus cifras de ejemplo. Las mismas
/// reglas de `futuro-decisiones.ts` en el escritorio.
typedef Plantilla = ({String id, String tipo});

const List<Plantilla> plantillas = <Plantilla>[
  (id: 'car', tipo: 'purchase'),
  (id: 'home', tipo: 'purchase'),
  (id: 'job', tipo: 'job'),
  (id: 'pause', tipo: 'pause'),
  (id: 'child', tipo: 'expense'),
  (id: 'study', tipo: 'expense'),
  (id: 'trip', tipo: 'expense'),
  (id: 'cut', tipo: 'cut'),
  (id: 'prepay', tipo: 'prepay'),
  (id: 'buy', tipo: 'purchase'),
  (id: 'other', tipo: 'expense'),
];

/// La plantilla de una decisión; una que no se conoce (de una versión nueva) es «otra».
String plantillaDe(DecisionFutura d) => plantillas
    .lastWhere(
      (Plantilla p) => p.id == d.plantilla && p.tipo == d.tipo,
      orElse: () =>
          plantillas.lastWhere((Plantilla p) => p.tipo == d.tipo, orElse: () => plantillas.last),
    )
    .id;

/// Redondea a dos cifras: una cantidad de ejemplo no debe parecer un dato.
int redonda(num minor) {
  if (minor < 100) return 100;
  // Las cifras de la parte entera y no un logaritmo, que en 1000 da 2,9999.
  final int cifras = minor.floor().toString().length;
  final int escala = math.pow(10, math.max(2, cifras - 2)).toInt();
  return (minor / escala).round() * escala;
}

/// Una decisión recién soltada, con cifras de ejemplo a la medida de lo que se gana.
DecisionFutura decisionNueva(
  String plantilla, {
  required int plan,
  required String empieza,
  required int ingreso,
  ({int id, int cuota})? deuda,
}) {
  final int base = ingreso > 0 ? ingreso : 10000000;
  int x(double veces) => redonda(base * veces);
  final DecisionFutura vacia = DecisionFutura(
    plan: plan,
    tipo: plantillas.firstWhere((Plantilla p) => p.id == plantilla).tipo,
    plantilla: plantilla,
    empieza: empieza,
  );
  DecisionFutura compra(double precio, int plazo, int tasaBp, double mantener) => vacia.con(
    precio: x(precio),
    inicial: x(precio * 0.3),
    meses: plazo,
    tasaBp: tasaBp,
    mensual: mantener > 0 ? x(mantener) : 0,
  );
  return switch (plantilla) {
    'car' => compra(8, 48, 1500, 0.08),
    'home' => compra(40, 180, 1000, 0.04),
    'buy' => compra(1, 12, 0, 0),
    'job' => vacia.con(ingreso: x(1.2)),
    'pause' => vacia.con(meses: 3),
    'child' => vacia.con(mensual: x(0.2), unico: x(0.5)),
    'study' => vacia.con(mensual: x(0.15), meses: 24),
    'trip' => vacia.con(unico: x(1)),
    'prepay' => vacia.con(deuda: deuda?.id, mensual: redonda((deuda?.cuota ?? 0) / 2)),
    _ => vacia.con(mensual: x(0.05)),
  };
}
