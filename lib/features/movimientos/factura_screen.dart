import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dominio/dinero.dart';
import '../../core/importar/extracto.dart';
import '../../core/importar/factura.dart';
import '../../core/l10n/l10n.dart';
import '../../shared/capital/escaner.dart';
import '../../shared/capital/fechas_texto.dart';
import '../../shared/capital/formulario.dart';
import '../../shared/capital/piezas.dart';
import '../../shared/theme/sc_tokens.dart';
import '../../shared/widgets/sub_header.dart';
import '../../shared/widgets/tarjeta_base.dart';
import 'nuevo_screen.dart';

/// Una compra desde el QR de su factura electrónica o su ticket en PDF o texto.
class FacturaScreen extends StatefulWidget {
  const FacturaScreen({super.key});

  @override
  State<FacturaScreen> createState() => _FacturaScreenState();
}

class _FacturaScreenState extends State<FacturaScreen> {
  String _texto = '';
  Factura? _factura;

  void _leer(String? texto) {
    if (texto == null || !mounted) return;
    final Factura? f = leerQrDian(texto) ?? leerTicket(texto);
    setState(() => _factura = f);
    if (f == null) avisar(context, context.tc.factura.noLeida);
  }

  Future<void> _foto() async {
    final XFile? x = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (x == null) return;
    final String? t = await codigoDeFoto(x.path);
    _leer(t ?? '');
  }

  Future<void> _ticket() async {
    final PlatformFile? f = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: <String>['pdf', 'txt'],
    );
    final String? ruta = f?.path;
    if (ruta == null) return;
    try {
      _leer(textoDeArchivo(await File(ruta).readAsBytes()));
    } on Exception {
      _leer('');
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextosCapital tc = context.tc;
    final TextosCapitalFactura t = tc.factura;
    final Factura? f = _factura;
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SubHeader(title: t.titulo, fallbackRoute: '/movimientos'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 32),
                children: <Widget>[
                  TarjetaBase(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Text(context.l10n.capFacturaTexto, style: context.type.body),
                        const SizedBox(height: ScSpace.l),
                        FilledButton.icon(
                          onPressed: () async => _leer(
                            await escanearCodigo(
                              context,
                              titulo: t.titulo,
                              ayuda: context.l10n.capFacturaAyuda,
                            ),
                          ),
                          icon: const Icon(Icons.qr_code_scanner_rounded, size: 20),
                          label: Text(context.l10n.capEscanear),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: () => unawaited(_foto()),
                          icon: const Icon(Icons.image_outlined, size: 20),
                          label: Text(t.foto),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: () => unawaited(_ticket()),
                          icon: const Icon(Icons.description_outlined, size: 20),
                          label: Text(t.ticket),
                        ),
                        const SizedBox(height: ScSpace.l),
                        CampoTexto(
                          etiqueta: t.texto,
                          valor: _texto,
                          lineas: 5,
                          alCambiar: (String v) => setState(() => _texto = v),
                        ),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TextButton(
                            onPressed: _texto.trim().isEmpty ? null : () => _leer(_texto),
                            child: Text(t.leer),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (f != null)
                    TarjetaBase(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Cifra(
                            rotulo: tc.comun.total,
                            valor: dinero(f.total, monedaPrincipal, siempre: true),
                            grande: true,
                          ),
                          const SizedBox(height: ScSpace.l),
                          RejillaCifras(<Widget>[
                            if (f.comercio != null) Cifra(rotulo: t.comercio, valor: f.comercio!),
                            if (f.numero != null) Cifra(rotulo: t.numero, valor: f.numero!),
                            if (f.fecha != null)
                              Cifra(rotulo: tc.comun.fecha, valor: context.fechaCorta(f.fecha)),
                            if (f.nit != null) Cifra(rotulo: t.emisor, valor: f.nit!),
                            if (f.iva != null)
                              Cifra(
                                rotulo: t.iva,
                                valor: dinero(f.iva, monedaPrincipal, siempre: true),
                              ),
                          ]),
                          const SizedBox(height: ScSpace.l),
                          FilledButton(
                            onPressed: f.total == null
                                ? null
                                : () => context.pushReplacement(
                                    '/nuevo',
                                    extra: BorradorMovimiento(
                                      monto: f.total,
                                      fecha: f.fecha,
                                      descripcion:
                                          f.comercio ?? '${t.titulo} ${f.numero ?? ''}'.trim(),
                                      comercio: f.comercio,
                                      documento: f.cufe,
                                      origen: f.cufe == null ? 'receipt' : 'qr_dian',
                                    ),
                                  ),
                            child: Text(t.usar),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
