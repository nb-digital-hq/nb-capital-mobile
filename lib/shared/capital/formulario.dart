import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dominio/dinero.dart';
import '../../core/dominio/error.dart';
import '../../core/dominio/fechas.dart';
import '../../core/l10n/l10n.dart';
import '../theme/sc_colors.dart';
import '../theme/sc_theme.dart';
import '../theme/sc_tokens.dart';
import '../widgets/auto_fit_text.dart';
import '../widgets/sheet.dart';
import 'fechas_texto.dart';
import 'iconos.dart';
import 'piezas.dart';

/// Lo que se le dice a la persona cuando una regla no deja seguir.
String textoDeError(AppLocalizations l10n, Object error) => switch (error) {
  ErrorCapital(codigo: CodigoError.datosInvalidos) => l10n.capErrDatos,
  ErrorCapital(codigo: CodigoError.noExiste) => l10n.capErrNoExiste,
  ErrorCapital(codigo: CodigoError.cuentaEnUso) => l10n.capErrCuentaEnUso,
  ErrorCapital(codigo: CodigoError.monedasDistintas) => l10n.capErrMonedas,
  ErrorCapital(codigo: CodigoError.faltaTasa) => l10n.capErrTasa,
  ErrorCapital(codigo: CodigoError.pideClave) => l10n.capErrClavePdf,
  ErrorCapital(codigo: CodigoError.archivoIlegible) => l10n.capErrArchivo,
  _ => l10n.capErrGeneral,
};

/// Ejecuta un cambio; si falla lo explica y devuelve `false`.
Future<bool> intentar(BuildContext context, Future<void> Function() cambio) async {
  try {
    await cambio();
    return true;
  } on Object catch (e) {
    if (context.mounted) avisar(context, textoDeError(context.l10n, e));
    return false;
  }
}

/// Pregunta antes de borrar.
Future<bool> confirmar(
  BuildContext context, {
  required String titulo,
  required String mensaje,
  String? accion,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(titulo),
        content: Text(mensaje),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(ctx.l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(accion ?? ctx.tc.comun.eliminar),
          ),
        ],
      ),
    ) ??
    false;

/// Un formulario en una hoja. [campos] se vuelve a llamar con cada cambio: el estado vive en
/// variables de quien lo abre. Devuelve `true` si se guardó.
Future<bool> mostrarFormulario(
  BuildContext context, {
  required String titulo,
  required List<Widget> Function(BuildContext context, StateSetter cambiar) campos,
  required Future<void> Function() alGuardar,
  bool Function()? listo,
  String? textoGuardar,
  String? textoEliminar,
  String? avisoEliminar,
  Future<void> Function()? alEliminar,
}) async =>
    await mostrarHojaMenu<bool>(
      context,
      builder: (_) => _Formulario(
        titulo: titulo,
        campos: campos,
        alGuardar: alGuardar,
        listo: listo,
        textoGuardar: textoGuardar,
        textoEliminar: textoEliminar,
        avisoEliminar: avisoEliminar,
        alEliminar: alEliminar,
      ),
    ) ??
    false;

class _Formulario extends StatefulWidget {
  const _Formulario({
    required this.titulo,
    required this.campos,
    required this.alGuardar,
    required this.listo,
    required this.textoGuardar,
    required this.textoEliminar,
    required this.avisoEliminar,
    required this.alEliminar,
  });

  final String titulo;
  final List<Widget> Function(BuildContext context, StateSetter cambiar) campos;
  final Future<void> Function() alGuardar;
  final bool Function()? listo;
  final String? textoGuardar;
  final String? textoEliminar;
  final String? avisoEliminar;
  final Future<void> Function()? alEliminar;

  @override
  State<_Formulario> createState() => _FormularioState();
}

class _FormularioState extends State<_Formulario> {
  bool _ocupado = false;
  String? _error;

  Future<void> _hacer(Future<void> Function() f) async {
    if (_ocupado) return;
    setState(() {
      _ocupado = true;
      _error = null;
    });
    try {
      await f();
      if (mounted) Navigator.of(context).pop(true);
    } on Object catch (e) {
      if (!mounted) return;
      unawaited(HapticFeedback.heavyImpact());
      setState(() {
        _ocupado = false;
        _error = textoDeError(context.l10n, e);
      });
    }
  }

  Future<void> _eliminar() async {
    if (widget.avisoEliminar != null &&
        !await confirmar(
          context,
          titulo: widget.textoEliminar ?? context.tc.comun.eliminar,
          mensaje: widget.avisoEliminar!,
          accion: widget.textoEliminar,
        )) {
      return;
    }
    await _hacer(widget.alEliminar!);
  }

