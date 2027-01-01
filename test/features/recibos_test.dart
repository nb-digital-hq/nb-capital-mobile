import 'dart:ui';

import 'package:nb_capital/core/dominio/cuaderno.dart';
import 'package:nb_capital/core/l10n/l10n.dart';
import 'package:nb_capital/features/cuaderno/recibos.dart';

import '../dominio/base_de_prueba.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final String idioma in <String>['es', 'en', 'pt']) {
    test('el recibo se entiende sin la app ($idioma)', () async {
      final AppDatabase db = await baseConPerfil();
      final int cliente = await db.guardarCliente('Marta Ríos');
      await db.crearAcuerdo(
        cliente: cliente,
        tipo: 'loan',
        descripcion: 'Nevera',
        total: 100000000,
        moneda: 'COP',
        interesBp: 1000,
        cuotas: 60,
        cadaDias: 30,
        inicio: '2026-11-20',
      );
      final AcuerdoConAbonos a = (await db.acuerdos()).single;
      final AppLocalizations l10n = lookupAppLocalizations(Locale(idioma));
      final TextosCapital tc = textosDe(idioma);

      final String texto = reciboEnTexto(a, tc, l10n);
      expect(texto, contains('Nevera'));
      expect(texto, contains('1.100.000'), reason: 'el total lleva el interés');
      expect(texto, contains('2026'));
      expect(texto, isNot(contains('2026-11-20')), reason: 'la fecha se escribe, no se codifica');

      for (final bool tira in <bool>[false, true]) {
        final List<int> pdf = await reciboEnPdf(a, 'Nate', tc, l10n, enTira: tira);
        expect(String.fromCharCodes(pdf.take(5)), '%PDF-');
      }
    });
  }
}
