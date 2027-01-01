import 'dart:io';

import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/database/app_database.dart';
import '../../core/dominio/cuaderno.dart';
import '../../core/dominio/dinero.dart';
import '../../core/dominio/fechas.dart';
import '../../core/l10n/l10n.dart';

/// Una fecha para quien recibe el recibo: «20 nov 2026», no «2026-11-20».
String _fecha(String clave, AppLocalizations l10n) {
  final DateTime? d = deClave(clave);
  return d == null ? clave : DateFormat.yMMMd(l10n.localeName).format(d);
}

/// El recibo de un acuerdo de El Cuaderno, para quien lo paga. Se hace en el teléfono.
String reciboEnTexto(AcuerdoConAbonos a, TextosCapital tc, AppLocalizations l10n) {
  final String m = a.fila.currency;
  final Cuota? c = a.proxima;
  return <String>[
    '${tc.cuaderno.tipos[a.fila.kind]} · ${a.fila.description}',
    '${tc.comun.total}: ${dinero(a.aCobrar, m)}',
    '${tc.comun.pagado}: ${dinero(a.pagado, m)}',
    '${tc.comun.saldo}: ${dinero(a.saldo, m)}',
    if (c != null) '${l10n.capReciboProxima}: ${dinero(c.falta, m)} (${_fecha(c.fecha, l10n)})',
  ].join('\n');
}

/// Con [enTira] el papel mide lo que mide el recibo, que es como se ve bien en un chat.
Future<Uint8List> reciboEnPdf(
  AcuerdoConAbonos a,
  String remitente,
  TextosCapital tc,
  AppLocalizations l10n, {
  bool enTira = false,
}) async {
  Future<pw.Font> letra(String n) async =>
      pw.Font.ttf(await rootBundle.load('assets/fonts/recibo/$n.ttf'));
  final pw.Font normal = await letra('Manrope-Medium');
  final pw.Font fuerteUi = await letra('Manrope-Bold');
  final pw.Font titulo = await letra('SpaceGrotesk-Bold');
  const PdfColor tinta = PdfColor.fromInt(0xFF17211D), suave = PdfColor.fromInt(0xFF5B6B64);
  const PdfColor acento = PdfColor.fromInt(0xFF0F7A5A), linea = PdfColor.fromInt(0xFFD5DED9);
  final Acuerdo f = a.fila;
  String m(int x) => dinero(x, f.currency);
  pw.Widget fila(String k, String v, {bool fuerte = false}) => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 3.5),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: <pw.Widget>[
        pw.Expanded(
          child: pw.Text(k, style: const pw.TextStyle(color: suave, fontSize: 11)),
        ),
        pw.SizedBox(width: 12),
        pw.Text(
          v,
          style: pw.TextStyle(
            fontSize: fuerte ? 14 : 11,
            color: fuerte ? acento : tinta,
            font: fuerte ? titulo : fuerteUi,
          ),
        ),
      ],
    ),
  );
  pw.Widget seccion(String t) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 16, bottom: 4),
    child: pw.Text(
      t,
      style: pw.TextStyle(font: titulo, fontSize: 13, color: tinta),
    ),
  );
  final List<Cuota> pendientes = a.cuotas.where((Cuota c) => c.pendiente).toList();
  // En una imagen no caben sesenta cuotas: las primeras dicen lo que hace falta.
  final int tope = enTira ? 8 : 1000;
  final List<pw.Widget> cuerpo = <pw.Widget>[
    pw.Container(height: 5, color: acento),
    pw.SizedBox(height: 18),
    pw.Text(
      l10n.capReciboTitulo,
      style: pw.TextStyle(font: titulo, fontSize: 21, color: tinta),
    ),
    pw.SizedBox(height: 4),
    pw.Text(
      '${tc.cuaderno.tipos[f.kind]} · ${f.description}',
      style: const pw.TextStyle(color: suave, fontSize: 12),
    ),
    pw.SizedBox(height: 14),
    fila(tc.cuaderno.imagen['de']!, remitente),
    fila(tc.cuaderno.imagen['para']!, a.cliente),
    fila(tc.cuaderno.primeraCuota, _fecha(f.startOn, l10n)),
    pw.Divider(color: linea, height: 18),
    if (f.interestBp > 0) ...<pw.Widget>[
      fila(tc.cuaderno.valor, m(f.totalMinor)),
      fila('${tc.laboratorio.interes} (${porcentaje(f.interestBp)})', m(a.aCobrar - f.totalMinor)),
    ],
    fila(tc.comun.total, m(a.aCobrar)),
    fila(tc.comun.pagado, m(a.pagado)),
    fila(tc.comun.saldo, m(a.saldo), fuerte: true),
    if (a.cerrado)
      pw.Padding(
        padding: const pw.EdgeInsets.only(top: 8),
        child: pw.Text(
          l10n.capReciboSaldado,
          style: pw.TextStyle(font: titulo, color: acento, fontSize: 13),
        ),
      ),
    if (a.abonos.isNotEmpty) ...<pw.Widget>[
      seccion(tc.cuaderno.abonos),
      for (final Abono x in a.abonos.take(tope))
        fila(
          <String>[_fecha(x.paidOn, l10n), if ((x.note ?? '').isNotEmpty) x.note!].join(' · '),
          m(x.amountMinor),
        ),
    ],
    if (pendientes.isNotEmpty) ...<pw.Widget>[
      seccion(l10n.capReciboPendientes),
      for (final Cuota c in pendientes.take(tope))
        fila('${tc.cuaderno.cuota(c.numero)} · ${_fecha(c.fecha, l10n)}', m(c.falta)),
    ],
    pw.SizedBox(height: 22),
    pw.Text(tc.cuaderno.imagen['generado']!, style: const pw.TextStyle(color: suave, fontSize: 9)),
  ];
  final pw.Document doc = pw.Document(
    title: '${l10n.capReciboTitulo} · ${a.cliente}',
    producer: 'NB Capital',
    theme: pw.ThemeData.withFont(base: normal, bold: fuerteUi),
  );
  if (enTira) {
    doc.addPage(
      pw.Page(
        pageFormat: const PdfPageFormat(380, double.infinity, marginAll: 26),
        build: (_) =>
            pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: cuerpo),
      ),
    );
  } else {
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.copyWith(
          marginLeft: 56,
          marginRight: 56,
          marginTop: 52,
          marginBottom: 52,
        ),
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        build: (_) => cuerpo,
      ),
    );
  }
  return doc.save();
}

/// El mismo recibo como imagen PNG.
Future<Uint8List> reciboEnImagen(
  AcuerdoConAbonos a,
  String remitente,
  TextosCapital tc,
  AppLocalizations l10n,
) async {
  final Uint8List pdf = await reciboEnPdf(a, remitente, tc, l10n, enTira: true);
  final PdfRaster hoja = await Printing.raster(pdf, pages: <int>[0], dpi: 200).first;
  return hoja.toPng();
}

/// Entrega un archivo a la hoja de compartir del teléfono.
Future<void> compartirArchivo(Uint8List datos, String nombre) async {
  final String limpio = nombre.replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1f]'), ' ').trim();
  final Directory carpeta = Directory(p.join((await getTemporaryDirectory()).path, 'compartir'));
  if (carpeta.existsSync()) carpeta.deleteSync(recursive: true);
  carpeta.createSync(recursive: true);
  final File f = File(p.join(carpeta.path, limpio))..writeAsBytesSync(datos);
  await SharePlus.instance.share(ShareParams(files: <XFile>[XFile(f.path)]));
}

Future<void> compartirTexto(String texto) => SharePlus.instance.share(ShareParams(text: texto));
