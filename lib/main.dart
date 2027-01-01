import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/clock/clock.dart';
import 'core/database/app_database.dart';
import 'core/dominio/perfil.dart';
import 'core/l10n/idioma.dart';
import 'core/l10n/l10n.dart';
import 'core/navegacion/persistencia.dart';
import 'core/privacidad.dart';
import 'features/bloqueo/bloqueo.dart';
import 'features/profile_goals/application/demo_seeder.dart';
import 'features/profile_goals/application/enlace_pc.dart';
import 'features/widgets/widgets_inicio.dart';
import 'shared/theme/sc_estilo.dart';
import 'shared/theme/theme_controller.dart';

/// Con `--dart-define=NB_DEMO=true` la app arranca con el perfil ficticio de
/// la documentación (solo si la base aún no tiene perfil).
const bool _demo = bool.fromEnvironment('NB_DEMO');

/// Tema, lenguaje, idioma, bloqueo y montos ocultos guardados. Si la base no se deja leer se abre como
/// de fábrica: la pantalla de carga nunca espera por esto.
Future<(String?, String?, String?, bool, bool)> _apariencia(AppDatabase db) async {
  try {
    final UserProfile? perfil = await db.perfil();
    return (
      perfil?.themeMode,
      await db.readUiPreference(kLenguajePrefKey),
      await db.readUiPreference(kIdiomaPrefKey),
      await db.readUiPreference(kBloqueoPrefKey) == '1',
      await db.readUiPreference(kMontosOcultosPrefKey) == '1',
    );
  } on Object {
    return (null, null, null, false, false);
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Los avisos y los widgets de inicio escriben fechas antes de que se pinte la app.
  for (final Locale l in AppLocalizations.supportedLocales) {
    await initializeDateFormatting(l.languageCode);
  }
  if (_demo) {
    final AppDatabase db = AppDatabase();
    await sembrarDemo(
      db,
      ahora: const Clock().now(),
      idioma: localeDe(Idioma.sistema).languageCode,
    );
    await db.close();
  }
  final AppDatabase db = AppDatabase();
  // Los desplazamientos y la apariencia se leen antes de
  // pintar: la app abre ya con su tema, su lenguaje y su idioma.
  await MemoriaDeNavegacion.cargar(db);
  final (String? tema, String? lenguaje, String? idioma, bool bloqueo, bool ocultos) =
      await _apariencia(db);
  final ProviderContainer contenedor = ProviderContainer(
    overrides: [
      appDatabaseProvider.overrideWith((Ref ref) {
        ref.onDispose(db.close);
        return db;
      }),
      temaInicialProvider.overrideWithValue(tema),
      lenguajeInicialProvider.overrideWithValue(ScLenguaje.desde(lenguaje)),
      idiomaInicialProvider.overrideWithValue(idiomaDeClave(idioma)),
      bloqueoInicialProvider.overrideWithValue(bloqueo),
      montosOcultosInicialProvider.overrideWithValue(ocultos),
    ],
  );
  // La sincronización con el PC vinculado vive fuera del árbol de widgets:
  // solo actúa si la persona vinculó un equipo, y nunca en segundo plano.
  contenedor.read(sincronizacionAutomaticaProvider);
  contenedor.read(widgetsDeInicioProvider).iniciar();
  runApp(UncontrolledProviderScope(container: contenedor, child: const NbCapitalApp()));
}
