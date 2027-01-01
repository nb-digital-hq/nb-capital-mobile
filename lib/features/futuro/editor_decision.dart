import 'package:material_ui/material_ui.dart';

import '../../core/dominio/dinero.dart';
import '../../core/dominio/futuro.dart';
import '../../core/dominio/partida_futuro.dart';
import '../../core/dominio/plantillas_futuro.dart';
import '../../core/l10n/l10n.dart';
import '../../shared/capital/fechas_texto.dart';
import '../../shared/capital/formulario.dart';
import '../../shared/capital/iconos.dart';
import '../../shared/capital/piezas.dart';
import '../../shared/theme/sc_colors.dart';
import '../../shared/theme/sc_estilo.dart';
import '../../shared/theme/sc_tokens.dart';

typedef ResumenDeCambio = ({String frase, String cambio, bool malo});

/// Los datos de una decisión, en una hoja. Cada campo mueve la línea mientras se escribe, y
/// arriba se lee a dónde lleva; no hay botón de guardar porque no hace falta. Devuelve `true`
/// si se pide quitarla.
class EditorDecision extends StatefulWidget {
  const EditorDecision({
    super.key,
    required this.decision,
    required this.partida,
    required this.deEjemplo,
    required this.alCambiar,
    required this.alCalcular,
  });

  final DecisionFutura decision;
  final PartidaFuturo partida;

  /// Recién soltada: sus cifras aún no son de la persona.
  final bool deEjemplo;
  final ValueChanged<DecisionFutura> alCambiar;
  final ResumenDeCambio Function(DecisionFutura d) alCalcular;

  @override
  State<EditorDecision> createState() => _EditorDecisionState();
}

class _EditorDecisionState extends State<EditorDecision> {
  static const int _mesesMaximos = 120;
  late DecisionFutura d = widget.decision;

  void _poner(DecisionFutura nueva) {
    setState(() => d = nueva);
    widget.alCambiar(nueva);
  }

