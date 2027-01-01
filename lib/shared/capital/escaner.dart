import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_zxing/flutter_zxing.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/platform/system_permissions.dart';
import '../theme/sc_tokens.dart';

/// Lee un código con la cámara y devuelve su texto. Todo ocurre en el teléfono: ninguna
/// imagen se guarda ni sale de aquí.
Future<String?> escanearCodigo(
  BuildContext context, {
  bool soloQr = true,
  String? titulo,
  String? ayuda,
}) => Navigator.of(context, rootNavigator: true).push<String>(
  MaterialPageRoute<String>(
    fullscreenDialog: true,
    builder: (_) => _Escaner(soloQr: soloQr, titulo: titulo, ayuda: ayuda),
  ),
);

/// El código de una foto que la persona eligió, o `null` si no hay ninguno.
Future<String?> codigoDeFoto(String ruta) async {
  final Code c = await zx.readBarcodeImagePathString(
    ruta,
    DecodeParams(format: Format.any, tryHarder: true, tryRotate: true, maxSize: 2000),
  );
  final String? t = c.text;
  return c.isValid && t != null && t.isNotEmpty ? t : null;
}

class _Escaner extends ConsumerStatefulWidget {
  const _Escaner({required this.soloQr, this.titulo, this.ayuda});

  final bool soloQr;
  final String? titulo;
  final String? ayuda;

  @override
  ConsumerState<_Escaner> createState() => _EscanerState();
}

class _EscanerState extends ConsumerState<_Escaner> {
  static const int _deTienda = Format.ean13 | Format.ean8 | Format.upca | Format.upce;

  CameraController? _camara;
  Exception? _error;
  bool _linterna = false, _leido = false;

  Future<void> _alternarLinterna() async {
    try {
      await _camara?.setFlashMode(_linterna ? FlashMode.off : FlashMode.torch);
      if (mounted) setState(() => _linterna = !_linterna);
    } on CameraException {
      // Hay teléfonos sin flash: el botón no cambia.
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final Exception? error = _error;
    final bool sinPermiso = error is CameraException && error.code.startsWith('CameraAccessDenied');
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(widget.titulo ?? l10n.capEscanear),
        actions: <Widget>[
          if (_camara != null)
            IconButton(
              tooltip: l10n.capLinterna,
              onPressed: () => unawaited(_alternarLinterna()),
              icon: Icon(_linterna ? Icons.flash_on_rounded : Icons.flash_off_rounded),
            ),
        ],
      ),
      body: error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(Icons.no_photography_outlined, color: Colors.white, size: 40),
                    const SizedBox(height: ScSpace.m),
                    Text(
                      sinPermiso ? l10n.scanCameraDeniedTitle : l10n.scanCameraErrorTitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      sinPermiso ? l10n.scanCameraDeniedBody : l10n.scanCameraErrorBody,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xCCFFFFFF), fontSize: 14, height: 1.35),
                    ),
                    if (sinPermiso) ...<Widget>[
                      const SizedBox(height: ScSpace.l),
                      OutlinedButton.icon(
                        onPressed: () =>
                            unawaited(ref.read(systemPermissionsProvider).openAppSettings()),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white, width: 1.5),
                        ),
                        icon: const Icon(Icons.settings_outlined),
                        label: Text(l10n.scanOpenSettings),
                      ),
                    ],
                  ],
                ),
              ),
            )
          : Stack(
              fit: StackFit.expand,
              children: <Widget>[
                ReaderWidget(
                  codeFormat: widget.soloQr ? Format.qrCode : _deTienda,
                  tryHarder: true,
                  tryRotate: true,
                  showGallery: false,
                  showToggleCamera: false,
                  showFlashlight: false,
                  cropPercent: widget.soloQr ? 0.7 : 0.8,
                  scanDelay: const Duration(milliseconds: 200),
                  loading: const ColoredBox(color: Colors.black),
                  onControllerCreated: (CameraController? c, Exception? e) {
                    if (!mounted) return;
                    setState(() {
                      _camara = c;
                      _error = e;
                    });
                  },
                  onScan: (Code c) {
                    final String? texto = c.text?.trim();
                    if (_leido || !c.isValid || texto == null || texto.isEmpty) return;
                    _leido = true;
                    unawaited(HapticFeedback.mediumImpact());
                    Navigator.of(context).pop(texto);
                  },
                ),
                Positioned(
                  left: 24,
                  right: 24,
                  bottom: 32,
                  child: SafeArea(
                    child: Text(
                      widget.ayuda ?? l10n.capEscanearAyuda,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.35),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
