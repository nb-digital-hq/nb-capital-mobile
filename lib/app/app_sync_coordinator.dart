import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/datos.dart';
import '../core/l10n/idioma.dart';
import '../core/privacidad.dart';
import '../core/services/suite_service.dart';
import '../features/bloqueo/bloqueo.dart';
import '../features/profile_goals/application/avisos_service.dart';
import '../shared/theme/theme_controller.dart';

/// Mantiene al día lo que vive fuera de la base de datos: los avisos programados y lo que
/// se comparte con NB Hub. Al abrir o reanudar la app, y poco después de cada cambio.
class AppSyncCoordinator {
  AppSyncCoordinator(this._ref) {
    _ref
      ..listen(cambiosProvider, (_, _) {
        // Importar un extracto son cientos de cambios seguidos: basta con el último.
        _espera?.cancel();
        _espera = Timer(const Duration(seconds: 2), sync);
      })
      ..listen(localeActivoProvider, (_, _) => sync())
      ..onDispose(() => _espera?.cancel());
  }

  final Ref _ref;
  Timer? _espera;

  Future<void> sync() async {
    await _ref.read(avisosProvider.notifier).programar();
    if (!_ref.mounted) return;
    await _ref.read(suiteServiceProvider).sincronizar();
  }

  /// Tras restaurar una copia, las preferencias que mandan son las suyas.
  Future<void> afterRestore() async {
    _ref
      ..invalidate(idiomaControllerProvider)
      ..invalidate(avisosProvider);
    await _ref.read(lenguajeControllerProvider.notifier).releer();
    await _ref.read(bloqueoProvider.notifier).releer();
    await _ref.read(montosOcultosProvider.notifier).releer();
    await sync();
  }
}

final appSyncCoordinatorProvider = Provider<AppSyncCoordinator>(AppSyncCoordinator.new);
