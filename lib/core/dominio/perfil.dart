import 'dart:convert';

import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../database/categorias_de_fabrica.dart';
import 'base.dart';
import 'cuentas.dart';
import 'dinero.dart';
import 'error.dart';

/// Los días del mes en que entra la nómina, de menor a mayor.
List<int> diasDePago(UserProfile p) {
  final Object? v = jsonDecode(p.paydayDaysJson);
  return v is List<Object?>
      ? (v.whereType<int>().where((int d) => d >= 1 && d <= 31).toList()..sort())
      : const <int>[];
}

String _diasJson(Iterable<int> dias) {
  final List<int> v = dias.toSet().toList()..sort();
  exigir(v.length <= 4 && v.every((int d) => d >= 1 && d <= 31));
  return jsonEncode(v);
}

String _nombreSeguro(String nombre) {
  final String n = nombre.trim();
  exigir(n.isNotEmpty && n.runes.length <= 60 && !n.contains(RegExp(r'[\x00-\x1f\x7f]')));
  return n;
}

extension Perfiles on AppDatabase {
  /// El perfil, o `null` antes de la bienvenida. Fija de paso cómo se escriben las cifras:
  /// también cambia al sincronizar o restaurar una copia.
  Future<UserProfile?> perfil() async {
    final UserProfile? p =
        await (select(userProfiles)
              ..orderBy([(UserProfiles t) => OrderingTerm.asc(t.id)])
              ..limit(1))
            .getSingleOrNull();
    if (p != null) fijarFormato(pais: p.countryCode, moneda: p.baseCurrency);
    return p;
  }

  Future<UserProfile> exigirPerfil() async =>
      await perfil() ?? (throw const ErrorCapital(CodigoError.noExiste));

  /// Lo que se responde la primera vez: quién es, cuándo cobra y con qué cuentas empieza.
  Future<void> completarBienvenida({
    required String nombre,
    required String moneda,
    required String pais,
    required List<int> dias,
    required List<AccountsCompanion> cuentas,
    required String idioma,
  }) async {
    exigir(monedaValida(moneda) && RegExp(r'^[A-Z]{2}$').hasMatch(pais) && cuentas.isNotEmpty);
    await escribir(() async {
      exigir(await perfil() == null);
      await into(userProfiles).insert(
        UserProfilesCompanion.insert(
          name: _nombreSeguro(nombre),
          baseCurrency: Value(moneda),
          countryCode: Value(pais),
          paydayDaysJson: Value(_diasJson(dias)),
        ),
      );
      await sembrarCategorias(this, idioma);
      for (final AccountsCompanion c in cuentas) {
        await insertarCuenta(c);
      }
    });
    fijarFormato(pais: pais, moneda: moneda);
  }

  Future<void> cambiarPerfil({
    String? nombre,
    String? moneda,
    String? pais,
    List<int>? dias,
    int? mesesColchon,
    bool? avisosDiscretos,
  }) async {
    exigir(moneda == null || monedaValida(moneda));
    exigir(pais == null || RegExp(r'^[A-Z]{2}$').hasMatch(pais));
    exigir(mesesColchon == null || mesesColchon >= 1 && mesesColchon <= 24);
    await escribir(() async {
      final UserProfile p = await exigirPerfil();
      await editar(
        userProfiles,
        UserProfilesCompanion(
          name: nombre == null ? const Value.absent() : Value(_nombreSeguro(nombre)),
          baseCurrency: Value.absentIfNull(moneda),
          countryCode: Value.absentIfNull(pais),
          paydayDaysJson: dias == null ? const Value.absent() : Value(_diasJson(dias)),
          emergencyMonthsGoal: Value.absentIfNull(mesesColchon),
          discreetNotifications: Value.absentIfNull(avisosDiscretos),
        ),
        p.id,
      );
    });
    await perfil();
  }

  Future<void> elegirTema(String tema) => _tocar(UserProfilesCompanion(themeMode: Value(tema)));

  /// La foto vive en la carpeta privada de la app; aquí solo se apunta cuál es.
  Future<void> ponerFoto(String? ruta) => _tocar(UserProfilesCompanion(avatarPath: Value(ruta)));

  Future<void> _tocar(UserProfilesCompanion datos) => escribir(() async {
    final UserProfile? p = await perfil();
    if (p != null) await editar(userProfiles, datos, p.id);
  });
}