  @override
  Widget build(BuildContext context) {
    final ScColors c = context.sc;
    final bool listo = widget.listo?.call() ?? true;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(header: true, child: Text(widget.titulo, style: context.text.titleLarge)),
          const SizedBox(height: ScSpace.l),
          for (final Widget w in widget.campos(context, setState))
            Padding(padding: const EdgeInsets.only(bottom: 14), child: w),
          if (_error != null)
            Semantics(
              liveRegion: true,
              child: Padding(
                padding: const EdgeInsets.only(bottom: ScSpace.m),
                child: Text(_error!, style: context.type.body.copyWith(color: c.danger)),
              ),
            ),
          FilledButton(
            onPressed: listo && !_ocupado ? () => unawaited(_hacer(widget.alGuardar)) : null,
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            child: Text(widget.textoGuardar ?? context.tc.comun.guardar),
          ),
          if (widget.alEliminar != null)
            Padding(
              padding: const EdgeInsets.only(top: ScSpace.s),
              child: TextButton(
                onPressed: _ocupado ? null : () => unawaited(_eliminar()),
                style: TextButton.styleFrom(
                  foregroundColor: c.danger,
                  minimumSize: const Size.fromHeight(48),
                ),
                child: Text(widget.textoEliminar ?? context.tc.comun.eliminar),
              ),
            ),
        ],
      ),
    );
  }
}

/// Dos campos en una línea; con la letra grande, uno debajo del otro.
class EnLinea extends StatelessWidget {
  const EnLinea(this.a, this.b, {super.key, this.flexA = 1, this.flexB = 1});

  final Widget a;
  final Widget b;
  final int flexA;
  final int flexB;

  static const double _hueco = 12;

  /// Lo que pide un campo para que su rótulo se lea entero.
  static double _pide(BuildContext context, Widget campo) {
    if (campo is! ConEtiqueta) return 0;
    const TextStyle rotulo = TextStyle(
      fontFamily: ScFonts.ui,
      fontSize: 12,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.4,
    );
    final double icono = campo is CampoFecha || campo is CampoOpcion ? 40 : 0;
    return anchoDeTexto(context, (campo as ConEtiqueta).etiqueta, rotulo) + 34 + icono;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints limites) {
      final double ancho = limites.maxWidth - _hueco;
      final double pideA = _pide(context, a), pideB = _pide(context, b);
      if (MediaQuery.textScalerOf(context).scale(10) > 14 || pideA + pideB > ancho) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[a, const SizedBox(height: 14), b],
        );
      }
      final double deA = (ancho * flexA / (flexA + flexB)).clamp(pideA, ancho - pideB);
      final ThemeData tema = Theme.of(context);
      // El rótulo va siempre arriba: en grande, dentro de medio campo, no cabría.
      return Theme(
        data: tema.copyWith(
          inputDecorationTheme: tema.inputDecorationTheme.copyWith(
            floatingLabelBehavior: FloatingLabelBehavior.always,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(width: deA, child: a),
            const SizedBox(width: _hueco),
            Expanded(child: b),
          ],
        ),
      );
    },
  );
}

/// Un campo con rótulo, para que [EnLinea] sepa cuánto sitio necesita.
abstract interface class ConEtiqueta {
  String get etiqueta;
}

/// Un número con decimales, con punto o con coma.
final List<TextInputFormatter> formatoDecimal = <TextInputFormatter>[
  FilteringTextInputFormatter.allow(RegExp(r'^\d{0,12}([.,]\d{0,8})?')),
];

/// Un campo de texto que cuida de su propio control.
class CampoTexto extends StatefulWidget implements ConEtiqueta {
  const CampoTexto({
    super.key,
    required this.etiqueta,
    required this.valor,
    required this.alCambiar,
    this.maximo,
    this.lineas = 1,
    this.teclado,
    this.formato,
    this.ayuda,
    this.foco = false,
    this.icono,
    this.mayusculas = TextCapitalization.sentences,
  });

  @override
  final String etiqueta;
  final String valor;
  final ValueChanged<String> alCambiar;
  final int? maximo;
  final int lineas;
  final TextInputType? teclado;
  final List<TextInputFormatter>? formato;
  final String? ayuda;
  final bool foco;
  final IconData? icono;
  final TextCapitalization mayusculas;

  @override
  State<CampoTexto> createState() => _CampoTextoState();
}

class _CampoTextoState extends State<CampoTexto> {
  late final TextEditingController _control = TextEditingController(text: widget.valor);

