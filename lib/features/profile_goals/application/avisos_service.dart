import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock/clock.dart';
import '../../../core/database/app_database.dart';
import '../../../core/dominio/agenda.dart';
import '../../../core/dominio/fechas.dart';
import '../../../core/dominio/perfil.dart';
import '../../../core/l10n/idioma.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/platform/native_call.dart';
import '../../../core/platform/notification_gateway.dart';
import '../../../shared/capital/fechas_texto.dart';

/// Cuándo y de qué se avisa, con los mismos valores de fábrica que en el escritorio.
class AjustesAvisos {
  const AjustesAvisos({this.hora = 8 * 60, this.diasAntes = 3, this.apagados = const <String>{}});

  factory AjustesAvisos.desde(String? json) {
    try {
      if (jsonDecode(json ?? '')
          case {
            'hora': final int hora,
            'dias': final int dias,
            'apagados': final List<Object?> apagados,
          }
          when hora >= 0 && hora < 24 * 60 && dias >= 0 && dias <= 30) {
        return AjustesAvisos(
          hora: hora,
          diasAntes: dias,
          apagados: apagados.whereType<String>().toSet(),
        );
      }
    } on FormatException {
      // Lo que no se entiende vuelve a lo de fábrica.
    }
    return const AjustesAvisos();
  }

  /// Minuto del día en que llegan.
  final int hora;
  final int diasAntes;

  /// Los temas que la persona apagó, con la clave de `tc.ajustes.temas`.
  final Set<String> apagados;

  static String tema(TipoVencimiento t) => switch (t) {
    TipoVencimiento.suscripcion => 'suscripciones',
    TipoVencimiento.pruebaGratis => 'pruebasGratis',
    TipoVencimiento.corteTarjeta || TipoVencimiento.pagoTarjeta => 'tarjetas',
    TipoVencimiento.cuotaDeuda => 'deudas',
    TipoVencimiento.cobroCuaderno => 'cuaderno',
    TipoVencimiento.vencimientoCdt => 'cdts',
  };

  AjustesAvisos con({int? hora, int? diasAntes, Set<String>? apagados}) => AjustesAvisos(
    hora: hora ?? this.hora,
    diasAntes: diasAntes ?? this.diasAntes,
    apagados: apagados ?? this.apagados,
  );

  String aJson() => jsonEncode(<String, Object?>{
    'hora': hora,
    'dias': diasAntes,
    'apagados': apagados.toList()..sort(),
  });
}

/// La pantalla donde se resuelve cada vencimiento.
String seccionDe(TipoVencimiento t) => switch (t) {
  TipoVencimiento.suscripcion || TipoVencimiento.pruebaGratis => 'suscripciones',
  TipoVencimiento.cuotaDeuda => 'deudas',
  TipoVencimiento.cobroCuaderno => 'cuaderno',
  _ => 'cuentas',
};

/// Decide qué avisar y cuándo. Es pura: ni reloj ni base.
///
/// Cada vencimiento se avisa una sola vez. [previos] dice cuándo se programó cada uno la
/// última vez: si esa hora ya pasó, el aviso ya salió y no se repite. Si se anota algo que
/// vence antes de los días de antelación, se avisa en la siguiente hora elegida.
({List<AvisoProgramado> avisos, Map<String, DateTime> programados}) planDeAvisos({
  required AjustesAvisos ajustes,
  required List<Vencimiento> vencimientos,
  required Map<String, DateTime> previos,
  required DateTime ahora,
  required bool discretos,
  required AppLocalizations l10n,
  required TextosCapital tc,
  required String Function(String clave) fecha,
}) {
  final DateTime hoy = DateTime(ahora.year, ahora.month, ahora.day);
  DateTime aLaHora(DateTime d) =>
      DateTime(d.year, d.month, d.day, ajustes.hora ~/ 60, ajustes.hora % 60);
  final DateTime siguiente = aLaHora(hoy).isAfter(ahora) ? aLaHora(hoy) : aLaHora(masDias(hoy, 1));
  final Map<String, DateTime> programados = <String, DateTime>{};
  final List<AvisoProgramado> avisos = <AvisoProgramado>[];
  for (final Vencimiento v in vencimientos) {
    final DateTime? dia = deClave(v.fecha);
    if (dia == null || ajustes.apagados.contains(AjustesAvisos.tema(v.tipo))) continue;
    // Un cobro atrasado se ve en Hoy; avisarlo cada mañana hasta que se anote sería insistir.
    if (v.tipo == TipoVencimiento.suscripcion && dia.isBefore(hoy)) continue;
    final String clave = '${v.tipo.name}-${v.origen}-${v.fecha}';
    final DateTime? previo = previos[clave];
    if (previo != null && !previo.isAfter(ahora)) {
      programados[clave] = previo;
      continue;
    }
    final DateTime ideal = aLaHora(masDias(dia, -ajustes.diasAntes));
    final DateTime cuando = ideal.isAfter(ahora) ? ideal : siguiente;
    programados[clave] = cuando;
    avisos.add(
      AvisoProgramado(
        id: _id(clave),
        titulo: tc.vencimientos[v.tipo.name]!,
        cuerpo: discretos ? l10n.capAvisoDiscreto : '${v.nombre} · ${fecha(v.fecha)}',
        cuando: cuando,
        seccion: seccionDe(v.tipo),
        posponer: l10n.capAvisoPosponer,
      ),
    );
  }
  avisos.sort((AvisoProgramado a, AvisoProgramado b) => a.cuando.compareTo(b.cuando));
  return (avisos: avisos.take(maximoDeAvisos).toList(), programados: programados);
}

