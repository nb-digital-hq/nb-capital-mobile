/// Lo que puede salir mal en una regla de dinero. La interfaz lo traduce; nunca se enseña
/// el error del sistema.
enum CodigoError {
  /// Algún dato está vacío, fuera de rango o no tiene sentido.
  datosInvalidos,
  noExiste,

  /// La cuenta tiene movimientos: se archiva, no se borra ni cambia de moneda.
  cuentaEnUso,

  /// Una transferencia entre cuentas de monedas distintas.
  monedasDistintas,

  /// Falta la tasa de cambio para convertir.
  faltaTasa,

  /// El PDF tiene clave, o la que se dio no lo abre.
  pideClave,

  /// Un archivo del que no se pudo sacar ningún movimiento.
  archivoIlegible,
}

class ErrorCapital implements Exception {
  const ErrorCapital(this.codigo);

  final CodigoError codigo;

  @override
  String toString() => 'ErrorCapital(${codigo.name})';
}

/// Lanza [CodigoError.datosInvalidos] si [bien] es falso.
void exigir(bool bien) {
  if (!bien) throw const ErrorCapital(CodigoError.datosInvalidos);
}
