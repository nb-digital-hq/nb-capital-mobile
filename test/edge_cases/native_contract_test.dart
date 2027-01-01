import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Contrato entre Dart y el código nativo de Android: si un método se renombra
/// en un lado y no en el otro, en el teléfono la llamada falla en silencio
/// (el puente responde "no disponible"). Estas pruebas leen ambos lados.
final RegExp _dartCall = RegExp(
  r"""(?:_invoke(?:<[^>]+>)?|callNative<[^>]+>\(\s*\w+,)\s*\(?\s*'([a-zA-Z]+)'""",
);

Set<String> _kotlinHandlers(String source, String handler) {
  final int start = source.indexOf('private fun $handler(');
  final int end = source.indexOf('\n    private fun ', start + 1);
  final String body = source.substring(start, end < 0 ? source.length : end);
  return RegExp(r'"([a-zA-Z]+)" ->').allMatches(body).map((RegExpMatch m) => m.group(1)!).toSet();
}

Set<String> _dartMethods(List<String> files) => <String>{
  for (final String f in files)
    for (final RegExpMatch m in _dartCall.allMatches(File(f).readAsStringSync())) m.group(1)!,
};

void main() {
  final String activity = File('android/app/src/main/kotlin/com/nb/capital/MainActivity.kt')
      .readAsStringSync();

  test('los canales nativos existen con el mismo nombre en Dart y en Kotlin', () {
    for (final String channel in <String>[
      'com.nb.capital/system',
      'com.nb.capital/notifications',
      'com.nb.capital/app_icon',
      'com.nb.capital/updater',
      'com.nb.capital/widgets',
      'com.nb.capital/suite',
    ]) {
      expect(activity, contains('"$channel"'), reason: channel);
    }
  });

  test('cada método que Dart llama lo atiende Kotlin', () {
    final Map<String, (String, List<String>)> pairs = <String, (String, List<String>)>{
      'Sistema': ('onSystemCall', <String>['lib/core/platform/system_permissions.dart']),
      'Notificaciones': (
        'onNotificationsCall',
        <String>['lib/core/platform/notification_gateway.dart'],
      ),
    };
    pairs.forEach((String name, (String, List<String>) pair) {
      final Set<String> dart = _dartMethods(pair.$2);
      final Set<String> kotlin = _kotlinHandlers(activity, pair.$1);
      expect(dart, isNotEmpty, reason: name);
      expect(
        kotlin.containsAll(dart),
        isTrue,
        reason: '$name: Dart llama ${dart.difference(kotlin)} sin manejador',
      );
    });
  });
}
