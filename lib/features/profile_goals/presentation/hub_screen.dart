import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../shared/theme/sc_colors.dart';
import '../../../shared/theme/sc_tokens.dart';
import '../../../shared/widgets/sub_header.dart';
import '../../../shared/widgets/tarjeta_base.dart';
import '../application/enlace_pc.dart';
import 'widgets/settings/compartir_hub_card.dart';
import 'widgets/settings/pc_link_section.dart';

/// Categoría fija «NB Hub» de Configuración: continuidad con el PC.
///
/// El vínculo es el de NB Capital de escritorio (protocolo propio, red local y
/// TLS). El vínculo único NB Mesh de la suite lo gestiona NB Hub Mobile; la
/// segunda tarjeta explica qué llega al ecosistema de NB Hub (tablero, NB
/// Spotlight, Agenda de Vida) y que los enlaces `nb-capital://` abren esta app.
class HubScreen extends ConsumerWidget {
  const HubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final EstadoEnlacePc enlace = ref.watch(enlacePcProvider);
    final ScColors c = context.sc;
    final AppLocalizations l10n = context.l10n;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: ScSpace.xxl),
          children: <Widget>[
            const SubHeader(title: 'NB Hub'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: ScSpace.gutter),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  TarjetaBase(
                    margin: EdgeInsets.zero,
                    padding: const EdgeInsets.all(ScSpace.l),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(l10n.hubEstadoTitulo, style: context.text.titleMedium),
                        const SizedBox(height: ScSpace.xs),
                        Text(l10n.hubEstadoTexto, style: context.text.bodySmall),
                        if (!enlace.cargando) ...<Widget>[
                          const SizedBox(height: ScSpace.s),
                          Text(
                            enlace.vinculado ? l10n.hubEstadoVinculado : l10n.hubEstadoSinVincular,
                            style: context.text.labelLarge?.copyWith(
                              color: enlace.vinculado ? c.accent : c.text2,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: ScSpace.sectionGap),
                  const PcLinkSection(),
                  const SizedBox(height: ScSpace.sectionGap),
                  const CompartirHubCard(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
