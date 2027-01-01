import 'package:flutter_test/flutter_test.dart';
import 'package:nb_capital/core/dominio/fechas.dart';
import 'package:nb_capital/shared/utils/date_time_extensions.dart';

/// Fechas límite. Estas pruebas tienen sentido en cualquier zona horaria y se
/// ejecutan también con `TZ=Europe/Madrid` (cambios de horario) y
/// `TZ=Pacific/Chatham` (desfase +13:45) en la verificación de la app.
void main() {
  group('Aritmética de calendario', () {
    test('el día anterior al de un cambio de horario es el día anterior', () {
      for (final (DateTime d, String expected) in <(DateTime, String)>[
        (DateTime(2026, 3, 30), '2026-03-29'), // tras el cambio de marzo (Europa)
        (DateTime(2026, 10, 26), '2026-10-25'), // tras el cambio de octubre (Europa)
        (DateTime(2026, 3, 9), '2026-03-08'), // EE. UU.
        (DateTime(2026, 1, 1), '2025-12-31'),
        (DateTime(2028, 3, 1), '2028-02-29'),
      ]) {
        expect(d.addDays(-1).dateKey, expected);
      }
      expect(DateTime(2026, 3, 28, 23, 30).addDays(1).dateKey, '2026-03-29');
      expect(DateTime(2027, 12, 31).addDays(1).dateKey, '2028-01-01');
    });

    test('días de calendario entre fechas con distinto desfase horario', () {
      expect(DateTime(2026, 3, 30, 0, 30).calendarDaysSince(DateTime(2026, 3, 29, 23, 50)), 1);
      expect(DateTime(2026, 10, 26, 0, 10).calendarDaysSince(DateTime(2026, 10, 25, 1)), 1);
      expect(DateTime(2028, 3, 1).calendarDaysSince(DateTime(2028, 2, 28)), 2);
      expect(DateTime(2026, 1, 1).calendarDaysSince(DateTime(2026, 1, 1, 23, 59)), 0);
    });

    test('una semana de lunes a domingo que cruza el año', () {
      final DateTime thursday = DateTime(2026, 12, 31);
      final DateTime monday = thursday.addDays(1 - thursday.weekday);
      expect(monday.dateKey, '2026-12-28');
      expect(monday.addDays(6).dateKey, '2027-01-03');
    });
  });

  group('Meses de dinero', () {
    test('el fin de mes no se desborda al mes siguiente', () {
      expect(clave(masMeses(DateTime(2026, 1, 31), 1)), '2026-02-28');
      expect(clave(masMeses(DateTime(2028, 1, 31), 1)), '2028-02-29');
      expect(clave(masMeses(DateTime(2026, 12, 31), 2)), '2027-02-28');
    });

    test('una clave imposible no es una fecha', () {
      for (final String mala in <String>['', '2026-13-01', '2026-02-30', 'ayer', '2026-2-3']) {
        expect(deClave(mala), isNull, reason: mala);
      }
      expect(deClave('2028-02-29'), DateTime(2028, 2, 29));
    });
  });
}
