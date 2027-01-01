import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nb_capital/app/app_sync_coordinator.dart';
import 'package:nb_capital/core/database/app_database.dart';
import 'package:nb_capital/core/l10n/idioma.dart';

import '../support/app_harness.dart';
import '../support/fake_platform.dart';
import '../support/test_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('tras restaurar se programan los avisos de la copia restaurada', () async {
    final AppDatabase db = await baseSembrada(SeedProfile.typical, 'capital_boveda_esmeralda');
    addTearDown(db.close);
    final FakeNotificationGateway avisos = FakeNotificationGateway();
    final container = createTestContainer(db, now: harnessNow, notifications: avisos);
    addTearDown(container.dispose);

    await container.read(appSyncCoordinatorProvider).afterRestore();

    expect(avisos.avisos, isNotEmpty);
    expect(avisos.avisos.every((a) => a.cuando.isAfter(harnessNow)), isTrue);
  });

  test('tras restaurar el idioma sigue la preferencia de la base restaurada', () async {
    final AppDatabase db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final container = createTestContainer(db);
    addTearDown(container.dispose);

    await container.read(idiomaControllerProvider.notifier).elegir(Idioma.en);
    // La restauración reemplaza las preferencias por las del respaldo.
    await db.writeUiPreference(kIdiomaPrefKey, Idioma.es.name);

    await container.read(appSyncCoordinatorProvider).afterRestore();
    container.read(idiomaControllerProvider);
    await Future<void>.delayed(Duration.zero);

    expect(container.read(idiomaControllerProvider), Idioma.es);
  });
}
