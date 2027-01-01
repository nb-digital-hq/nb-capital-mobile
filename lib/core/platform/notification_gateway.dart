import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'native_call.dart';

/// Un aviso listo para programarse: una sola vez, a su hora local.
class AvisoProgramado {
  const AvisoProgramado({
    required this.id,
    required this.titulo,
    required this.cuerpo,
    required this.cuando,
    required this.seccion,
    required this.posponer,
  });

  final int id;
  final String titulo;
  final String cuerpo;
  final DateTime cuando;

  /// Lo que abre al tocarlo, como en `nb-capital://<seccion>`.
  final String seccion;

  /// El texto del botón que lo deja para dentro de una hora.
  final String posponer;

  Map<String, Object?> toMap() => <String, Object?>{
    'id': id,
    'titulo': titulo,
    'cuerpo': cuerpo,
    'cuando': cuando.toIso8601String().substring(0, 16),
    'seccion': seccion,
    'posponer': posponer,
  };
}

/// Avisos locales: los programa el propio teléfono, sin ningún servidor.
abstract interface class NotificationGateway {
  /// Reemplaza todo lo programado por [avisos].
  Future<void> programar(List<AvisoProgramado> avisos);
}

class MethodChannelNotificationGateway implements NotificationGateway {
  const MethodChannelNotificationGateway();

  static const MethodChannel _channel = MethodChannel('com.nb.capital/notifications');

  @override
  Future<void> programar(List<AvisoProgramado> avisos) => callNative<bool>(
    _channel,
    'programar',
    <Map<String, Object?>>[for (final AvisoProgramado a in avisos) a.toMap()],
  );
}

final notificationGatewayProvider = Provider<NotificationGateway>(
  (Ref ref) => const MethodChannelNotificationGateway(),
);
