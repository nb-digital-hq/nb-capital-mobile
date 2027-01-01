import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/navegacion/persistencia.dart';
import '../theme/sc_colors.dart';
import '../theme/sc_estilo.dart';
import '../theme/sc_tokens.dart';
import '../widgets/auto_fit_text.dart';
import '../widgets/extremos.dart';
import '../widgets/sub_header.dart';
import '../widgets/tarjeta_base.dart';

/// El fondo de la app. Nítido lleva un velo del color ambiente del tema.
class FondoApp extends StatelessWidget {
  const FondoApp({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ScColors c = context.sc;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.bg,
        gradient: context.estilo.fondoAmbiente
            ? LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  Color.alphaBlend(c.ambient.withValues(alpha: 0.16), c.bg),
                  c.bg,
                  Color.alphaBlend(c.ambient.withValues(alpha: 0.10), c.bg),
                ],
                stops: const <double>[0, 0.45, 1],
              )
            : null,
      ),
      // Las filas pintan su pulsación en el Material más cercano: tiene que estar sobre el fondo.
      child: Material(type: MaterialType.transparency, child: child),
    );
  }
}

/// La anatomía de un módulo: cabecera con «atrás», pestañas si las hay y su lista, que
/// recuerda hasta dónde se bajó.
class PantallaModulo extends StatelessWidget {
  const PantallaModulo({
    super.key,
    required this.titulo,
    required this.clave,
    required this.children,
    this.accion,
    this.pestanas,
  });

  final String titulo;

  /// Nombre con el que se recuerda el desplazamiento.
  final String clave;
  final List<Widget> children;
  final Widget? accion;
  final Widget? pestanas;

  @override
  Widget build(BuildContext context) => FondoApp(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SubHeader(title: titulo, trailing: accion, fallbackRoute: '/mas'),
        if (pestanas != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(ScSpace.gutter, 0, ScSpace.gutter, ScSpace.s),
            child: pestanas,
          ),
        Expanded(
          child: ScrollPersistido(
            key: ValueKey<String>(clave),
            clave: clave,
            builder: (BuildContext context, ScrollController control) => ListView(
              controller: control,
              padding: const EdgeInsets.only(top: ScSpace.xs, bottom: 32),
              children: children,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Contenido que llega de la base. Mientras se lee por primera vez no parpadea nada; si
/// falla, lo dice y deja reintentar.
class Leido<T> extends ConsumerWidget {
  const Leido(this.origen, {super.key, required this.builder});

  final FutureProvider<T> origen;
  final Widget Function(BuildContext context, T datos) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<T> v = ref.watch(origen);
    if (v.hasValue) return builder(context, v.requireValue);
    if (v.hasError) return FalloDeLectura(alReintentar: () => ref.invalidate(origen));
    return const SizedBox(height: 120);
  }
}

class FalloDeLectura extends StatelessWidget {
  const FalloDeLectura({super.key, required this.alReintentar});

  final VoidCallback alReintentar;

  @override
  Widget build(BuildContext context) => Vacio(
    icono: Icons.error_outline_rounded,
    texto: context.l10n.capFalloLectura,
    accion: context.l10n.capReintentar,
    alTocar: alReintentar,
  );
}

/// Una lista sin nada todavía: qué va aquí y el botón para empezar.
class Vacio extends StatelessWidget {
  const Vacio({super.key, required this.icono, required this.texto, this.accion, this.alTocar});

  final IconData icono;
  final String texto;
  final String? accion;
  final VoidCallback? alTocar;

  @override
  Widget build(BuildContext context) {
    final ScColors c = context.sc;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 36),
      child: Column(
        children: <Widget>[
          InsigniaIcono(icono: icono, tamano: 64),
          const SizedBox(height: ScSpace.l),
          Text(
            texto,
            textAlign: TextAlign.center,
            style: context.type.body.copyWith(color: c.text2),
          ),
          if (accion != null) ...<Widget>[
            const SizedBox(height: ScSpace.l),
            FilledButton.icon(
              onPressed: alTocar,
              icon: const Icon(Icons.add_rounded, size: 20),
              label: Text(accion!),
            ),
          ],
        ],
      ),
    );
  }
}

/// El icono de una fila en su recuadro tonal.
class InsigniaIcono extends StatelessWidget {
  const InsigniaIcono({super.key, required this.icono, this.tono, this.tamano = 42});

  final IconData icono;
  final Color? tono;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    final ScColors c = context.sc;
    final Color t = c.isFlat ? c.text : (tono ?? c.accent);
    return Container(
      width: tamano,
      height: tamano,
      decoration: BoxDecoration(
        color: c.isFlat ? Colors.transparent : t.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(context.estilo.radioControl.clamp(4, tamano / 2)),
        border: c.isFlat ? Border.all(color: c.line2, width: 1.5) : null,
      ),
      child: Icon(icono, size: tamano * 0.5, color: t),
    );
  }
}

/// Una fila de dinero: icono, nombre, contexto y cifra.
class FilaDinero extends StatelessWidget {
  const FilaDinero({
    super.key,
    required this.icono,
    required this.titulo,
    this.detalle,
    this.cifra,
    this.detalleCifra,
    this.tono,
    this.tonoCifra,
    this.tonoDetalle,
    this.alTocar,
    this.alMantener,
    this.marcada = false,
    this.debajo,
  });

