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
    '${tc.comun.total}: ${dinero(a.aCobrar, m, siempre: true)}',
    '${tc.comun.pagado}: ${dinero(a.pagado, m, siempre: true)}',
    '${tc.comun.saldo}: ${dinero(a.saldo, m, siempre: true)}',
    if (c != null)
      '${l10n.capReciboProxima}: ${dinero(c.falta, m, siempre: true)} (${_fecha(c.fecha, l10n)})',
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
  final PapelDeRecibo papel = await PapelDeRecibo.cargar();
  final Acuerdo f = a.fila;
  String m(int x) => dinero(x, f.currency, siempre: true);
  final pw.Widget Function(String k, String v, {bool fuerte}) fila = papel.fila;
  final List<Cuota> pendientes = a.cuotas.where((Cuota c) => c.pendiente).toList();
  // En una imagen no caben sesenta cuotas: las primeras dicen lo que hace falta.
  final int tope = enTira ? 8 : 1000;
  final List<pw.Widget> cuerpo = <pw.Widget>[
    papel.titular(l10n.capReciboTitulo),
    papel.suave('${tc.cuaderno.tipos[f.kind]} · ${f.description}'),
    pw.SizedBox(height: 14),
    fila(tc.cuaderno.imagen['de']!, remitente),
    fila(tc.cuaderno.imagen['para']!, a.cliente),
    fila(tc.cuaderno.primeraCuota, _fecha(f.startOn, l10n)),
    papel.raya(),
    if (f.interestBp > 0) ...<pw.Widget>[
      fila(tc.cuaderno.valor, m(f.totalMinor)),
      fila('${tc.laboratorio.interes} (${porcentaje(f.interestBp)})', m(a.aCobrar - f.totalMinor)),
    ],
    fila(tc.comun.total, m(a.aCobrar)),
    fila(tc.comun.pagado, m(a.pagado)),
    fila(tc.comun.saldo, m(a.saldo), fuerte: true),
    if (a.cerrado) papel.cierre(l10n.capReciboSaldado),
    if (a.abonos.isNotEmpty) ...<pw.Widget>[
      papel.seccion(tc.cuaderno.abonos),
      for (final Abono x in a.abonos.take(tope))
        fila(
          <String>[_fecha(x.paidOn, l10n), if ((x.note ?? '').isNotEmpty) x.note!].join(' · '),
          m(x.amountMinor),
        ),
    ],
    if (pendientes.isNotEmpty) ...<pw.Widget>[
      papel.seccion(l10n.capReciboPendientes),
      for (final Cuota c in pendientes.take(tope))
        fila('${tc.cuaderno.cuota(c.numero)} · ${_fecha(c.fecha, l10n)}', m(c.falta)),
    ],
    pw.SizedBox(height: 12),
    papel.pie(tc.cuaderno.imagen['generado']!),
  ];
  final String titulo = '${l10n.capReciboTitulo} · ${a.cliente}';
  return enTira ? papel.enTira(titulo, cuerpo) : papel.enHojas(titulo, cuerpo);
}

/// Las letras, los colores y las piezas de cualquier recibo que sale de la app.
class PapelDeRecibo {
  PapelDeRecibo._(this._normal, this._fuerte, this._titulo);

  final pw.Font _normal;
  final pw.Font _fuerte;
  final pw.Font _titulo;

  static const PdfColor _tinta = PdfColor.fromInt(0xFF17211D);
  static const PdfColor _suave = PdfColor.fromInt(0xFF5B6B64);
  static const PdfColor _acento = PdfColor.fromInt(0xFF0F7A5A);
  static const PdfColor _linea = PdfColor.fromInt(0xFFD5DED9);

  static Future<PapelDeRecibo> cargar() async {
    Future<pw.Font> letra(String n) async =>
        pw.Font.ttf(await rootBundle.load('assets/fonts/recibo/$n.ttf'));
    return PapelDeRecibo._(
      await letra('Manrope-Medium'),
      await letra('Manrope-Bold'),
      await letra('SpaceGrotesk-Bold'),
    );
  }

  pw.Widget titular(String t) => pw.Text(
    t,
    style: pw.TextStyle(font: _titulo, fontSize: 21, color: _tinta),
  );

  pw.Widget suave(String t) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 4),
    child: pw.Text(t, style: const pw.TextStyle(color: _suave, fontSize: 12)),
  );

  pw.Widget raya() => pw.Divider(color: _linea, height: 18);

  pw.Widget seccion(String t) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 16, bottom: 4),
    child: pw.Text(
      t,
      style: pw.TextStyle(font: _titulo, fontSize: 13, color: _tinta),
    ),
  );

  pw.Widget cierre(String t) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 8),
    child: pw.Text(
      t,
      style: pw.TextStyle(font: _titulo, color: _acento, fontSize: 13),
    ),
  );

  pw.Widget pie(String t) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 10),
    child: pw.Text(t, style: const pw.TextStyle(color: _suave, fontSize: 9)),
  );

  pw.Widget fila(String k, String v, {bool fuerte = false}) => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 3.5),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: <pw.Widget>[
        pw.Expanded(
          child: pw.Text(k, style: const pw.TextStyle(color: _suave, fontSize: 11)),
        ),
        pw.SizedBox(width: 12),
        pw.Text(
          v,
          style: pw.TextStyle(
            fontSize: fuerte ? 14 : 11,
            color: fuerte ? _acento : _tinta,
            font: fuerte ? _titulo : _fuerte,
          ),
        ),
      ],
    ),
  );

  pw.Document _documento(String titulo) => pw.Document(
    title: titulo,
    producer: 'NB Capital',
    theme: pw.ThemeData.withFont(base: _normal, bold: _fuerte),
  );

  static final pw.Widget _franja = pw.Container(
    height: 5,
    color: _acento,
    margin: const pw.EdgeInsets.only(bottom: 18),
  );

  /// Una sola hoja que mide lo que mide el recibo.
  Future<Uint8List> enTira(String titulo, List<pw.Widget> cuerpo) =>
      (_documento(titulo)..addPage(
            pw.Page(
              pageFormat: const PdfPageFormat(380, double.infinity, marginAll: 26),
              build: (_) => pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                children: <pw.Widget>[_franja, ...cuerpo],
              ),
            ),
          ))
          .save();

  Future<Uint8List> enHojas(String titulo, List<pw.Widget> cuerpo) =>
      (_documento(titulo)..addPage(
            pw.MultiPage(
              pageFormat: PdfPageFormat.a4.copyWith(
                marginLeft: 56,
                marginRight: 56,
                marginTop: 52,
                marginBottom: 52,
              ),
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              build: (_) => <pw.Widget>[_franja, ...cuerpo],
            ),
          ))
          .save();
}

Future<Uint8List> pdfEnImagen(Uint8List pdf) async =>
    (await Printing.raster(pdf, pages: <int>[0], dpi: 200).first).toPng();

/// El mismo recibo como imagen PNG.
Future<Uint8List> reciboEnImagen(
  AcuerdoConAbonos a,
  String remitente,
  TextosCapital tc,
  AppLocalizations l10n,
) async => pdfEnImagen(await reciboEnPdf(a, remitente, tc, l10n, enTira: true));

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
