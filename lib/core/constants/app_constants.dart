/// Constantes globales de NB Capital.
abstract final class AppConstants {
  /// Longitud máxima del nombre del perfil (restricción de la tabla `user_profiles`).
  static const int maxProfileNameLength = 60;

  static const String appName = 'NB Capital';

  /// Versión publicada. `tool/guardianes/version.dart` comprueba que coincida
  /// con `pubspec.yaml`, `CHANGELOG.md` y `CITATION.cff`.
  static const String appVersion = '1.0.0';
}
