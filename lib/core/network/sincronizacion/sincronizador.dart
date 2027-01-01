import '../../database/sincronizacion/motor.dart';
import '../../sync/contrato.dart';
import 'cliente.dart';
import 'credenciales.dart';
import 'validacion.dart';

/// Superficie del cliente que usa el sincronizador; permite probarlo sin sockets.
abstract interface class CanalDeSincronizacion {
  /// El nivel del contrato que conoce el escritorio.
  Future<int> nivel({required String nodo, required String credencial});
  Future<Map<String, Object?>> sincronizar({
    required String nodo,
    required String credencial,
    required Map<String, Object?> peticion,
  });
  Future<List<String>> avisarResoluciones({
    required String nodo,
    required String credencial,
    required List<String> registros,
  });
  void cerrar();
}

class _CanalDelCliente implements CanalDeSincronizacion {
  _CanalDelCliente(this._cliente);
  final ClienteDeEscritorio _cliente;
  @override
  Future<int> nivel({required String nodo, required String credencial}) =>
      _cliente.nivelDelContratoDelPc(nodo: nodo, credencial: credencial);
  @override
  Future<Map<String, Object?>> sincronizar({
    required String nodo,
    required String credencial,
    required Map<String, Object?> peticion,
  }) => _cliente.sincronizar(nodo: nodo, credencial: credencial, peticion: peticion);
  @override
  Future<List<String>> avisarResoluciones({
    required String nodo,
    required String credencial,
    required List<String> registros,
  }) => _cliente.avisarResoluciones(nodo: nodo, credencial: credencial, registros: registros);
  @override
  void cerrar() => _cliente.cerrar();
}

class ResumenDeSincronizacion {
  const ResumenDeSincronizacion({
    required this.enviados,
    required this.recibidos,
    required this.enRevision,
  });
  final int enviados;
  final int recibidos;
  final int enRevision;
  @override
  String toString() => 'ResumenDeSincronizacion([REDACTADO])';
}

/// El escritorio 1.0 puede pasarse del máximo por página al añadir lo que necesita el
/// último registro. Rechazarla repetiría la misma página para siempre.
const _holguraDePagina = 8;

/// Un ciclo completo con el escritorio emparejado: envía lo pendiente, aplica lo
/// recibido y avanza el cursor.
///
/// Con un PC nuevo, o si el escritorio restauró una copia, primero lee todo lo que
/// él tiene sin enviar nada; después le ofrece lo que no conoce. Así el historial llega
/// completo al PC nuevo sin duplicar lo que ya estaba en su copia.
class SincronizadorConPc {
  SincronizadorConPc({
    required this._motor,
    required this._credenciales,
    required bool Function() autorizado,
    required DateTime Function() ahora,
    CanalDeSincronizacion Function(PcEmparejado pc)? crearCanal,
  }) : _ahora = ahora,
       _crearCanal =
           crearCanal ??
           ((pc) => _CanalDelCliente(
             ClienteDeEscritorio(
               host: pc.host,
               puerto: pc.puerto,
               huella: pc.huella,
               autorizado: autorizado,
               ahora: ahora,
             ),
           ));

  final MotorDeSincronizacion _motor;
  final CredencialesDelEnlace _credenciales;
  final DateTime Function() _ahora;
  final CanalDeSincronizacion Function(PcEmparejado) _crearCanal;
  bool _enCurso = false;

  Future<ResumenDeSincronizacion> sincronizar() async {
    if (_enCurso) throw const FalloDeEnlace('COMPONENT_UNAVAILABLE');
    _enCurso = true;
    try {
      return await _ciclo();
    } finally {
      _enCurso = false;
    }
  }

  Future<ResumenDeSincronizacion> _ciclo() async {
    final estado = await _credenciales.cargar();
    final pc = estado.pc;
    if (pc == null) throw const FalloDeEnlace('NOT_FOUND');
    final canal = _crearCanal(pc);
    try {
      await _avisarResoluciones(canal, estado.nodo, pc.credencial);
      var total = (enviados: 0, recibidos: 0);
      Future<void> vueltas(int nivel, {bool eco = false}) async {
        final r = await _vueltas(canal, estado.nodo, pc, nivel, eco: eco);
        total = (enviados: total.enviados + r.enviados, recibidos: total.recibidos + r.recibidos);
      }

      var acuerdo = await _motor.nivelCon(pc.nodo);
      if (acuerdo.nivel < nivelDelContrato) {
        final suyo = await canal.nivel(nodo: estado.nodo, credencial: pc.credencial);
        final comun = suyo < nivelDelContrato ? suyo : nivelDelContrato;
        if (comun > acuerdo.nivel) {
          final releer = await _motor.conoce(pc.nodo);
          // Lo pendiente sale antes con el nivel de siempre: así una edición de aquí no borra
          // en el escritorio una columna que este teléfono todavía no ha recibido.
          if (releer) await vueltas(acuerdo.nivel);
          await _motor.acordarNivel(pc.nodo, comun, releer: releer);
          acuerdo = (nivel: comun, subiendo: releer);
        }
      }
      await vueltas(acuerdo.nivel, eco: acuerdo.subiendo);
      if (acuerdo.subiendo) {
        await _motor.acordarNivel(pc.nodo, acuerdo.nivel, releer: false);
      }
      final resumen = await _motor.resumen();
      return ResumenDeSincronizacion(
        enviados: total.enviados,
        recibidos: total.recibidos,
        enRevision: resumen.enRevision,
      );
    } finally {
      canal.cerrar();
    }
  }

