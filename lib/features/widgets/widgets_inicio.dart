import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/datos.dart';
import '../../core/dominio/agenda.dart';
import '../../core/dominio/dinero.dart';
import '../../core/dominio/panel.dart';
import '../../core/l10n/idioma.dart';
import '../../core/l10n/l10n.dart';
import '../../core/platform/native_call.dart';
import '../../core/privacidad.dart';
import '../../shared/capital/fechas_texto.dart';
import '../../shared/theme/sc_colors.dart';
import '../../shared/theme/sc_theme.dart';
import '../../shared/theme/theme_controller.dart';

/// Los widgets de la pantalla de inicio de Android: el mes, con su botón +, y lo que viene.
///
/// Aquí se decide qué dicen, ya traducido y con el tema activo; Android solo lo pinta
/// (`android/.../widget/Widgets.kt`). Cada uno viaja como texto JSON, así que solo se manda
/// cuando algo cambia de verdad.
enum WidgetDeInicio { mes, proximos }

/// Lo que enseña cada widget, o `null` mientras se lee la base: mejor lo de antes que un cero
/// de un instante. Con los avisos discretos o los
/// montos ocultos, ninguna cifra sale a la pantalla de inicio.
final datosDeWidgetProvider = Provider.family<String?, WidgetDeInicio>((
  Ref ref,
  WidgetDeInicio cual,
) {
  final AppLocalizations l = ref.watch(l10nProvider);
  final TextosCapital tc = textosDe(ref.watch(localeActivoProvider).languageCode);
  final UserProfile? perfil = ref.watch(perfilProvider).value;
  if (perfil == null) return null;
  final bool montos = !perfil.discreetNotifications && !ref.watch(montosOcultosProvider);
  switch (cual) {
    case WidgetDeInicio.mes:
      final ResumenPanel? p = ref.watch(panelProvider).value;
      if (p == null) return null;
      final Mes m = p.esteMes;
      final double? parte = m.ingresos > 0 ? m.gastos / m.ingresos : null;
      final String proporcion = porcentaje(((parte ?? 0) * 10000).round(), maximo: 0);
      return jsonEncode(<String, Object?>{
        'titulo': l.capWidgetMes,
        'mes': m.mes,
        'cifra': montos ? dinero(m.gastos, p.moneda) : (parte == null ? '—' : proporcion),
        'cero': montos ? dinero(0, p.moneda) : '—',
        'linea': parte == null
            ? l.capWidgetMesGastado
            : montos
            ? l.capWidgetMesDe(dinero(m.ingresos, p.moneda))
            : l.capWidgetMesProporcion,
        'parte': parte ?? -1,
      });
    case WidgetDeInicio.proximos:
      final List<Vencimiento>? v = ref.watch(agendaProvider).value;
      if (v == null) return null;
      return jsonEncode(<String, Object?>{
        'titulo': tc.panel.vencimientos,
        'vacio': l.capWidgetProximosVacio,
        'hoy': l.capHoy,
        'manana': l.capManana,
        'filas': <Object?>[
          for (final Vencimiento x in v.take(12))
            <String, Object?>{
              'fecha': x.fecha,
              'dia': fechaLegible(x.fecha, l.localeName),
              'nombre': montos ? x.nombre : tc.vencimientos[x.tipo.name],
              'tipo': montos ? tc.vencimientos[x.tipo.name] : '',
              'cifra': montos && x.monto != null ? dinero(x.monto, x.moneda!) : '',
              // Siguen a la vista hasta que se anotan.
              'sigue':
                  x.tipo == TipoVencimiento.suscripcion || x.tipo == TipoVencimiento.cobroCuaderno,
            },
        ],
      });
  }
});

String _tema(ScColors c) => jsonEncode(<String, int>{
  'fondo': c.bg2.toARGB32(),
  'alta': c.line2.toARGB32(),
  'texto': c.text.toARGB32(),
  'texto2': c.text2.toARGB32(),
  // En papel no hay acento: tinta sobre papel.
  'acento': (c.isFlat ? c.text : c.accent).toARGB32(),
  'tinta': (c.isFlat ? c.bg : c.ink).toARGB32(),
});

/// Une los widgets con la app mientras esta vive.
class WidgetsDeInicio {
  WidgetsDeInicio(this._ref);

  static const MethodChannel _canal = MethodChannel('com.nb.capital/widgets');

  final Ref _ref;

  void iniciar() {
    for (final WidgetDeInicio w in WidgetDeInicio.values) {
      _ref.listen(datosDeWidgetProvider(w), (_, String? d) {
        if (d != null) _publicar(w.name, d);
      }, fireImmediately: true);
    }
    _ref.listen(
      themeControllerProvider,
      (_, String t) => _publicar('tema', _tema(scThemeByKey(t).colors)),
      fireImmediately: true,
    );
  }

  void _publicar(String cual, String datos) => unawaited(
    callNative<void>(_canal, 'publicar', <String, String>{'cual': cual, 'datos': datos}),
  );

  /// Pide al sistema añadirlo; `false` si la pantalla de inicio no lo permite.
  Future<bool> fijar(WidgetDeInicio w) async =>
      await callNative<bool>(_canal, 'fijar', w.name) ?? false;
}

final Provider<WidgetsDeInicio> widgetsDeInicioProvider = Provider<WidgetsDeInicio>(
  WidgetsDeInicio.new,
);
