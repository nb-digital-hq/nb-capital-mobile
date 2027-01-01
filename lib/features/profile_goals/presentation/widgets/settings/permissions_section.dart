import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/l10n/l10n.dart';
import '../../../../../core/platform/system_permissions.dart';
import '../../../../../shared/theme/sc_colors.dart';
import '../../../../../shared/theme/sc_estilo.dart';
import '../../../../../shared/theme/sc_theme.dart';
import '../../../../../shared/widgets/section_head.dart';
import '../../../../../shared/widgets/tarjeta_base.dart';

/// Estado de los permisos del sistema, con acceso a concederlos. Se vuelve a comprobar al
/// regresar a la app: la persona pudo cambiarlos en los ajustes del teléfono.
class PermissionsSection extends ConsumerStatefulWidget {
  const PermissionsSection({super.key});

  @override
  ConsumerState<PermissionsSection> createState() => _PermissionsSectionState();
}

class _PermissionsSectionState extends ConsumerState<PermissionsSection>
    with WidgetsBindingObserver {
  Map<AppPermission, bool>? _estado;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_comprobar());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_comprobar());
  }

  Future<void> _comprobar() async {
    final SystemPermissions permisos = ref.read(systemPermissionsProvider);
    final Map<AppPermission, bool> estado = <AppPermission, bool>{
      for (final AppPermission p in AppPermission.values) p: await permisos.isGranted(p),
    };
    if (mounted) setState(() => _estado = estado);
  }

  Future<void> _pedir(AppPermission p) async {
    await ref.read(systemPermissionsProvider).request(p);
    await _comprobar();
  }

  @override
  Widget build(BuildContext context) {
    final ScColors c = context.sc;
    final AppLocalizations l = context.l10n;
    final Map<AppPermission, bool>? estado = _estado;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SectionHead(
          title: l.settingsPermisosDelSistema,
          subtitle: l.settingsEvaluacionVivaParaPrevenirDesincronizaciones,
          actionLabel: l.settingsReevaluar,
          onAction: () => unawaited(_comprobar()),
          padding: const EdgeInsets.symmetric(vertical: 4),
        ),
        const SizedBox(height: 8),
        TarjetaBase(
          margin: EdgeInsets.zero,
          padding: const EdgeInsets.all(14),
          child: estado == null
              ? const Center(
                  child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()),
                )
              : Column(
                  children: <Widget>[
                    for (final (AppPermission p, IconData icono, String titulo, String nota)
                        in <(AppPermission, IconData, String, String)>[
                          (
                            AppPermission.camera,
                            Icons.qr_code_scanner_rounded,
                            l.settingsCamara,
                            l.capPermisoCamara,
                          ),
                          (
                            AppPermission.notifications,
                            Icons.notifications_active_rounded,
                            l.settingsNotificacionesLocales,
                            l.capPermisoAvisos,
                          ),
                          (
                            AppPermission.exactAlarms,
                            Icons.alarm_rounded,
                            l.settingsAlarmasExactas,
                            l.capPermisoAlarmas,
                          ),
                        ]) ...<Widget>[
                      PermissionRow(
                        icon: icono,
                        title: titulo,
                        subtitle: nota,
                        isGranted: estado[p] ?? false,
                        onRequest: () => unawaited(_pedir(p)),
                      ),
                      Divider(height: 16, color: c.line),
                    ],
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            unawaited(ref.read(systemPermissionsProvider).openAppSettings()),
                        icon: const Icon(Icons.open_in_new_rounded, size: 16),
                        label: Text(l.settingsAbrirAjustesDelTelefono),
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

class PermissionRow extends StatelessWidget {
  const PermissionRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isGranted,
    required this.onRequest,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool isGranted;
  final VoidCallback onRequest;

  @override
  Widget build(BuildContext context) {
    final ScColors c = context.sc;

    final Widget estado = isGranted
        ? Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: c.isFlat ? c.bg3 : c.success.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(context.estilo.radio(10)),
              border: Border.all(color: c.isFlat ? c.text : c.success, width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(Icons.check_rounded, size: 13, color: c.isFlat ? c.text : c.success),
                const SizedBox(width: 4),
                Text(
                  context.l10n.settingsConcedido,
                  style: TextStyle(
                    fontFamily: ScFonts.ui,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: c.isFlat ? c.text : c.success,
                  ),
                ),
              ],
            ),
          )
        : FilledButton.tonal(
            onPressed: onRequest,
            style: FilledButton.styleFrom(
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 10),
            ),
            child: Text(context.l10n.settingsPermitir),
          );
    // Con la letra muy grande, el estado va debajo y el texto conserva su ancho.
    final bool debajo = MediaQuery.textScalerOf(context).scale(10) > 14;
    final Widget fila = Row(
      children: <Widget>[
        Icon(icon, size: 20, color: isGranted ? (c.isFlat ? c.text : c.accent) : c.text3),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: TextStyle(
                  fontFamily: ScFonts.ui,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: c.text,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                subtitle,
                style: TextStyle(fontFamily: ScFonts.ui, fontSize: 11, color: c.text2),
              ),
            ],
          ),
        ),
        if (!debajo) ...<Widget>[const SizedBox(width: 8), estado],
      ],
    );
    if (!debajo) return fila;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        fila,
        const SizedBox(height: 8),
        Align(alignment: AlignmentDirectional.centerEnd, child: estado),
      ],
    );
  }
}