/// Android admite quinientas alarmas por aplicación; con cien sobra para dos meses.
const int maximoDeAvisos = 100;

/// Un número estable para la misma clave (FNV-1a), positivo y de 31 bits.
int _id(String clave) {
  int h = 0x811c9dc5;
  for (final int c in utf8.encode(clave)) {
    h = ((h ^ c) * 0x01000193) & 0xffffffff;
  }
  return h & 0x7fffffff;
}

const String _claveAjustes = 'avisos';
const String _claveProgramados = 'avisos_programados';

/// Los ajustes de los avisos. Se guardan en este teléfono.
class AvisosController extends AsyncNotifier<AjustesAvisos> {
  @override
  Future<AjustesAvisos> build() async =>
      AjustesAvisos.desde(await ref.watch(appDatabaseProvider).readUiPreference(_claveAjustes));

  Future<void> cambiar(AjustesAvisos a) async {
    state = AsyncData<AjustesAvisos>(a);
    await ref.read(appDatabaseProvider).writeUiPreference(_claveAjustes, a.aJson());
    await programar();
  }

  Future<void> _turno = Future<void>.value();

  /// Vuelve a programar lo que viene. De uno en uno: dos a la vez leerían la misma memoria.
  Future<void> programar() => _turno = _turno.then((_) => bestEffort(_programar, null));

  Future<void> _programar() async {
    final AppDatabase db = ref.read(appDatabaseProvider);
    final UserProfile? perfil = await db.perfil();
    if (perfil == null) return;
    final DateTime ahora = ref.read(clockProvider).now();
    final String idioma = ref.read(localeActivoProvider).languageCode;
    final plan = planDeAvisos(
      ajustes: await future,
      vencimientos: await db.proximosVencimientos(hoy(), 60),
      previos: _leer(await db.readUiPreference(_claveProgramados)),
      ahora: ahora,
      discretos: perfil.discreetNotifications,
      l10n: ref.read(l10nProvider),
      tc: textosDe(idioma),
      fecha: (String c) => fechaLegible(c, idioma),
    );
    await ref.read(notificationGatewayProvider).programar(plan.avisos);
    await db.writeUiPreference(
      _claveProgramados,
      jsonEncode(<String, String>{
        for (final MapEntry<String, DateTime> e in plan.programados.entries)
          e.key: e.value.toIso8601String(),
      }),
    );
  }

  static Map<String, DateTime> _leer(String? json) {
    try {
      return <String, DateTime>{
        for (final MapEntry<String, Object?> e
            in (jsonDecode(json ?? '{}') as Map<String, Object?>).entries)
          e.key: DateTime.parse('${e.value}'),
      };
    } on Object {
      return <String, DateTime>{};
    }
  }
}

final AsyncNotifierProvider<AvisosController, AjustesAvisos> avisosProvider =
    AsyncNotifierProvider<AvisosController, AjustesAvisos>(AvisosController.new);