  @override
  void didUpdateWidget(CampoTexto viejo) {
    super.didUpdateWidget(viejo);
    // Solo si el valor cambió desde fuera: mientras se escribe manda el campo.
    if (widget.valor != viejo.valor && widget.valor != _control.text) _control.text = widget.valor;
  }

  @override
  void dispose() {
    _control.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _control,
    autofocus: widget.foco,
    minLines: widget.lineas > 1 ? 2 : 1,
    maxLines: widget.lineas,
    keyboardType: widget.teclado,
    textCapitalization: widget.mayusculas,
    inputFormatters: <TextInputFormatter>[
      ...?widget.formato,
      if (widget.maximo != null) LengthLimitingTextInputFormatter(widget.maximo),
    ],
    decoration: InputDecoration(
      labelText: widget.etiqueta,
      helperText: widget.ayuda,
      helperMaxLines: 3,
      prefixIcon: widget.icono == null ? null : Icon(widget.icono, size: 20),
    ),
    onChanged: widget.alCambiar,
  );
}

/// Pone los separadores de miles mientras se escribe. En las monedas con centavos, el punto y
/// la coma del teclado valen los dos como marca decimal.
class FormatoDinero extends TextInputFormatter {
  const FormatoDinero({required this.conCentavos, this.conSigno = false});

  final bool conCentavos;
  final bool conSigno;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue antes, TextEditingValue ahora) {
    final int cursor = ahora.selection.end < 0 ? ahora.text.length : ahora.selection.end;
    final bool tecleada =
        ahora.text.length == antes.text.length + 1 &&
        cursor > 0 &&
        '.,'.contains(ahora.text[cursor - 1]);
    final StringBuffer crudo = StringBuffer();
    int trasCursor = 0, decimales = -1;
    for (int i = 0; i < ahora.text.length; i++) {
      final String l = ahora.text[i];
      final bool cifra = RegExp(r'\d').hasMatch(l);
      final bool marca =
          conCentavos &&
          decimales < 0 &&
          (tecleada && i == cursor - 1 || !tecleada && l == separadorDecimal);
      if (!cifra && !marca) continue;
      if (marca) {
        decimales = 0;
        crudo.write(',');
      } else {
        if (decimales >= 0 && ++decimales > 2) continue;
        crudo.write(l);
      }
      if (i >= cursor) trasCursor++;
    }
    final String c = crudo.toString();
    if (c.split(',').first.length > 13) return antes;
    final String signo = conSigno && ahora.text.trimLeft().startsWith('-') ? '-' : '';
    final String texto = '$signo${c.isEmpty ? '' : entradaConSeparadores(c)}';
    int p = texto.length;
    for (int quedan = trasCursor; quedan > 0 && p > 0; p--) {
      final String l = texto[p - 1];
      if (RegExp(r'\d').hasMatch(l) || conCentavos && l == separadorDecimal) quedan--;
    }
    return TextEditingValue(
      text: texto,
      selection: TextSelection.collapsed(offset: p),
    );
  }
}

/// Un monto con su moneda. `null` mientras está vacío.
class CampoDinero extends StatelessWidget implements ConEtiqueta {
  const CampoDinero({
    super.key,
    required this.etiqueta,
    required this.valor,
    required this.moneda,
    required this.alCambiar,
    this.foco = false,
    this.conSigno = false,
    this.ayuda,
  });

  @override
  final String etiqueta;
  final int? valor;
  final String moneda;
  final ValueChanged<int?> alCambiar;
  final bool foco;
  final bool conSigno;
  final String? ayuda;

  @override
  Widget build(BuildContext context) => _CampoCifra(
    // Al cambiar de moneda cambian sus decimales: el campo se escribe de nuevo.
    key: ValueKey<String>('$etiqueta$moneda'),
    etiqueta: etiqueta,
    texto: valor == null ? '' : '${valor! < 0 ? '-' : ''}${entradaConSeparadores(crudoDe(valor!))}',
    prefijo: '${simbolo(moneda)} ',
    foco: foco,
    ayuda: ayuda,
    conSigno: conSigno,
    formato: FormatoDinero(conCentavos: decimales(moneda) > 0, conSigno: conSigno),
    alCambiar: (String t) => alCambiar(aMinor(t)),
    igual: (String t) => aMinor(t) == valor,
  );
}

/// Un porcentaje en puntos básicos.
class CampoTasa extends StatelessWidget implements ConEtiqueta {
  const CampoTasa({super.key, required this.etiqueta, required this.bp, required this.alCambiar});

  @override
  final String etiqueta;
  final int? bp;
  final ValueChanged<int?> alCambiar;

