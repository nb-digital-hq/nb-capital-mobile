import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/l10n/l10n.dart';
import '../../../../../core/platform/system_permissions.dart';
import '../../../../../shared/capital/formulario.dart';
import '../../../../../shared/capital/piezas.dart';
import '../../../../../shared/theme/sc_tokens.dart';
import '../../../../../shared/widgets/section_head.dart';
import '../../../../../shared/widgets/tarjeta_base.dart';
import '../../../application/avisos_service.dart';

/// Avisos de vencimientos: a qué hora, con cuánta antelación y de qué.
class AvisosSection extends ConsumerWidget {
  const AvisosSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextosCapitalAjustes t = context.tc.ajustes;
    final AjustesAvisos a = ref.watch(avisosProvider).value ?? const AjustesAvisos();
    Future<void> cambiar(AjustesAvisos nuevo) => ref.read(avisosProvider.notifier).cambiar(nuevo);
    String dias(int n) => n == 0 ? context.l10n.capElMismoDia : context.tc.comun.dias(n);
    final MaterialLocalizations m = MaterialLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SectionHead(
          title: context.l10n.capAvisos,
          subtitle: context.l10n.capAvisosSub,
          padding: const EdgeInsets.symmetric(vertical: 4),
        ),
        const SizedBox(height: 8),
        TarjetaFilas(
          margen: EdgeInsets.zero,
          filas: <Widget>[
            FilaDinero(
              icono: Icons.schedule_rounded,
              titulo: context.l10n.capAvisosHora,
              detalle: m.formatTimeOfDay(
                TimeOfDay(hour: a.hora ~/ 60, minute: a.hora % 60),
                alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
              ),
              alTocar: () async {
                final TimeOfDay? h = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay(hour: a.hora ~/ 60, minute: a.hora % 60),
                );
                if (h != null) await cambiar(a.con(hora: h.hour * 60 + h.minute));
              },
            ),
            FilaDinero(
              icono: Icons.event_outlined,
              titulo: t.diasAntes,
              detalle: dias(a.diasAntes),
              alTocar: () async {
                final (int,)? v = await elegirDe<int>(
                  context,
                  titulo: t.diasAntes,
                  valor: a.diasAntes,
                  opciones: <int, String>{for (int n = 0; n <= 7; n++) n: dias(n)},
                );
                if (v != null) await cambiar(a.con(diasAntes: v.$1));
              },
            ),
          ],
        ),
        const SizedBox(height: ScSpace.m),
        TarjetaBase(
          margin: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(t.queAvisar, style: context.text.titleSmall),
              for (final MapEntry<String, String> e in t.temas.entries) ...<Widget>[
                const SizedBox(height: ScSpace.s),
                CampoInterruptor(
                  etiqueta: e.value,
                  valor: !a.apagados.contains(e.key),
                  alCambiar: (bool v) {
                    // Encender un aviso es el momento de pedir permiso para mostrarlo.
                    if (v) {
                      unawaited(
                        ref.read(systemPermissionsProvider).request(AppPermission.notifications),
                      );
                    }
                    final Set<String> apagados = Set<String>.of(a.apagados);
                    v ? apagados.remove(e.key) : apagados.add(e.key);
                    unawaited(cambiar(a.con(apagados: apagados)));
                  },
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
