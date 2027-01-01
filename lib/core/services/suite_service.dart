import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../database/app_database.dart';
import '../dominio/agenda.dart';
import '../dominio/cuentas.dart';
import '../dominio/dinero.dart';
import '../dominio/fechas.dart';
import '../dominio/panel.dart';
import '../dominio/perfil.dart';
import '../dominio/tasas.dart';
import '../l10n/idioma.dart';
import '../l10n/l10n.dart';

/// Puente con NB Hub Mobile (contrato de integración de la suite 1.1).
///
/// Dart prepara lo que el proveedor nativo `com.nb.capital.suite` sirve a NB Hub Mobile
/// (solo a apps firmadas con un certificado de la suite, `res/values/nb_suite_certs.xml`):
/// * la instantánea `nb.capital` del tablero (saldos, gasto del mes y agenda), solo si
///   la persona lo enciende en Ajustes › NB Hub; nunca números de cuenta ni movimientos;
/// * las copias automáticas `nb.capital-AAAAMMDDTHHMMSSZ.nbexport` en `copias/`, que NB Hub
///   lleva al PC por su relevo de copias. Se hace una al día como mucho y se conservan cinco.
///
/// Sin NB Hub Mobile no pasa nada: el proveedor existe pero nadie lo consulta.
class SuiteService {
  SuiteService(
    this._db, {
    Future<Directory> Function()? documentos,
    DateTime Function()? reloj,
    TextosCapital Function()? textos,
  }) : _textos = textos ?? (() => textosEs),
       _documentos = documentos ?? getApplicationDocumentsDirectory,
       _reloj = reloj ?? DateTime.now;

  static const MethodChannel _canal = MethodChannel('com.nb.capital/suite');
  static const String app = 'nb.capital';
  static const List<String> acciones = <String>['abrir', 'buscar'];
  static const int conservar = 5;
  static const Duration cadaCuanto = Duration(hours: 24);
  static final RegExp patronCopia = RegExp(r'^nb\.capital-\d{8}T\d{6}Z\.nbexport$');

  /// Preferencias: compartir con NB Hub (apagada de fábrica) e incluir montos.
  static const String prefPublicar = 'suite_tablero';
  static const String prefMontos = 'suite_tablero_montos';

  final AppDatabase _db;
  final TextosCapital Function() _textos;
  final Future<Directory> Function() _documentos;
  final DateTime Function() _reloj;
  int _revision = 0;
  String? _ultimo;

  /// Publica el tablero y hace la copia si toca. Nunca lanza.
  Future<void> sincronizar() async {
    try {
      await publicarTablero();
      await copiaSiToca();
    } on Object {
      // El puente es opcional: un fallo nunca interrumpe la app; se reintenta al volver.
    }
  }

  /// Lo que la persona eligió compartir: nada, de fábrica.
  Future<({bool publicar, bool montos})> eleccion() async {
    final UserProfile? p = await _db.perfil();
    return (
      publicar: await _db.readUiPreference(prefPublicar) == '1',
      // El modo discreto manda: si los avisos no muestran cifras, el tablero tampoco.
      montos: await _db.readUiPreference(prefMontos) != '0' && !(p?.discreetNotifications ?? true),
    );
  }

  Future<void> elegir({bool? publicar, bool? montos}) async {
    if (publicar != null) await _db.writeUiPreference(prefPublicar, publicar ? '1' : '0');
    if (montos != null) await _db.writeUiPreference(prefMontos, montos ? '1' : '0');
    await sincronizar();
  }

  /// Datos del tablero: mismo esquema que NB Capital de escritorio. Los montos van en
  /// unidades de la moneda, no en centésimas.
  Future<Map<String, Object?>> datos({required bool montos}) async {
    double unidades(int minor) => minor / 100;
    final ResumenPanel p = await _db.panel();
    final Cambio cambio = Cambio(await _db.tasas());
    final List<CuentaConSaldo> cuentas = await _db.cuentas();
    int total = 0;
    for (final CuentaConSaldo c in cuentas) {
      if (c.fila.includeInNetWorth) {
        total += cambio.convertir(c.saldo, c.fila.currency, p.moneda) ?? 0;
      }
    }
    final Mes mes = p.esteMes;
    return <String, Object?>{
      'moneda': p.moneda,
      'cuentas': <Object?>[
        for (final CuentaConSaldo c in cuentas.take(8))
          <String, Object?>{
            'nombre': c.fila.name,
            if (montos) 'saldo': unidades(c.saldo),
            if (montos) 'moneda': c.fila.currency,
          },
      ],
      'montosOcultos': !montos,
      'copia': <String, Object?>{'ultima': await _ultimaCopia()},
      'agenda': <Object?>[
        for (final Vencimiento v in await _db.proximosVencimientos(hoy(), 60))
          <String, Object?>{
            'uid': '${v.tipo.name}-${v.origen}-${v.fecha}',
            'app': app,
            'titulo': '${_textos().vencimientos[v.tipo.name]}: ${v.nombre}',
            'descripcion': montos && v.monto != null
                ? dinero(v.monto, v.moneda!, siempre: true)
                : '',
            'inicio': DateTime.parse('${v.fecha}T00:00:00Z').millisecondsSinceEpoch ~/ 1000,
            'fin': null,
            'dia_completo': true,
          },
      ],
      if (montos) 'saldoTotal': unidades(total),
      if (mes.ingresos > 0)
        'presupuestoMes': montos
            ? <String, Object?>{'gastado': unidades(mes.gastos), 'limite': unidades(mes.ingresos)}
            // Sin montos solo viaja la proporción del mes.
            : <String, Object?>{
                'gastado': (mes.gastos / mes.ingresos * 100).round(),
                'limite': 100,
              },
    };
  }

