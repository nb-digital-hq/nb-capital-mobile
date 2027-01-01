import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nb_capital/core/database/app_database.dart';
import 'package:nb_capital/core/dominio/perfil.dart';
import 'package:nb_capital/features/widgets/widgets_inicio.dart';

import '../support/app_harness.dart';
import '../support/test_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const MethodChannel canal = MethodChannel('com.nb.capital/widgets');
  final Map<String, List<Map<String, Object?>>> publicado = <String, List<Map<String, Object?>>>{};
  late AppDatabase db;
  late ProviderContainer c;

  /// Espera a que los tres hayan llegado y no quede nada en camino.
  Future<void> quieto() async {
    int antes = -1;
    for (int i = 0; i < 40; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 150));
      final int ahora = publicado.values.fold(0, (int n, List<Object?> v) => n + v.length);
      if (ahora == antes && publicado.length >= 3) return;
      antes = ahora;
    }
  }

  setUp(() async {
    publicado.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      canal,
      (MethodCall m) async {
        if (m.method == 'publicar') {
          final Map<Object?, Object?> a = m.arguments as Map<Object?, Object?>;
          (publicado[a['cual']! as String] ??= <Map<String, Object?>>[]).add(
            jsonDecode(a['datos']! as String) as Map<String, Object?>,
          );
        }
        return null;
      },
    );
    db = await baseSembrada(SeedProfile.typical, 'capital_boveda_esmeralda');
    c = createTestContainer(db, now: harnessNow);
  });

  tearDown(() async {
    c.dispose();
    await db.close();
  });

  test('cada widget recibe lo suyo al abrir, y nada más si nada cambia', () async {
    c.read(widgetsDeInicioProvider).iniciar();
    await quieto();
    expect(publicado['mes']!.last['mes'], '2026-10');
    expect(publicado['mes']!.last['cifra'], contains(r'$'));
    final List<Object?> filas = publicado['proximos']!.last['filas']! as List<Object?>;
    expect(filas, isNotEmpty);
    expect((filas.first! as Map<String, Object?>)['nombre'], isNotEmpty);
    expect(publicado['tema'], isNotEmpty);

    final int antes = publicado['mes']!.length;
    await db.writeUiPreference('otra_cosa', 'x');
    await quieto();
    expect(publicado['mes'], hasLength(antes));
  });

  test('con los avisos discretos no sale ni una cifra ni un nombre', () async {
    await db.cambiarPerfil(avisosDiscretos: true);
    c.read(widgetsDeInicioProvider).iniciar();
    await quieto();
    expect(publicado['mes']!.last['cifra'], isNot(contains(r'$')));
    for (final Object? f in publicado['proximos']!.last['filas']! as List<Object?>) {
      expect((f! as Map<String, Object?>)['cifra'], isEmpty);
      expect((f as Map<String, Object?>)['tipo'], isEmpty);
    }
  });
}
