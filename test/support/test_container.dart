import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nb_capital/core/clock/clock.dart';
import 'package:nb_capital/core/database/app_database.dart';
import 'package:nb_capital/core/platform/notification_gateway.dart';

import 'fake_platform.dart';

/// Contenedor de Riverpod sobre una base de prueba y un reloj fijo. Los puertos nativos se
/// sustituyen por fakes inspeccionables.
ProviderContainer createTestContainer(
  AppDatabase db, {
  DateTime? now,
  NotificationGateway? notifications,
}) => ProviderContainer(
  overrides: [
    appDatabaseProvider.overrideWithValue(db),
    clockProvider.overrideWithValue(Clock.fixed(now ?? DateTime(2026, 10, 23, 12))),
    notificationGatewayProvider.overrideWithValue(notifications ?? FakeNotificationGateway()),
  ],
);
