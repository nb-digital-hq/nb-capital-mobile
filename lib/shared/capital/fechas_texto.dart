import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dominio/fechas.dart';
import '../../core/l10n/l10n.dart';

/// «2 ene»; con año si no es el actual. Para lo que se escribe sin pantalla delante.
String fechaLegible(String? clave, String idioma) {
  final DateTime? d = deClave(clave);
  if (d == null) return '—';
  return (d.year == hoy().year ? DateFormat.MMMd(idioma) : DateFormat.yMMMd(idioma)).format(d);
}

/// Fechas y plazos como se leen en la interfaz.
extension FechasTexto on BuildContext {
  String get _idioma => Localizations.localeOf(this).languageCode;

  /// «2 ene»; con año si no es el actual.
  String fechaCorta(String? clave) => fechaLegible(clave, _idioma);

  /// «Hoy», «Ayer» o «lunes, 28 de diciembre».
  String diaLargo(String clave) {
    final DateTime? d = deClave(clave);
    if (d == null) return clave;
    final int n = diasEntre(d, hoy());
    if (n == 0) return l10n.capHoy;
    if (n == 1) return l10n.capAyer;
    return _mayuscula(
      (d.year == hoy().year ? DateFormat.MMMMEEEEd(_idioma) : DateFormat.yMMMMd(_idioma)).format(d),
    );
  }

  /// «hoy», «mañana», «en 5 días» o «hace 3 días».
  String cuando(String clave) {
    final DateTime? d = deClave(clave);
    if (d == null) return '';
    final int n = diasEntre(hoy(), d);
    return n < 0 ? tc.comun.haceDias(-n) : tc.comun.enDias(n);
  }

  /// `2026-12` → «dic».
  String mesCorto(String mes) =>
      _mayuscula(DateFormat.MMM(_idioma).format(deClave('$mes-01') ?? hoy()).replaceAll('.', ''));

  /// `2026-12` → «diciembre de 2026», para dentro de una frase.
  String mesYAno(String mes) =>
      DateFormat.yMMMM(_idioma).format(deClave('${mes.substring(0, 7)}-01') ?? hoy());

  /// «Arriendo, Luz y Agua».
  String enumerar(List<String> v) {
    final List<String> w = v.toSet().toList();
    if (w.length < 2) return w.join();
    final String y = switch (_idioma) {
      'en' => 'and',
      'pt' => 'e',
      _ => RegExp('^h?i(?![aeou])', caseSensitive: false).hasMatch(w.last) ? 'e' : 'y',
    };
    return '${w.sublist(0, w.length - 1).join(', ')} $y ${w.last}';
  }

  /// «jueves, 14 de enero», para dentro de una frase.
  String diaDeLaSemana(String clave) =>
      DateFormat.MMMMEEEEd(_idioma).format(deClave(clave) ?? hoy());

  /// `2026-12` → «Diciembre».
  String mesLargo(String mes) =>
      _mayuscula(DateFormat.MMMM(_idioma).format(deClave('$mes-01') ?? hoy()));
}

String _mayuscula(String t) => t.isEmpty ? t : t[0].toUpperCase() + t.substring(1);
