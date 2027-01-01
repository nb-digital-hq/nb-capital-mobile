/// Enlaces `nb-capital://` de la suite NB (contrato de integración 1.1 de NB Hub).
///
/// NB Capital de escritorio responde a NB Spotlight y al tablero de NB Hub con rutas
/// internas como `nb-capital://metas/4`; NB Hub Mobile y cualquier otra app de la suite
/// pueden abrirlas en el teléfono. Aquí se traducen a una pantalla propia. Solo se admite
/// una lista cerrada de secciones: lo desconocido abre Hoy, nunca una ruta arbitraria.
library;

/// Esquema propio de NB Capital en la suite.
const String esquemaSuite = 'nb-capital';

/// Las pantallas que cuelgan de cualquier pestaña, con el nombre de su ruta.
const Set<String> modulos = <String>{
  'cuentas',
  'bolsillos',
  'metas',
  'deudas',
  'inversiones',
  'grupos',
  'suscripciones',
  'laboratorio',
  'ano',
  'futuro',
  'rio',
  'cierre',
  'mostrador',
};

const Map<String, String> _secciones = <String, String>{
  '': '/hoy',
  'hoy': '/hoy',
  'panel': '/hoy',
  'movimientos': '/movimientos',
  'cuaderno': '/cuaderno',
  'mas': '/mas',
  'wrapped': '/mas/ano',
  'nuevo': '/nuevo',
  'importar': '/importar',
  'factura': '/factura',
  'perfil': '/perfil',
  'ajustes': '/ajustes',
  'hub': '/ajustes/hub',
};

/// La ruta de la app para un enlace de la suite, o `null` si [uri] no es `nb-capital://`.
///
/// La sección viaja como anfitrión (`nb-capital://metas`) o, si quien abre el enlace lo
/// normalizó, como primer segmento de la ruta (`nb-capital:/metas`).
String? rutaDesdeEnlaceSuite(Uri uri) {
  if (uri.scheme != esquemaSuite) return null;
  final String seccion =
      (uri.host.isNotEmpty ? uri.host : (uri.pathSegments.isEmpty ? '' : uri.pathSegments.first))
          .toLowerCase();
  if (modulos.contains(seccion)) return '/mas/$seccion';
  return _secciones[seccion] ?? '/hoy';
}
