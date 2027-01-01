import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/platform/plataforma.dart';
import '../../../shared/theme/sc_colors.dart';
import '../../../shared/theme/sc_tokens.dart';
import '../../../shared/widgets/app_icons.dart';
import '../../../shared/widgets/sub_header.dart';
import '../../../shared/widgets/tarjeta_base.dart';
import '../../bloqueo/bloqueo.dart';
import 'widgets/settings/app_section.dart';
import 'widgets/settings/avisos_section.dart';
import 'widgets/settings/backup_section.dart';
import 'widgets/settings/lenguaje_tile.dart';
import 'widgets/settings/permissions_section.dart';
import 'widgets/settings/widgets_tile.dart';

/// Ajustes: la app, su apariencia, NB Hub, los avisos, tus datos y los permisos.
class AppSettingsScreen extends StatelessWidget {
  const AppSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ScColors c = context.sc;
    final AppLocalizations l = context.l10n;
    ListTile enlace(IconData icono, String titulo, String nota, String ruta) => ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icono, size: 22, color: c.text2),
      title: Text(titulo),
      subtitle: Text(nota),
      trailing: Icon(AppIcons.chevronRight, color: c.text3),
      onTap: () => unawaited(context.push<void>(ruta)),
    );
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 40),
          children: <Widget>[
            SubHeader(title: l.settingsAjustesDeLaAplicacion),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: ScSpace.gutter),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const AppSection(),
                  const SizedBox(height: ScSpace.sectionGap),
                  TarjetaBase(
                    margin: EdgeInsets.zero,
                    padding: const EdgeInsets.symmetric(
                      horizontal: ScSpace.l,
                      vertical: ScSpace.xs,
                    ),
                    child: Column(
                      children: <Widget>[
                        enlace(
                          Icons.palette_outlined,
                          l.temasTitle,
                          l.temasTileHint,
                          '/ajustes/temas',
                        ),
                        const LenguajeTile(),
                        if (funcionesAndroid) const WidgetsTile(),
                        enlace(Icons.hub_outlined, 'NB Hub', l.hubTileHint, '/ajustes/hub'),
                        if (funcionesAndroid) const BloqueoTile(),
                        enlace(
                          Icons.privacy_tip_outlined,
                          l.privacyTitle,
                          l.capPrivacidadSub,
                          '/privacidad',
                        ),
                      ],
                    ),
                  ),
                  if (funcionesAndroid) ...const <Widget>[
                    SizedBox(height: ScSpace.sectionGap),
                    AvisosSection(),
                  ],
                  const SizedBox(height: ScSpace.sectionGap),
                  const BackupSection(),
                  if (funcionesAndroid) ...const <Widget>[
                    SizedBox(height: ScSpace.sectionGap),
                    PermissionsSection(),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
