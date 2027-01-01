import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/database/app_database.dart';
import '../../core/dominio/dinero.dart';
import '../../core/dominio/mostrador.dart';
import '../../core/l10n/l10n.dart';
import '../../shared/capital/formulario.dart';
import '../cuaderno/recibos.dart';

/// Lo que se escribe en el recibo de una venta, en el idioma de la app.
class TextosDeRecibo {
  TextosDeRecibo(this.venta, this.negocio, this.t, String idioma)
    : fecha = DateFormat.yMMMd(idioma).add_Hm().format(
        // La hora de quien vendió, tal como quedó escrita: sin pasarla por otra zona.
        DateTime.parse(venta.cuando.substring(0, 19)),
      );

  final Venta venta;
  final Negocio? negocio;
  final TextosExperienciasMostrador t;
  final String fecha;

  String get titulo => negocio?.nombre ?? t.recibo;
  String get metodo => t.metodos[venta.metodo] ?? '';
  String monto(int n) => dinero(n, venta.moneda, siempre: true);

  /// Cada renglón con lo que vale.
  List<(String, String)> get lineas => <(String, String)>[
    for (final LineaDeVenta l in venta.lineas)
      (l.cantidad == 1 ? l.nombre : '${l.cantidad} × ${l.nombre}', monto(l.cantidad * l.precio)),
    if (venta.descuento > 0) (t.descuento, monto(-venta.descuento)),
  ];

  String get texto => <String>[
    titulo,
    if ((negocio?.contacto ?? '').isNotEmpty) negocio!.contacto!,
    fecha,
    if (venta.cliente case final String c) t.reciboPara(c),
    '',
    for (final (String k, String v) in lineas) '$k: $v',
    '${t.total}: ${monto(venta.total)} ($metodo)',
    '',
    t.gracias,
    t.reciboPie,
  ].join('\n');
}

/// El logo como PNG, que es lo que el generador de documentos lee siempre: uno en WebP lo
/// dejaría fuera. `null` si no se puede leer: el recibo sale sin logo antes que fallar.
Future<Uint8List?> _logoEnPng(String? logo) async {
  if (logo == null) return null;
  try {
    final ui.Codec c = await ui.instantiateImageCodec(
      base64Decode(logo.substring(logo.indexOf(',') + 1)),
    );
    final ui.Image imagen = (await c.getNextFrame()).image;
    final ByteData? png = await imagen.toByteData(format: ui.ImageByteFormat.png);
    imagen.dispose();
    c.dispose();
    return png?.buffer.asUint8List();
  } on Exception {
    return null;
  }
}

/// El recibo en una hoja a su medida; en un chat se ve entero.
Future<Uint8List> reciboDeVentaEnPdf(TextosDeRecibo r) async {
  final PapelDeRecibo papel = await PapelDeRecibo.cargar();
  final Uint8List? logo = await _logoEnPng(r.negocio?.logo);
  return papel.enTira(r.titulo, <pw.Widget>[
    if (logo != null)
      pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 12),
        child: pw.Align(
          alignment: pw.Alignment.centerLeft,
          child: pw.Image(pw.MemoryImage(logo), height: 56),
        ),
      ),
    papel.titular(r.titulo),
    if ((r.negocio?.contacto ?? '').isNotEmpty) papel.suave(r.negocio!.contacto!),
    papel.suave(r.fecha),
    if (r.venta.cliente case final String c) papel.suave(r.t.reciboPara(c)),
    papel.raya(),
    for (final (String k, String v) in r.lineas) papel.fila(k, v),
    papel.raya(),
    papel.fila(r.t.total, r.monto(r.venta.total), fuerte: true),
    papel.fila(r.t.comoPaga, r.metodo),
    pw.SizedBox(height: 18),
    papel.cierre(r.t.gracias),
    papel.pie(r.t.reciboPie),
  ]);
}

/// Elegir cómo mandar el recibo de una venta y entregarlo.
Future<void> compartirVenta(BuildContext context, WidgetRef ref, Venta v) async {
  final AppLocalizations l10n = context.l10n;
  final TextosExperienciasMostrador t = context.tx.mostrador;
  final (String,)? como = await elegirDe<String>(
    context,
    titulo: t.recibo,
    valor: null,
    opciones: <String, String>{
      'imagen': l10n.capReciboImagen,
      'pdf': l10n.capReciboPdf,
      'texto': l10n.capReciboTexto,
    },
    iconos: (String x) => switch (x) {
      'imagen' => Icons.image_outlined,
      'pdf' => Icons.picture_as_pdf_outlined,
      _ => Icons.notes_rounded,
    },
  );
  if (como == null || !context.mounted) return;
  await intentar(context, () async {
    final Negocio? n = await ref.read(appDatabaseProvider).negocio();
    final TextosDeRecibo r = TextosDeRecibo(v, n, t, l10n.localeName);
    final String nombre = '${t.recibo} ${v.cuando.substring(0, 10)}';
    switch (como.$1) {
      case 'imagen':
        await compartirArchivo(await pdfEnImagen(await reciboDeVentaEnPdf(r)), '$nombre.png');
      case 'pdf':
        await compartirArchivo(await reciboDeVentaEnPdf(r), '$nombre.pdf');
      default:
        await compartirTexto(r.texto);
    }
  });
}
