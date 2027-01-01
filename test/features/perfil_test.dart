import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nb_capital/app/router/app_router.dart';
import 'package:nb_capital/core/database/app_database.dart';
import 'package:nb_capital/core/dominio/perfil.dart';
import 'package:nb_capital/features/profile_goals/application/profile_service.dart';
import 'package:nb_capital/features/profile_goals/presentation/app_settings_screen.dart';

import '../support/app_harness.dart';
import '../support/test_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('el perfil enseña a la persona y lleva a Ajustes', (WidgetTester tester) async {
    const String tema = 'capital_boveda_esmeralda';
    final AppDatabase db = (await tester.runAsync(() => baseSembrada(SeedProfile.typical, tema)))!;
    await pumpHarness(tester, db: db, themeKey: tema, route: '/perfil');
    expect(find.text('Nathan Blackwood'), findsWidgets);
    await tester.tap(find.byTooltip('Ajustes').first);
    await settleHarness(tester);
    expect(find.byType(AppSettingsScreen), findsOneWidget);
    await unmountHarness(tester, db);
  });

  test('la barra tiene cuatro pestañas y el botón + en el centro no es una de ellas', () {
    expect(branchKeys, hasLength(4));
  });

  test('cambiar la foto borra la anterior, y quitarla no deja archivos', () async {
    final Directory dir = Directory.systemTemp.createTempSync('nb_foto_');
    addTearDown(() => dir.deleteSync(recursive: true));
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (MethodCall c) async => dir.path,
    );
    final AppDatabase db = await baseSembrada(SeedProfile.fresh, 'capital_boveda_esmeralda');
    addTearDown(db.close);
    final Directory origen = Directory.systemTemp.createTempSync('nb_origen_');
    addTearDown(() => origen.deleteSync(recursive: true));
    final File foto = File('${origen.path}/a.png')..writeAsBytesSync(<int>[1, 2, 3]);

    Future<void> con(DateTime t, Future<void> Function(ProfileService) f) async {
      final ProviderContainer c = createTestContainer(db, now: t);
      await f(c.read(profileServiceProvider));
      c.dispose();
    }

    await con(harnessNow, (ProfileService s) => s.saveAvatar(foto.path));
    final String primera = (await db.perfil())!.avatarPath!;
    expect(File(primera).existsSync(), isTrue);
    await con(
      harnessNow.add(const Duration(minutes: 1)),
      (ProfileService s) => s.saveAvatar(foto.path),
    );
    final String segunda = (await db.perfil())!.avatarPath!;
    expect(segunda, isNot(primera));
    expect(File(primera).existsSync(), isFalse);
    await con(harnessNow, (ProfileService s) => s.quitarFoto());
    expect((await db.perfil())!.avatarPath, isNull);
    expect(dir.listSync(), isEmpty);
    expect(foto.existsSync(), isTrue, reason: 'la foto original no se toca');
  });
}
