import 'dart:convert';

import '../dominio/dinero.dart';
import '../dominio/fechas.dart';
import 'extracto.dart';

/// Lo que se sabe de una compra por el QR de su factura electrónica o por su ticket.
class Factura {
  const Factura({
    this.comercio,
    this.numero,
    this.fecha,
    this.nit,
    this.total,
    this.iva,
    this.cufe,
  });

  /// Solo en los tickets: el comercio de la cabecera.
  final String? comercio;
  final String? numero;
  final String? fecha;
  final String? nit;
  final int? total;
  final int? iva;
  final String? cufe;
}

/// Lee el texto del QR de una factura electrónica colombiana.
Factura? leerQrDian(String texto) {
  final Map<String, String> campos = <String, String>{};
  for (final String l in const LineSplitter().convert(texto)) {
    int i = l.indexOf(':');
    if (i < 0) i = l.indexOf('=');
    if (i <= 0) continue;
    final String v = l.substring(i + 1).trim();
    if (v.isNotEmpty) campos.putIfAbsent(l.substring(0, i).trim().toLowerCase(), () => v);
  }
  String? campo(List<String> nombres) => nombres.map((String n) => campos[n]).nonNulls.firstOrNull;
  int? monto(List<String> nombres) {
    final double? x = double.tryParse(campo(nombres)?.replaceAll(',', '') ?? '');
    return x == null || !x.isFinite || x < 0 || x * 100 > montoMaximo ? null : (x * 100).round();
  }

  final String? cufe =
      campo(const <String>['cufe', 'cude']) ??
      RegExp(r'[?&]documentkey=([^&\s]+)', caseSensitive: false).firstMatch(texto)?.group(1);
  final DateTime? fecha = leerFecha(campo(const <String>['fecfac', 'fecdoc']) ?? '');
  final int? total = monto(const <String>['valtolfac', 'valtotfac', 'valfac']);
  return total == null && cufe == null
      ? null
      : Factura(
          numero: campo(const <String>['numfac', 'numdoc']),
          fecha: fecha == null ? null : clave(fecha),
          nit: campo(const <String>['nitfac', 'nitemisor']),
          total: total,
          iva: monto(const <String>['valiva']),
          cufe: cufe,
        );
}

/// El último monto de una línea: «TOTAL A PAGAR  $ 45.900» → 4.590.000.
int? _montoAlFinal(String linea) {
  final List<String> v = linea.split(RegExp(r'\s+'));
  for (int n = 1; n <= 3 && n <= v.length; n++) {
    final int? m = leerMonto(v.sublist(v.length - n).join());
    if (m != null && m > 0) return m;
  }
  return null;
}

/// Lee el texto de un ticket de compra: comercio de la cabecera, NIT, fecha, total e IVA.
/// Toma el último «total» que no sea subtotal, porque los tickets repiten el total tras
/// descuentos y propinas.
Factura? leerTicket(String texto) {
  final List<String> v = const LineSplitter()
      .convert(texto)
      .map((String l) => l.trim())
      .where((String l) => l.isNotEmpty)
      .take(400)
      .toList();
  int? ultimo(bool Function(String) cual) =>
      v.where((String l) => cual(l.toLowerCase())).map(_montoAlFinal).nonNulls.lastOrNull;
  final int? total = ultimo(
    (String l) => l.contains('total') && !l.contains('subtotal') && !l.contains('sub total'),
  );
  if (total == null) return null;
  final DateTime? fecha = v
      .expand((String l) => l.split(RegExp(r'\s+')))
      .map((String p) => leerFecha(p.replaceAll(RegExp(r'^[,;]+|[,;]+$'), '')))
      .nonNulls
      .firstOrNull;
  final String? nit = v
      .map(
        (String l) => RegExp(r'nit\D*(\d[\d.-]*\d)', caseSensitive: false).firstMatch(l)?.group(1),
      )
      .nonNulls
      .where((String n) => n.replaceAll(RegExp(r'\D'), '').length >= 6)
      .firstOrNull;
  final String? comercio = v.where((String l) {
    final String m = l.toLowerCase();
    return RegExp(r'\p{L}', unicode: true).allMatches(l).length >= 3 &&
        l.length <= 60 &&
        !m.contains('nit') &&
        !m.contains('total');
  }).firstOrNull;
  return Factura(
    comercio: comercio,
    fecha: fecha == null ? null : clave(fecha),
    nit: nit,
    total: total,
    iva: ultimo(
      (String l) => RegExp(r'(^|[^\p{L}\p{N}])iva($|[^\p{L}\p{N}])', unicode: true).hasMatch(l),
    ),
  );
}