  final IconData icono;
  final String titulo;
  final String? detalle;
  final String? cifra;
  final String? detalleCifra;
  final Color? tono;
  final Color? tonoCifra;
  final Color? tonoDetalle;
  final VoidCallback? alTocar;
  final VoidCallback? alMantener;
  final bool marcada;
  final Widget? debajo;

  @override
  Widget build(BuildContext context) {
    final ScColors c = context.sc;
    return Material(
      color: marcada ? c.accent.withValues(alpha: 0.12) : Colors.transparent,
      child: InkWell(
        onTap: alTocar,
        onLongPress: alMantener,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: ScSpace.l, vertical: 11),
          child: Row(
            children: <Widget>[
              InsigniaIcono(icono: marcada ? Icons.check_rounded : icono, tono: tono),
              const SizedBox(width: ScSpace.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Extremos(
                      texto: titulo,
                      cifra: cifra ?? '',
                      estilo: context.type.label.copyWith(fontSize: 14.5),
                      estiloCifra: context.type.metricS.copyWith(
                        fontSize: 15.5,
                        letterSpacing: -0.2,
                        color: tonoCifra ?? c.text,
                      ),
                    ),
                    if (detalle != null || detalleCifra != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Extremos(
                          texto: detalle ?? '',
                          cifra: detalleCifra ?? '',
                          estilo: context.type.caption.copyWith(color: tonoDetalle),
                          estiloCifra: context.type.caption,
                        ),
                      ),
                    if (debajo != null)
                      Padding(padding: const EdgeInsets.only(top: 8), child: debajo),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Filas agrupadas en una tarjeta, separadas por una línea fina.
class TarjetaFilas extends StatelessWidget {
  const TarjetaFilas({super.key, required this.filas, this.margen});

  final List<Widget> filas;
  final EdgeInsetsGeometry? margen;

  @override
  Widget build(BuildContext context) => TarjetaBase(
    padding: const EdgeInsets.symmetric(vertical: 4),
    margin: margen ?? const EdgeInsets.symmetric(horizontal: ScSpace.gutter, vertical: 6),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final (int i, Widget f) in filas.indexed) ...<Widget>[
          if (i > 0) Divider(height: 1, indent: 70, color: context.sc.line),
          f,
        ],
      ],
    ),
  );
}

/// Un rótulo con su cifra, para las rejillas de una tarjeta.
class Cifra extends StatelessWidget {
  const Cifra({
    super.key,
    required this.rotulo,
    required this.valor,
    this.tono,
    this.grande = false,
  });

  final String rotulo;
  final String valor;
  final Color? tono;
  final bool grande;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      Text(rotulo, style: context.type.caption),
      const SizedBox(height: 4),
      AutoFitText(
        valor,
        style: (grande ? context.type.metricL : context.type.metricS).copyWith(color: tono),
      ),
    ],
  );
}

/// Cifras en dos columnas; con la letra muy grande, en una.
class RejillaCifras extends StatelessWidget {
  const RejillaCifras(this.cifras, {super.key});

  final List<Widget> cifras;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints b) {
      final bool una = MediaQuery.textScalerOf(context).scale(10) > 15 || b.maxWidth < 240;
      return Wrap(
        spacing: ScSpace.l,
        runSpacing: ScSpace.l,
        children: <Widget>[
          for (final Widget w in cifras)
            SizedBox(width: una ? b.maxWidth : (b.maxWidth - ScSpace.l) / 2, child: w),
        ],
      );
    },
  );
}

