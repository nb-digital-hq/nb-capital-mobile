import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/app_sync_coordinator.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/services/backup_service.dart';
import '../../../../shared/capital/formulario.dart';
import '../../../../shared/capital/piezas.dart';
import '../../../../shared/utils/date_formats.dart';
import 'settings/backup_section.dart';

/// Restaura una copia que se elige del teléfono. [preguntar] no hace falta en la bienvenida:
/// todavía no hay nada que reemplazar.
Future<void> restaurarDeArchivo(
  BuildContext context,
  WidgetRef ref, {
  bool preguntar = true,
}) async {
  final AppLocalizations l10n = context.l10n;
  if (preguntar &&
      !await confirmar(
        context,
        titulo: l10n.settingsRestaurarRespaldoSqlite,
        mensaje: l10n.settingsSeVerificaraLaIntegridadAtomica,
        accion: l10n.settingsElegirArchivo,
      )) {
    return;
  }
  final r = await ref
      .read(backupServiceProvider)
      .importDatabaseFromPicker(dialogTitle: l10n.backupPickTitle);
  if (r.cancelled) return;
  if (r.restored) await ref.read(appSyncCoordinatorProvider).afterRestore();
  if (context.mounted) _contar(context, l10n, r.restored);
}

/// Vuelve a una de las copias que la app guarda sola.
Future<void> restaurarGuardada(BuildContext context, WidgetRef ref, CopiaEnElTelefono copia) async {
  final AppLocalizations l10n = context.l10n;
  final String cuando =
      '${DateFormats.shortDate(copia.fecha, l10n.localeName)} · '
      '${DateFormats.time(copia.fecha, l10n.localeName)}';
  if (!await confirmar(
    context,
    titulo: l10n.backupRestoreSavedTitle,
    mensaje: l10n.backupRestoreSavedBody(cuando),
    accion: l10n.backupRestoreSavedAction,
  )) {
    return;
  }
  final bool hecho = await ref
      .read(backupServiceProvider)
      .restoreDatabaseFromFile(copia.archivo.path);
  if (hecho) await ref.read(appSyncCoordinatorProvider).afterRestore();
  if (!context.mounted) return;
  ref.invalidate(copiasEnElTelefonoProvider);
  _contar(context, l10n, hecho);
}

void _contar(BuildContext context, AppLocalizations l10n, bool hecho) => avisar(
  context,
  hecho ? l10n.settingsBaseDeDatosRestauradaCon : l10n.settingsElArchivoSeleccionadoNoEs,
);
