import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

/// Canales nativos propios de la app. En los tests no hay código Android: se
/// responden con `null` (equivalente a "no disponible") de forma inmediata para
/// que los widget tests no esperen respuestas del bucle real de eventos.
const List<String> _nativeChannels = <String>[
  'com.nb.capital/widgets',
  'com.nb.capital/suite',
  'com.nb.capital/system',
  'com.nb.capital/notifications',
];

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  final TestWidgetsFlutterBinding binding = TestWidgetsFlutterBinding.ensureInitialized();
  // Las pruebas verifican los textos en español, el idioma fuente: el idioma
  // "del sistema" del entorno de pruebas se fija a español.
  binding.platformDispatcher.localesTestValue = const <Locale>[Locale('es')];
  binding.platformDispatcher.localeTestValue = const Locale('es');
  for (final String name in _nativeChannels) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      MethodChannel(name),
      (MethodCall call) async => null,
    );
  }
  for (final String idioma in <String>['es', 'en', 'pt']) {
    await initializeDateFormatting(idioma);
  }
  await testMain();
}
