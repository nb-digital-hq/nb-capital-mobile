import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dominio/mostrador.dart';
import '../../core/l10n/l10n.dart';
import '../theme/sc_colors.dart';
import '../theme/sc_estilo.dart';
import '../theme/sc_tokens.dart';
import 'piezas.dart';

String? _tipo(Uint8List b) => switch (b) {
  [0xFF, 0xD8, 0xFF, ...] => 'jpeg',
  [0x89, 0x50, 0x4E, 0x47, ...] => 'png',
  [0x52, 0x49, 0x46, 0x46, _, _, _, _, 0x57, 0x45, 0x42, 0x50, ...] => 'webp',
  _ => null,
};

String _enlace(String tipo, Uint8List b) => 'data:image/$tipo;base64,${base64Encode(b)}';

/// Reduce una foto para guardarla dentro de su fila, porque viaja con ella al otro equipo.
/// `null` si no es una imagen que se pueda leer.
Future<String?> imagenPequena(Uint8List original) async {
  final String? tipo = _tipo(original);
  if (tipo != null) {
    final String entera = _enlace(tipo, original);
    if (imagenPequenaOk(entera)) return entera;
  }
  // El teléfono ya la devuelve reducida; aquí solo llegan las que aun así no caben.
  try {
    for (final int lado in const <int>[224, 160, 112, 72]) {
      final ui.Codec c = await ui.instantiateImageCodecWithSize(
        await ui.ImmutableBuffer.fromUint8List(original),
        getTargetSize: (int w, int h) => w >= h
            ? ui.TargetImageSize(width: w < lado ? w : lado)
            : ui.TargetImageSize(height: h < lado ? h : lado),
      );
      final ui.Image imagen = (await c.getNextFrame()).image;
      final ByteData? png = await imagen.toByteData(format: ui.ImageByteFormat.png);
      imagen.dispose();
      c.dispose();
      if (png == null) return null;
      final String v = _enlace('png', png.buffer.asUint8List());
      if (imagenPequenaOk(v)) return v;
    }
  } on Exception {
    return null;
  }
  return null;
}

/// Una foto guardada en su fila. Solo se descifra cuando cambia.
class FotoPequena extends StatefulWidget {
  const FotoPequena(this.datos, {super.key, this.ajuste = BoxFit.cover});

  final String datos;
  final BoxFit ajuste;

  @override
  State<FotoPequena> createState() => _FotoPequenaState();
}

class _FotoPequenaState extends State<FotoPequena> {
  late Uint8List _bytes = _leer();

  Uint8List _leer() => base64Decode(widget.datos.substring(widget.datos.indexOf(',') + 1));

  @override
  void didUpdateWidget(FotoPequena viejo) {
    super.didUpdateWidget(viejo);
    if (viejo.datos != widget.datos) _bytes = _leer();
  }

  @override
  Widget build(BuildContext context) => Image.memory(
    _bytes,
    fit: widget.ajuste,
    width: double.infinity,
    height: double.infinity,
    gaplessPlayback: true,
    excludeFromSemantics: true,
    errorBuilder: (BuildContext context, _, _) =>
        Icon(Icons.broken_image_outlined, color: context.sc.text3),
  );
}

/// Elegir, cambiar o quitar una foto pequeña dentro de un formulario.
class CampoFoto extends StatelessWidget {
  const CampoFoto({
    super.key,
    required this.etiqueta,
    required this.valor,
    required this.icono,
    required this.alCambiar,
  });

  final String etiqueta;
  final String? valor;
  final IconData icono;
  final ValueChanged<String?> alCambiar;

  Future<void> _elegir(BuildContext context) async {
    final String fallo = context.tx.mostrador.imagenFallo;
    String? v;
    try {
      final XFile? x = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 320,
        maxHeight: 320,
        imageQuality: 78,
      );
      if (x == null) return;
      v = await imagenPequena(await x.readAsBytes());
    } on Exception {
      v = null;
    }
    if (v != null) return alCambiar(v);
    if (context.mounted) avisar(context, fallo);
  }

  @override
  Widget build(BuildContext context) {
    final TextosExperienciasMostrador t = context.tx.mostrador;
    // Sin margen lateral: el texto del botón queda en línea con la etiqueta.
    const EdgeInsets borde = EdgeInsets.symmetric(vertical: ScSpace.s);
    return Row(
      children: <Widget>[
        MuestraArticulo(foto: valor, icono: icono, lado: 72),
        const SizedBox(width: ScSpace.m),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(etiqueta, style: context.type.label),
              Wrap(
                spacing: ScSpace.l,
                children: <Widget>[
                  TextButton(
                    onPressed: () => _elegir(context),
                    style: TextButton.styleFrom(padding: borde),
                    child: Text(t.elegirImagen),
                  ),
                  if (valor != null)
                    TextButton(
                      onPressed: () => alCambiar(null),
                      style: TextButton.styleFrom(
                        padding: borde,
                        foregroundColor: context.sc.danger,
                      ),
                      child: Text(t.quitarImagen),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// La foto de un artículo o, si no tiene, su icono.
class MuestraArticulo extends StatelessWidget {
  const MuestraArticulo({super.key, required this.foto, required this.icono, this.lado});

  final String? foto;
  final IconData icono;

  /// Sin lado, llena el sitio que le den.
  final double? lado;

  @override
  Widget build(BuildContext context) {
    final ScColors c = context.sc;
    return Container(
      width: lado,
      height: lado,
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c.isFlat ? null : c.accent.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(context.estilo.radioFila),
        border: c.isFlat ? Border.all(color: c.line2, width: 1.5) : null,
      ),
      child: switch (foto) {
        final String f => FotoPequena(f),
        null => Icon(icono, size: (lado ?? 88) * 0.42, color: c.isFlat ? c.text : c.accent),
      },
    );
  }
}