  @override
  Widget build(BuildContext context) => _CampoCifra(
    etiqueta: etiqueta,
    texto: bp == null ? '' : porcentaje(bp!).replaceAll(RegExp(r'[^\d.,]'), ''),
    formato: FilteringTextInputFormatter.allow(RegExp(r'^\d{0,4}([.,]\d{0,2})?')),
    alCambiar: (String t) => alCambiar(aBp(t)),
    igual: (String t) => aBp(t) == bp,
  );
}

/// Un número entero corto: cuotas, meses, días.
class CampoNumero extends StatelessWidget implements ConEtiqueta {
  const CampoNumero({
    super.key,
    required this.etiqueta,
    required this.valor,
    required this.alCambiar,
    this.cifras = 4,
    this.ayuda,
  });

  @override
  final String etiqueta;
  final int? valor;
  final ValueChanged<int?> alCambiar;
  final int cifras;
  final String? ayuda;

  @override
  Widget build(BuildContext context) => _CampoCifra(
    etiqueta: etiqueta,
    texto: valor?.toString() ?? '',
    ayuda: ayuda,
    formato: FilteringTextInputFormatter.allow(RegExp('^\\d{0,$cifras}')),
    alCambiar: (String t) => alCambiar(int.tryParse(t)),
    igual: (String t) => int.tryParse(t) == valor,
  );
}

class _CampoCifra extends StatefulWidget {
  const _CampoCifra({
    super.key,
    required this.etiqueta,
    required this.texto,
    required this.formato,
    required this.alCambiar,
    required this.igual,
    this.prefijo,
    this.foco = false,
    this.conSigno = false,
    this.ayuda,
  });

  final String etiqueta;
  final String texto;
  final TextInputFormatter formato;
  final ValueChanged<String> alCambiar;

  /// Si lo escrito ya vale lo mismo que [texto].
  final bool Function(String escrito) igual;
  final String? prefijo;
  final bool foco;
  final bool conSigno;
  final String? ayuda;

  @override
  State<_CampoCifra> createState() => _CampoCifraState();
}

class _CampoCifraState extends State<_CampoCifra> {
  late final TextEditingController _control = TextEditingController(text: widget.texto);

  @override
  void didUpdateWidget(_CampoCifra viejo) {
    super.didUpdateWidget(viejo);
    if (!widget.igual(_control.text)) _control.text = widget.texto;
  }

  @override
  void dispose() {
    _control.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _control,
    autofocus: widget.foco,
    keyboardType: TextInputType.numberWithOptions(decimal: true, signed: widget.conSigno),
    inputFormatters: <TextInputFormatter>[widget.formato],
    decoration: InputDecoration(
      labelText: widget.etiqueta,
      prefixText: widget.prefijo,
      helperText: widget.ayuda,
      helperMaxLines: 3,
    ),
    onChanged: widget.alCambiar,
  );
}

/// Un campo que se elige de una lista, en una hoja.
class CampoOpcion<T> extends StatelessWidget implements ConEtiqueta {
  const CampoOpcion({
    super.key,
    required this.etiqueta,
    required this.opciones,
    required this.valor,
    required this.alElegir,
    this.iconos,
  });

  @override
  final String etiqueta;
  final Map<T, String> opciones;
  final T valor;
  final ValueChanged<T> alElegir;
  final IconData Function(T v)? iconos;

  @override
  Widget build(BuildContext context) => _CampoToque(
    etiqueta: etiqueta,
    texto: opciones[valor] ?? '',
    icono: Icons.expand_more_rounded,
    alTocar: opciones.isEmpty
        ? null
        : () async {
            final (T,)? v = await elegirDe<T>(
              context,
              titulo: etiqueta,
              opciones: opciones,
              valor: valor,
              iconos: iconos,
            );
            if (v != null) alElegir(v.$1);
          },
  );
}

/// La hoja de opciones. Devuelve la elegida en una tupla: `null` también puede ser opción.
Future<(T,)?> elegirDe<T>(
  BuildContext context, {
  required String titulo,
  required Map<T, String> opciones,
  required T? valor,
  IconData Function(T v)? iconos,
}) => mostrarHojaMenu<(T,)>(
  context,
  builder: (BuildContext ctx) => Padding(
    padding: const EdgeInsets.only(bottom: ScSpace.m),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, ScSpace.s),
          child: Text(titulo, style: ctx.text.titleMedium),
        ),
        for (final MapEntry<T, String> o in opciones.entries)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            selected: o.key == valor,
            leading: iconos == null ? null : Icon(iconos(o.key), size: 22),
            title: Text(o.value),
            trailing: o.key == valor ? const Icon(Icons.check_rounded, size: 20) : null,
            onTap: () => Navigator.of(ctx).pop((o.key,)),
          ),
      ],
    ),
  ),
);

