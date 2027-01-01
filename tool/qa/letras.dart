import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Carga las letras de verdad: sin ellas, las pruebas dibujan cuadritos.
Future<void> cargarLetras() async {
  final Map<String, List<String>> familias = <String, List<String>>{};
  for (final String l in File('pubspec.yaml').readAsLinesSync()) {
    final RegExpMatch? f = RegExp(r'- family: (.+)').firstMatch(l);
    if (f != null) familias[f.group(1)!.trim()] = <String>[];
    final RegExpMatch? a = RegExp(r'- asset: (\S+)').firstMatch(l);
    if (a != null && familias.isNotEmpty) familias.values.last.add(a.group(1)!);
  }
  final String sdk = File(Platform.resolvedExecutable).parent.parent.parent.parent.path;
  final Directory material = Directory('$sdk/artifacts/material_fonts');
  if (material.existsSync()) {
    familias['MaterialIcons'] = <String>['${material.path}/MaterialIcons-Regular.otf'];
  }
  for (final MapEntry<String, List<String>> f in familias.entries) {
    final FontLoader c = FontLoader(f.key);
    for (final String ruta in f.value) {
      c.addFont(Future<ByteData>.value(ByteData.sublistView(File(ruta).readAsBytesSync())));
    }
    await c.load();
  }
}

/// Sin teléfono no hay quien diga la versión instalada: contesta la de `pubspec.yaml`.
void laVersionDeVerdad() {
  final String version = File('pubspec.yaml')
      .readAsLinesSync()
      .firstWhere((String l) => l.startsWith('version: '))
      .substring('version: '.length)
      .split('+')
      .first;
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
    const MethodChannel('com.nb.capital/updater'),
    (MethodCall c) async => c.method == 'info'
        ? <String, Object>{
            'version': version,
            'abis': <String>['arm64-v8a'],
          }
        : null,
  );
}
