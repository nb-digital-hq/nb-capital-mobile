import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/l10n/l10n.dart';
import '../../../../../core/services/suite_service.dart';
import '../../../../../shared/capital/formulario.dart';
import '../../../../../shared/theme/sc_tokens.dart';
import '../../../../../shared/widgets/tarjeta_base.dart';

/// Lo que NB Hub puede ver de esta app. Apagado de fábrica: el dinero no sale de aquí sin que
/// la persona lo pida.
class CompartirHubCard extends ConsumerStatefulWidget {
  const CompartirHubCard({super.key});

  @override
  ConsumerState<CompartirHubCard> createState() => _CompartirHubCardState();
}

class _CompartirHubCardState extends ConsumerState<CompartirHubCard> {
  ({bool publicar, bool montos})? _eleccion;

  @override
  void initState() {
    super.initState();
    unawaited(_leer());
  }

  Future<void> _leer() async {
    final ({bool publicar, bool montos}) e = await ref.read(suiteServiceProvider).eleccion();
    if (mounted) setState(() => _eleccion = e);
  }

  Future<void> _elegir({bool? publicar, bool? montos}) async {
    await ref.read(suiteServiceProvider).elegir(publicar: publicar, montos: montos);
    await _leer();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    final ({bool publicar, bool montos})? e = _eleccion;
    return TarjetaBase(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(l.hubSuiteTitulo, style: context.text.titleMedium),
          const SizedBox(height: ScSpace.xs),
          Text(l.hubSuiteEnlaces, style: context.text.bodySmall),
          const SizedBox(height: ScSpace.s),
          CampoInterruptor(
            etiqueta: l.capHubCompartir,
            ayuda: l.capHubCompartirAyuda,
            valor: e?.publicar ?? false,
            alCambiar: (bool v) => unawaited(_elegir(publicar: v)),
          ),
          if (e?.publicar ?? false) ...<Widget>[
            const SizedBox(height: ScSpace.m),
            CampoInterruptor(
              etiqueta: l.capHubMontos,
              ayuda: l.capHubMontosAyuda,
              valor: e!.montos,
              alCambiar: (bool v) => unawaited(_elegir(montos: v)),
            ),
          ],
        ],
      ),
    );
  }
}