class _CampoToque extends StatelessWidget {
  const _CampoToque({
    required this.etiqueta,
    required this.texto,
    required this.icono,
    required this.alTocar,
    this.alQuitar,
  });

  final String etiqueta;
  final String texto;
  final IconData icono;
  final VoidCallback? alTocar;
  final VoidCallback? alQuitar;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '$etiqueta: $texto',
    excludeSemantics: alQuitar == null,
    child: InkWell(
      onTap: alTocar == null
          ? null
          : () {
              FocusManager.instance.primaryFocus?.unfocus();
              alTocar!();
            },
      child: InputDecorator(
        isEmpty: texto.isEmpty,
        decoration: InputDecoration(
          labelText: etiqueta,
          suffixIcon: alQuitar == null
              ? Icon(icono, size: 20)
              : IconButton(
                  tooltip: context.l10n.capQuitar,
                  icon: const Icon(Icons.close_rounded, size: 20),
                  onPressed: alQuitar,
                ),
        ),
        child: Text(texto, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    ),
  );
}

/// Un día. Con [opcional] se puede quitar.
class CampoFecha extends StatelessWidget implements ConEtiqueta {
  const CampoFecha({
    super.key,
    required this.etiqueta,
    required this.valor,
    required this.alElegir,
    this.opcional = false,
  });

  @override
  final String etiqueta;

  /// `AAAA-MM-DD`.
  final String? valor;
  final ValueChanged<String?> alElegir;
  final bool opcional;

  @override
  Widget build(BuildContext context) => _CampoToque(
    etiqueta: etiqueta,
    texto: valor == null ? '' : context.fechaCorta(valor),
    icono: Icons.calendar_today_rounded,
    alQuitar: opcional && valor != null ? () => alElegir(null) : null,
    alTocar: () async {
      final String? d = await elegirDia(context, valor);
      if (d != null) alElegir(d);
    },
  );
}

Future<String?> elegirDia(BuildContext context, String? inicial) async {
  final DateTime? d = await showDatePicker(
    context: context,
    initialDate: deClave(inicial) ?? hoy(),
    firstDate: DateTime(1990),
    lastDate: DateTime(hoy().year + 60),
  );
  return d == null ? null : clave(d);
}

class CampoInterruptor extends StatelessWidget {
  const CampoInterruptor({
    super.key,
    required this.etiqueta,
    required this.valor,
    required this.alCambiar,
    this.ayuda,
  });

  final String etiqueta;
  final String? ayuda;
  final bool valor;
  final ValueChanged<bool> alCambiar;

  @override
  Widget build(BuildContext context) => SwitchListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(etiqueta),
    subtitle: ayuda == null ? null : Text(ayuda!),
    value: valor,
    onChanged: alCambiar,
  );
}

/// La moneda de una cuenta, una meta o una deuda.
class CampoMoneda extends StatelessWidget {
  const CampoMoneda({super.key, required this.valor, required this.alElegir});

  final String valor;
  final ValueChanged<String> alElegir;

  @override
  Widget build(BuildContext context) => CampoOpcion<String>(
    etiqueta: context.tc.comun.moneda,
    opciones: <String, String>{
      for (final String m in <String>{...monedas, valor})
        m: context.tc.monedas[m] == null ? m : '$m · ${context.tc.monedas[m]}',
    },
    valor: valor,
    alElegir: alElegir,
  );
}

/// La rejilla de iconos de una categoría o un bolsillo.
class CampoIcono extends StatelessWidget {
  const CampoIcono({super.key, required this.valor, required this.alElegir});

  final String valor;
  final ValueChanged<String> alElegir;

  @override
  Widget build(BuildContext context) {
    final ScColors c = context.sc;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(context.tc.perfil.icono, style: context.type.caption),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: <Widget>[
            for (final String i in iconosElegibles)
              Semantics(
                button: true,
                selected: i == valor,
                label: i,
                excludeSemantics: true,
                child: InkResponse(
                  radius: 26,
                  onTap: () => alElegir(i),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i == valor && !c.isFlat
                          ? c.accent.withValues(alpha: 0.18)
                          : Colors.transparent,
                      border: i == valor ? Border.all(color: c.accent, width: 1.5) : null,
                    ),
                    child: Icon(iconoDe(i), size: 22, color: i == valor ? c.accent : c.text2),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