  @override
  Widget build(BuildContext context) {
    final ScColors c = context.sc;
    final TextosExperienciasFuturo t = context.tx.futuro;
    final PartidaFuturo p = widget.partida;
    final String plantilla = plantillaDe(d), nombre = t.plantillas[plantilla]!;
    final int mes = mesesEntre(p.hoy, d.empieza).clamp(1, _mesesMaximos);
    final ResumenDeCambio r = widget.alCalcular(d);
    void mover(int m) => _poner(d.con(empieza: sumarMeses(p.hoy, m.clamp(1, _mesesMaximos))));
    Widget monto(String etiqueta, int valor, DecisionFutura Function(int v) poner) => CampoDinero(
      etiqueta: etiqueta,
      valor: valor,
      moneda: p.moneda,
      alCambiar: (int? v) => _poner(poner(v ?? 0)),
    );
    Widget numero(String etiqueta, int valor, int max, DecisionFutura Function(int v) poner) =>
        CampoNumero(
          etiqueta: etiqueta,
          valor: valor,
          cifras: 3,
          alCambiar: (int? v) => _poner(poner((v ?? 0).clamp(0, max))),
        );
    Widget resultado(String texto) => Text(texto, style: context.type.label);

    final int financiado = d.precio - d.inicial;
    final List<Widget> campos = switch (d.tipo) {
      'purchase' => <Widget>[
        monto(t.precio, d.precio, (int v) => d.con(precio: v)),
        monto(t.inicial, d.inicial, (int v) => d.con(inicial: v)),
        if (financiado > 0) ...<Widget>[
          EnLinea(
            numero(t.plazo, d.meses, mesesMaximos, (int v) => d.con(meses: v)),
            CampoTasa(
              etiqueta: t.tasa,
              bp: d.tasaBp,
              alCambiar: (int? v) => _poner(d.con(tasaBp: (v ?? 0).clamp(0, tasaMaximaBp))),
            ),
          ),
          if (d.meses > 0)
            resultado(
              t.cuota(
                dinero(estimado(cuotaFija(financiado, d.tasaBp, d.meses)), p.moneda),
                d.meses,
              ),
            ),
        ] else
          resultado(t.deContado),
        monto(t.mantener, d.mensual, (int v) => d.con(mensual: v)),
      ],
      'job' => <Widget>[monto(t.ingresoNuevo, d.ingreso, (int v) => d.con(ingreso: v))],
      'pause' => <Widget>[
        numero(t.duracion, d.meses, 60, (int v) => d.con(meses: v)),
        numero(t.parte, d.parteBp ~/ 100, 100, (int v) => d.con(parteBp: v * 100)),
      ],
      'cut' => <Widget>[monto(t.recorte, d.mensual, (int v) => d.con(mensual: v))],
      'prepay' => <Widget>[
        CampoOpcion<int>(
          etiqueta: t.deuda,
          opciones: <int, String>{for (final DeudaFutura x in p.deudas) x.id: x.nombre},
          valor: d.deuda ?? 0,
          alElegir: (int v) => _poner(d.con(deuda: v)),
        ),
        monto(t.abonoUnico, d.unico, (int v) => d.con(unico: v)),
        monto(t.abonoMensual, d.mensual, (int v) => d.con(mensual: v)),
      ],
      _ => <Widget>[
        monto(t.unico, d.unico, (int v) => d.con(unico: v)),
        monto(t.alMes, d.mensual, (int v) => d.con(mensual: v)),
        if (d.mensual > 0) numero(t.paraSiempre, d.meses, mesesMaximos, (int v) => d.con(meses: v)),
      ],
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              InsigniaIcono(icono: iconoDePlantilla(plantilla), tamano: 48),
              const SizedBox(width: ScSpace.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Semantics(
                      header: true,
                      child: Text(
                        (d.titulo ?? '').isEmpty ? nombre : d.titulo!,
                        style: context.text.titleLarge,
                      ),
                    ),
                    Text(t.dentroDe(mes), style: context.type.caption),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: ScSpace.m),
          Semantics(
            liveRegion: true,
            child: Container(
              padding: const EdgeInsets.all(ScSpace.m),
              decoration: BoxDecoration(
                color: c.isFlat ? null : (r.malo ? c.danger : c.accent).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(context.estilo.radioFila),
                border: c.isFlat ? Border.all(color: c.line2, width: 1.5) : null,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(r.frase, style: context.type.label),
                  const SizedBox(height: 2),
                  Text(
                    r.malo ? '${r.cambio}. ${t.hito.faltaDinero}.' : r.cambio,
                    style: context.type.caption.copyWith(color: r.malo ? c.danger : null),
                  ),
                ],
              ),
            ),
          ),
          if (widget.deEjemplo) Nota(t.ejemplo, margen: const EdgeInsets.only(top: ScSpace.m)),
          const SizedBox(height: ScSpace.m),
          Row(
            children: <Widget>[
              IconButton.outlined(
                tooltip: t.antes,
                onPressed: mes <= 1 ? null : () => mover(mes - 1),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Column(
                    children: <Widget>[
                      Text(t.empieza, style: context.type.caption),
                      Text(
                        context.mesYAno(d.empieza),
                        textAlign: TextAlign.center,
                        style: context.type.label,
                      ),
                    ],
                  ),
                ),
              ),
              IconButton.outlined(
                tooltip: t.despues,
                onPressed: mes >= _mesesMaximos ? null : () => mover(mes + 1),
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const SizedBox(height: ScSpace.l),
          for (final Widget w in <Widget>[
            ...campos,
            CampoTexto(
              etiqueta: t.nombre,
              valor: d.titulo ?? '',
              maximo: 60,
              alCambiar: (String v) => _poner(d.con(titulo: () => v.trim().isEmpty ? null : v)),
            ),
            CampoInterruptor(
              etiqueta: t.activa,
              valor: d.activa,
              alCambiar: (bool v) => _poner(d.con(activa: v)),
            ),
          ])
            Padding(padding: const EdgeInsets.only(bottom: 14), child: w),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(false),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            child: Text(context.tx.cierre.listo),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: c.danger,
              minimumSize: const Size.fromHeight(48),
            ),
            child: Text(t.quitar),
          ),
        ],
      ),
    );
  }
}