  /// Entrega la instantánea al lado nativo solo si cambió. Sin permiso, la vacía.
  Future<void> publicarTablero() async {
    final ({bool publicar, bool montos}) e = await eleccion();
    if (!e.publicar || await _db.perfil() == null) {
      if (_ultimo == '') return;
      if (Platform.isAndroid) {
        await _canal.invokeMethod<void>('publicar', <String, String>{'tablero': ''});
      }
      _ultimo = '';
      return;
    }
    final String cuerpo = jsonEncode(await datos(montos: e.montos));
    if (cuerpo == _ultimo) return;
    _revision++;
    final String instantanea = jsonEncode(<String, Object?>{
      'app': app,
      'revision': _revision,
      'actualizado': _reloj().millisecondsSinceEpoch ~/ 1000,
      'datos': jsonDecode(cuerpo),
      'acciones': acciones,
    });
    final String contrato = jsonEncode(<String, Object?>{
      'app': app,
      'contrato': '1.1',
      'modulos': <String>[],
      'ambitos': <String>[],
      'acciones': acciones,
    });
    if (!Platform.isAndroid) return;
    await _canal.invokeMethod<void>('publicar', <String, String>{
      'tablero': instantanea,
      'contrato': contrato,
    });
    _ultimo = cuerpo;
  }

  Future<Directory> carpetaCopias() async =>
      Directory(p.join((await _documentos()).path, 'copias'));

  Future<String?> _ultimaCopia() async {
    final List<String> n = await existentes();
    if (n.isEmpty) return null;
    final String s = n.last.substring('nb.capital-'.length, n.last.length - '.nbexport'.length);
    return '${s.substring(0, 4)}-${s.substring(4, 6)}-${s.substring(6, 8)}T${s.substring(9, 11)}:${s.substring(11, 13)}:${s.substring(13, 15)}Z';
  }

  /// Copias válidas, de la más antigua a la más reciente.
  Future<List<String>> existentes() async {
    final Directory d = await carpetaCopias();
    if (!d.existsSync()) return <String>[];
    return d
        .listSync()
        .whereType<File>()
        .map((File f) => p.basename(f.path))
        .where(patronCopia.hasMatch)
        .toList()
      ..sort();
  }

  /// Las copias automáticas con su fecha, de la más reciente a la más antigua.
  Future<List<({File archivo, DateTime fecha})>> guardadas() async {
    final String carpeta = (await carpetaCopias()).path;
    return <({File archivo, DateTime fecha})>[
      for (final String n in (await existentes()).reversed)
        (archivo: File(p.join(carpeta, n)), fecha: fechaDe(n)),
    ];
  }

  /// La fecha que lleva el nombre de una copia, en la hora del teléfono.
  static DateTime fechaDe(String nombre) {
    final String s = nombre.substring('nb.capital-'.length);
    int n(int a, int b) => int.parse(s.substring(a, b));
    return DateTime.utc(n(0, 4), n(4, 6), n(6, 8), n(9, 11), n(11, 13), n(13, 15)).toLocal();
  }

  static String nombre(DateTime t) {
    final DateTime u = t.toUtc();
    String d(int v, [int n = 2]) => v.toString().padLeft(n, '0');
    return 'nb.capital-${d(u.year, 4)}${d(u.month)}${d(u.day)}T${d(u.hour)}${d(u.minute)}${d(u.second)}Z.nbexport';
  }

  /// Hace una copia si la última tiene más de un día, y rota a las cinco más recientes.
  Future<bool> copiaSiToca({bool forzar = false}) async {
    final List<String> ya = await existentes();
    final String? ultima = await _ultimaCopia();
    if (!forzar &&
        ultima != null &&
        _reloj().toUtc().difference(DateTime.parse(ultima)) < cadaCuanto) {
      return false;
    }
    final Directory d = await carpetaCopias();
    d.createSync(recursive: true);
    final String destino = p.join(d.path, nombre(_reloj()));
    final String temporal = '$destino.tmp';
    final File t = File(temporal);
    if (t.existsSync()) t.deleteSync();
    await _db.customStatement('VACUUM INTO ?', <Object>[temporal]);
    t.renameSync(destino);
    final List<String> todas = <String>[...ya, p.basename(destino)]..sort();
    for (final String viejo in todas.take((todas.length - conservar).clamp(0, todas.length))) {
      File(p.join(d.path, viejo)).deleteSync();
    }
    return true;
  }
}

final suiteServiceProvider = Provider<SuiteService>(
  (ref) => SuiteService(
    ref.watch(appDatabaseProvider),
    textos: () => textosDe(ref.read(localeActivoProvider).languageCode),
  ),
);
