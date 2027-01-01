import 'package:flutter/foundation.dart';

/// Los días se guardan como `AAAA-MM-DD` y las horas en ISO-8601 con la diferencia horaria
/// detrás de un espacio, igual que en el escritorio (ADR-004).

DateTime? _fijada;

/// La hora local. Única fuente de «ahora» en las reglas de dinero.
DateTime ahora() => _fijada ?? DateTime.now();

/// Detiene la hora en las pruebas; con `null` vuelve a correr.
@visibleForTesting
void fijarHora(DateTime? hora) => _fijada = hora;

DateTime hoy() {
  final DateTime a = ahora();
  return DateTime(a.year, a.month, a.day);
}

String _dos(int n) => n.toString().padLeft(2, '0');

/// `AAAA-MM-DD`.
String clave(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${_dos(d.month)}-${_dos(d.day)}';

/// El día de una clave, o `null` si no es una fecha real (el 31 de febrero no lo es).
DateTime? deClave(String? texto) {
  if (texto == null || texto.length < 10) return null;
  final RegExpMatch? m = _dia.firstMatch(texto);
  if (m == null) return null;
  final int a = int.parse(m[1]!), mes = int.parse(m[2]!), dia = int.parse(m[3]!);
  final DateTime d = DateTime(a, mes, dia);
  return d.year == a && d.month == mes && d.day == dia ? d : null;
}

final RegExp _dia = RegExp(r'^(\d{4})-(\d{2})-(\d{2})');

/// `2026-01-02T08:30:05.123 -05:00`.
String textoHora(DateTime h) {
  final int minutos = h.timeZoneOffset.inMinutes;
  final int m = minutos.abs();
  return '${clave(h)}T${_dos(h.hour)}:${_dos(h.minute)}:${_dos(h.second)}'
      '.${h.millisecond.toString().padLeft(3, '0')} '
      '${minutos < 0 ? '-' : '+'}${_dos(m ~/ 60)}:${_dos(m % 60)}';
}

/// Suma días de calendario, sin tropezar con los cambios de horario.
DateTime masDias(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

/// Días de calendario de [desde] a [hasta].
int diasEntre(DateTime desde, DateTime hasta) => DateTime.utc(
  hasta.year,
  hasta.month,
  hasta.day,
).difference(DateTime.utc(desde.year, desde.month, desde.day)).inDays;

int ultimoDia(int ano, int mes) => DateTime(ano, mes + 1, 0).day;

/// Suma meses; si el mes de llegada es más corto, cae en su último día.
DateTime masMeses(DateTime d, int n) {
  final DateTime primero = DateTime(d.year, d.month + n);
  return DateTime(
    primero.year,
    primero.month,
    d.day.clamp(1, ultimoDia(primero.year, primero.month)),
  );
}

/// El próximo día [dia] del mes desde [desde], incluido. Si el mes no lo tiene, su último día.
DateTime proximoDiaDelMes(DateTime desde, int dia) {
  DateTime enMes(int a, int m) => DateTime(a, m, dia.clamp(1, ultimoDia(a, m)));
  final DateTime este = enMes(desde.year, desde.month);
  if (!este.isBefore(DateTime(desde.year, desde.month, desde.day))) return este;
  final DateTime otro = DateTime(desde.year, desde.month + 1);
  return enMes(otro.year, otro.month);
}
