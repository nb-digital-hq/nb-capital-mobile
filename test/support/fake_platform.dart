import 'package:nb_capital/core/platform/notification_gateway.dart';

/// Guarda lo último que se programó en lugar de llamar a Android.
class FakeNotificationGateway implements NotificationGateway {
  List<AvisoProgramado> avisos = <AvisoProgramado>[];
  int veces = 0;

  @override
  Future<void> programar(List<AvisoProgramado> avisos) async {
    this.avisos = avisos;
    veces++;
  }
}

/// El sistema falla siempre: la app debe seguir como si nada.
class ThrowingNotificationGateway implements NotificationGateway {
  int calls = 0;

  @override
  Future<void> programar(List<AvisoProgramado> avisos) async {
    calls++;
    throw StateError('sin alarmas');
  }
}