  /// Envía y recibe hasta que ninguno de los dos tenga nada más, en ese [nivel] del contrato.
  /// Con [eco], el escritorio incluye también lo que escribió este teléfono.
  Future<({int enviados, int recibidos})> _vueltas(
    CanalDeSincronizacion canal,
    String nodo,
    PcEmparejado pc,
    int nivel, {
    required bool eco,
  }) async {
    var enviados = 0;
    var recibidos = 0;
    Set<String>? conocidos;
    if (await _motor.debeReleer(pc.nodo)) {
      await _motor.empezarRelectura(pc.nodo);
      conocidos = <String>{};
    }
    var pospuestos = <CambioSincronizado>[];
    for (var vuelta = 0; vuelta < 1000; vuelta++) {
      final cursor = await _motor.cursor(pc.nodo);
      final lote = conocidos == null
          ? await _motor.pendientes(nivel: nivel)
          : const <CambioSincronizado>[];
      final respuesta = await canal.sincronizar(
        nodo: nodo,
        credencial: pc.credencial,
        peticion: {
          'version': versionSincronizacion,
          // Un escritorio de la 1.0.0 rechaza los campos que no conoce.
          if (nivel > 1) 'contrato': nivel,
          if (nivel > 1 && eco) 'eco': true,
          'epoca': cursor.epoca,
          'cursor': cursor.cursor,
          'lote': lote.isEmpty
              ? null
              : {
                  'version': versionSincronizacion,
                  'nodo': nodo,
                  'lote': identificadorAleatorio(),
                  'cambios': [for (final c in lote) c.aJson()],
                },
        },
      );
      final r = _leerRespuesta(respuesta);
      await _motor.confirmar(lote, r.resultados);
      enviados += r.resultados.where((x) => x.estado == 'aplicado').length;
      if (r.reiniciar) {
        await _motor.empezarRelectura(pc.nodo);
        conocidos = <String>{};
        pospuestos = [];
      }
      conocidos?.addAll(r.cambios.map((c) => c.registro));
      final aplicables = [...r.cambios, ...pospuestos];
      pospuestos = [];
      recibidos += await _motor.aplicar(
        pc.nodo,
        aplicables,
        conocidos: conocidos,
        pospuestos: pospuestos,
      );
      await _motor.guardarCursor(pc.nodo, r.epoca, r.cursor, _ahora().toIso8601String());
      if (conocidos != null) {
        if (r.mas) continue;
        await _motor.terminarRelectura(conocidos);
        conocidos = null;
        continue;
      }
      if (lote.isEmpty && !r.mas) break;
    }
    return (enviados: enviados, recibidos: recibidos);
  }

  /// Lo que el teléfono resolvió a favor del escritorio se le comunica antes de pedir
  /// su diario, para recibir en este mismo ciclo la versión ya republicada. Un
  /// escritorio anterior a este aviso (o un fallo pasajero) no detiene la sincronización:
  /// la cola se conserva y se reintenta la próxima vez.
  Future<void> _avisarResoluciones(
    CanalDeSincronizacion canal,
    String nodo,
    String credencial,
  ) async {
    final cola = await _motor.resolucionesPendientes();
    if (cola.isEmpty) return;
    try {
      final hechos = await canal.avisarResoluciones(
        nodo: nodo,
        credencial: credencial,
        registros: cola,
      );
      await _motor.retirarResoluciones(hechos.where(cola.contains));
    } on FalloDeEnlace catch (e) {
      if (e.codigo == 'CONSENT_REQUIRED') rethrow;
    }
  }

  static ({
    String epoca,
    bool reiniciar,
    List<ResultadoDelPc> resultados,
    List<CambioSincronizado> cambios,
    int cursor,
    bool mas,
  })
  _leerRespuesta(Map<String, Object?> json) {
    const campos = {'version', 'epoca', 'reiniciar', 'resultados', 'cambios', 'cursor', 'mas'};
    final epoca = json['epoca'];
    final reiniciar = json['reiniciar'];
    final resultados = json['resultados'];
    final cambios = json['cambios'];
    final cursor = json['cursor'];
    final mas = json['mas'];
    if (json.length != campos.length ||
        !json.keys.every(campos.contains) ||
        json['version'] != versionSincronizacion ||
        !identificadorValido(epoca) ||
        reiniciar is! bool ||
        mas is! bool ||
        cursor is! int ||
        cursor < 0 ||
        resultados is! List ||
        cambios is! List ||
        resultados.length > maxCambiosPorLote ||
        cambios.length > maxCambiosPorLote + _holguraDePagina) {
      throw const FalloDeEnlace('INVALID_INPUT');
    }
    try {
      return (
        epoca: epoca! as String,
        reiniciar: reiniciar,
        resultados: [
          for (final x in resultados.cast<Map<String, Object?>>())
            if (identificadorValido(x['id']) &&
                const {'aplicado', 'conflicto', 'rechazado'}.contains(x['estado']) &&
                x['revision'] is int)
              ResultadoDelPc(x['id']! as String, x['estado']! as String, x['revision']! as int)
            else
              throw const FalloDeEnlace('INVALID_INPUT'),
        ],
        cambios: [
          for (final c in cambios.cast<Map<String, Object?>>()) CambioSincronizado.desdeJson(c),
        ],
        cursor: cursor,
        mas: mas,
      );
    } on FormatoDeSincronizacion {
      throw const FalloDeEnlace('INVALID_INPUT');
    } on TypeError {
      throw const FalloDeEnlace('INVALID_INPUT');
    }
  }
}
