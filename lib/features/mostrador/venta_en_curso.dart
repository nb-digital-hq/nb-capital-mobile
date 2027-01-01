import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dominio/mostrador.dart';

/// Lo que se está vendiendo. Vive mientras la app está abierta: se puede ir a mirar otra cosa
/// y volver sin perder la venta.
class VentaEnCurso extends Notifier<List<LineaDeVenta>> {
  @override
  List<LineaDeVenta> build() => const <LineaDeVenta>[];

  void sumar(Articulo a) {
    final int i = state.indexWhere((LineaDeVenta l) => l.articulo == a.id);
    if (i >= 0) return cambiar(i, 1);
    if (state.length >= lineasMaximas) return;
    state = <LineaDeVenta>[
      ...state,
      (articulo: a.id, nombre: a.nombre, cantidad: 1, precio: a.precio),
    ];
  }

  void suelto(String nombre, int precio) {
    if (state.length >= lineasMaximas) return;
    state = <LineaDeVenta>[...state, (articulo: null, nombre: nombre, cantidad: 1, precio: precio)];
  }

  /// Suma o resta unidades; al llegar a cero, la línea se va.
  void cambiar(int i, int cuantas) {
    final LineaDeVenta l = state[i];
    final int n = math.min(cantidadMaxima, l.cantidad + cuantas);
    state = <LineaDeVenta>[
      for (final (int j, LineaDeVenta o) in state.indexed)
        if (j != i)
          o
        else if (n > 0)
          (articulo: l.articulo, nombre: l.nombre, cantidad: n, precio: l.precio),
    ];
  }

  void vaciar() => state = const <LineaDeVenta>[];
}

final NotifierProvider<VentaEnCurso, List<LineaDeVenta>> ventaEnCursoProvider =
    NotifierProvider<VentaEnCurso, List<LineaDeVenta>>(VentaEnCurso.new);

int sumaDe(List<LineaDeVenta> v) => v.fold(0, (int s, LineaDeVenta l) => s + l.cantidad * l.precio);