/// Dos a cuatro opciones a la vista; se desplazan si no caben.
class Segmentos<T> extends StatelessWidget {
  const Segmentos({
    super.key,
    required this.opciones,
    required this.valor,
    required this.alElegir,
    this.compacto = false,
  });

  final Map<T, String> opciones;
  final T valor;
  final ValueChanged<T> alElegir;
  final bool compacto;

  /// Todas iguales si caben; si no, cada una según su texto y lo que sobre repartido. Solo
  /// cuando ni así caben se desplazan.
  List<double> _anchos(BuildContext context, double ancho, double relleno) {
    final List<double> v = <double>[
      for (final String t in opciones.values)
        (TextPainter(
              text: TextSpan(
                text: t,
                style: DefaultTextStyle.of(context).style.merge(context.type.label),
              ),
              textDirection: TextDirection.ltr,
              textScaler: MediaQuery.textScalerOf(context),
              maxLines: 1,
            )..layout()).width.ceilToDouble() +
            relleno * 2 +
            // En papel, el borde de la elegida.
            (context.sc.isFlat ? 4 : 1),
    ];
    if (!ancho.isFinite) return v;
    final int n = v.length;
    if (v.every((double w) => w * n <= ancho)) return List<double>.filled(n, ancho / n);
    final double sobra = ancho - v.fold<double>(0, (double a, double w) => a + w);
    return sobra > 0 ? <double>[for (final double w in v) w + sobra / n] : v;
  }

  @override
  Widget build(BuildContext context) {
    final ScColors c = context.sc;
    final ScEstilo e = context.estilo;
    final bool nitido = e.chipSubrayado;
    Widget uno(T v, String t, double relleno) {
      final bool activa = v == valor;
      return Semantics(
        button: true,
        selected: activa,
        child: InkWell(
          onTap: () {
            if (activa) return;
            unawaited(HapticFeedback.selectionClick());
            alElegir(v);
          },
          borderRadius: BorderRadius.circular(e.radioControl),
          child: AnimatedContainer(
            duration: ScMotion.of(context, ScMotion.quick),
            constraints: BoxConstraints(minHeight: compacto ? 36 : 42),
            alignment: Alignment.center,
            padding: EdgeInsets.symmetric(horizontal: relleno),
            decoration: BoxDecoration(
              color: activa && !nitido && !c.isFlat ? c.accent : Colors.transparent,
              borderRadius: nitido ? null : BorderRadius.circular(e.radioControl),
              border: nitido
                  ? Border(
                      bottom: BorderSide(color: activa ? c.accent : Colors.transparent, width: 2.5),
                    )
                  : (c.isFlat && activa ? Border.all(color: c.text, width: 1.5) : null),
            ),
            child: Text(
              t,
              maxLines: 1,
              softWrap: false,
              style: context.type.label.copyWith(
                color: activa && !nitido && !c.isFlat ? c.ink : (activa ? c.text : c.text2),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: nitido ? EdgeInsets.zero : const EdgeInsets.all(4),
      decoration: nitido
          ? BoxDecoration(
              border: Border(bottom: BorderSide(color: c.line)),
            )
          : BoxDecoration(
              color: c.isFlat ? Colors.transparent : c.bg2,
              borderRadius: BorderRadius.circular(e.radioControl + 4),
              border: Border.fromBorderSide(e.borde(c)),
            ),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints b) {
          double relleno = 12;
          List<double> anchos = _anchos(context, b.maxWidth, relleno);
          // Antes de tener que desplazarlas se juntan un poco.
          if (anchos.fold<double>(0, (double a, double w) => a + w) > b.maxWidth + 0.5) {
            relleno = 8;
            anchos = _anchos(context, b.maxWidth, relleno);
          }
          int i = 0;
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <Widget>[
                for (final MapEntry<T, String> o in opciones.entries)
                  SizedBox(width: anchos[i++], child: uno(o.key, o.value, relleno)),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Una nota al pie de una tarjeta o sección.
class Nota extends StatelessWidget {
  const Nota(this.texto, {super.key, this.icono = Icons.info_outline_rounded, this.margen});

  final String texto;
  final IconData icono;
  final EdgeInsetsGeometry? margen;

  @override
  Widget build(BuildContext context) => Padding(
    padding: margen ?? const EdgeInsets.fromLTRB(20, 4, 20, 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icono, size: 16, color: context.sc.text3),
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(texto, style: context.type.caption)),
      ],
    ),
  );
}

void avisar(BuildContext context, String texto) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(texto)));
