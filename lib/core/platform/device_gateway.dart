import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'native_call.dart';

/// Capacidades del teléfono que no son permisos: modelo, marcador y bloqueo.
abstract interface class DeviceGateway {
  /// "Fabricante Modelo" (p. ej. "Pixel 9"), o `null` si no se sabe.
  Future<String?> deviceModel();

  /// Abre el marcador con [number] escrito; nunca llama por sí sola.
  Future<bool> dial(String number);

  /// Si el teléfono tiene huella, cara, clave o patrón puestos.
  Future<bool> tieneBloqueo();

  /// Pide al sistema que compruebe quién es. La app solo recibe el sí o el no.
  Future<bool> confirmarPersona({required String titulo, required String motivo});

  /// La vista de apps recientes deja de enseñar el contenido.
  Future<void> ocultarEnRecientes({required bool ocultar});
}

class MethodChannelDeviceGateway implements DeviceGateway {
  const MethodChannelDeviceGateway();

  static const MethodChannel _channel = MethodChannel('com.nb.capital/system');

  @override
  Future<String?> deviceModel() => callNative<String>(_channel, 'deviceModel');

  @override
  Future<bool> dial(String number) async =>
      await callNative<bool>(_channel, 'dial', <String, Object?>{'number': number}) ?? false;

  @override
  Future<bool> tieneBloqueo() async => await callNative<bool>(_channel, 'tieneBloqueo') ?? false;

  @override
  Future<bool> confirmarPersona({required String titulo, required String motivo}) async =>
      await callNative<bool>(_channel, 'confirmarPersona', <String, Object?>{
        'titulo': titulo,
        'motivo': motivo,
      }) ??
      false;

  @override
  Future<void> ocultarEnRecientes({required bool ocultar}) =>
      callNative<void>(_channel, 'ocultarEnRecientes', ocultar);
}

final deviceGatewayProvider = Provider<DeviceGateway>(
  (Ref ref) => const MethodChannelDeviceGateway(),
);
