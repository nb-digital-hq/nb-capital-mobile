import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nb_capital/core/platform/notification_gateway.dart';
import 'package:nb_capital/core/platform/system_permissions.dart';

/// El puente nativo puede fallar de muchas formas: canal sin implementar (app
/// recién actualizada sin reiniciar), excepciones de Android, permisos
/// revocados a mitad de la llamada o respuestas con un tipo inesperado. Ninguna
/// de ellas debe llegar a la interfaz como excepción.
const MethodChannel _notifications = MethodChannel('com.nb.capital/notifications');
const MethodChannel _system = MethodChannel('com.nb.capital/system');

void _respond(MethodChannel channel, Object? Function(MethodCall call) handler) {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
    channel,
    (MethodCall call) async => handler(call),
  );
}

void _unimplemented(MethodChannel channel) {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
    channel,
    null,
  );
}

/// Respuestas hostiles: excepción de Android y tipos equivocados.
final Map<String, Object? Function(MethodCall)> _hostile = <String, Object? Function(MethodCall)>{
  'PlatformException': (MethodCall c) =>
      throw PlatformException(code: 'SecurityException', message: 'revoked'),
  'cadena en vez de bool/mapa': (MethodCall c) => 'yes',
  'número en vez de bool/mapa': (MethodCall c) => 42,
  'lista en vez de mapa': (MethodCall c) => <Object?>[1, 2, 3],
  'mapa vacío': (MethodCall c) => <String, Object?>{},
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    for (final MethodChannel c in <MethodChannel>[_notifications, _system]) {
      _respond(c, (MethodCall call) => null);
    }
  });

  group('Notificaciones: nunca rompen el flujo que las pide', () {
    const MethodChannelNotificationGateway gateway = MethodChannelNotificationGateway();

    Future<void> exerciseAll() async {
      await gateway.programar(const <AvisoProgramado>[]);
      await gateway.programar(<AvisoProgramado>[
        AvisoProgramado(
          id: 1,
          titulo: 'Próximo cobro',
          cuerpo: 'Música',
          cuando: DateTime(2026, 12, 1, 8),
          seccion: 'suscripciones',
          posponer: 'Mañana',
        ),
      ]);
    }

    for (final MapEntry<String, Object? Function(MethodCall)> e in _hostile.entries) {
      test('respuesta: ${e.key}', () async {
        _respond(_notifications, e.value);
        await expectLater(exerciseAll(), completes);
      });
    }

    test('canal sin implementar', () async {
      _unimplemented(_notifications);
      await expectLater(exerciseAll(), completes);
    });
  });

  group('Permisos del sistema', () {
    const MethodChannelSystemPermissions gateway = MethodChannelSystemPermissions();

    for (final MapEntry<String, Object? Function(MethodCall)> e in _hostile.entries) {
      test('respuesta: ${e.key}', () async {
        _respond(_system, e.value);
        for (final AppPermission p in AppPermission.values) {
          expect(await gateway.isGranted(p), isFalse);
          expect(await gateway.request(p), isFalse);
        }
        expect(await gateway.openAppSettings(), isFalse);
      });
    }

    test('canal sin implementar', () async {
      _unimplemented(_system);
      expect(await gateway.isGranted(AppPermission.values.first), isFalse);
    });
  });
}
