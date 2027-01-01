import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nb_capital/core/clock/clock.dart';
import 'package:nb_capital/core/l10n/delegados.dart';
import 'package:nb_capital/core/l10n/generated/app_localizations.dart';
import 'package:nb_capital/core/platform/device_gateway.dart';
import 'package:nb_capital/features/bloqueo/bloqueo.dart';
import 'package:nb_capital/shared/theme/sc_theme.dart';

class _Telefono implements DeviceGateway {
  bool conBloqueo = true;
  bool soyYo = true;
  int preguntas = 0;
  bool? oculto;

  @override
  Future<bool> tieneBloqueo() async => conBloqueo;

  @override
  Future<bool> confirmarPersona({required String titulo, required String motivo}) async {
    preguntas++;
    return soyYo;
  }

  @override
  Future<void> ocultarEnRecientes({required bool ocultar}) async => oculto = ocultar;

  @override
  Future<String?> deviceModel() async => null;

  @override
  Future<bool> dial(String number) async => false;
}

class _Reloj implements Clock {
  DateTime hora = DateTime(2026, 10, 26, 13, 30);

  @override
  DateTime now() => hora;
}

void main() {
  late _Telefono telefono;
  late _Reloj reloj;

  setUp(() {
    telefono = _Telefono();
    reloj = _Reloj();
  });

  Future<void> abrir(WidgetTester tester, {double letra = 1}) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          deviceGatewayProvider.overrideWithValue(telefono),
          clockProvider.overrideWithValue(reloj),
          bloqueoInicialProvider.overrideWithValue(true),
        ],
        child: MaterialApp(
          theme: ScTheme.build('capital_boveda_esmeralda'),
          locale: const Locale('es'),
          localizationsDelegates: kDelegadosDeIdioma,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (BuildContext context, Widget? child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(letra)),
            child: GuardiaDeBloqueo(child: child!),
          ),
          home: const Scaffold(body: TextField()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  Future<void> salirY(WidgetTester tester, Duration cuanto) async {
    for (final AppLifecycleState e in const <AppLifecycleState>[
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(e);
    }
    reloj.hora = reloj.hora.add(cuanto);
    for (final AppLifecycleState e in const <AppLifecycleState>[
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(e);
    }
    await tester.pump();
    await tester.pump();
  }

  final Finder bloqueada = find.text('NB Capital está bloqueada');

  testWidgets('se pinta cerrada, pregunta sola una vez y no insiste si se cancela', (
    WidgetTester tester,
  ) async {
    telefono.soyYo = false;
    await abrir(tester);
    expect(bloqueada, findsOneWidget);
    expect(find.byType(TextField), findsNothing, reason: 'lo de debajo no se ve ni se toca');
    expect(telefono.preguntas, 1);
    expect(telefono.oculto, isTrue);
    await salirY(tester, const Duration(seconds: 5));
    expect(telefono.preguntas, 1);

    telefono.soyYo = true;
    await tester.tap(find.text('Desbloquear'));
    await tester.pump();
    await tester.pump();
    expect(bloqueada, findsNothing);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets(
    'una salida corta no cierra; una larga o un reloj atrasado sí, sin perder lo escrito',
    (WidgetTester tester) async {
      await abrir(tester);
      await tester.enterText(find.byType(TextField), '45000');
      await salirY(tester, const Duration(seconds: 30));
      expect(telefono.preguntas, 1);

      telefono.soyYo = false;
      await salirY(tester, const Duration(minutes: 2));
      expect(bloqueada, findsOneWidget);
      telefono.soyYo = true;
      await tester.tap(find.text('Desbloquear'));
      await tester.pump();
      await tester.pump();
      expect(find.text('45000'), findsOneWidget);

      telefono.soyYo = false;
      await salirY(tester, const Duration(hours: -3));
      expect(bloqueada, findsOneWidget);
    },
  );

  testWidgets('«atrás» con la app cerrada sale de ella', (WidgetTester tester) async {
    telefono.soyYo = false;
    final List<String> llamadas = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (
      MethodCall m,
    ) async {
      llamadas.add(m.method);
      return null;
    });
    await abrir(tester);
    await tester.binding.handlePopRoute();
    expect(llamadas, contains('SystemNavigator.pop'));
    expect(bloqueada, findsOneWidget);
  });

  testWidgets('la pantalla cerrada cabe en 320×480 con la letra al doble', (
    WidgetTester tester,
  ) async {
    tester.view
      ..physicalSize = const Size(320, 480)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    telefono.soyYo = false;
    await abrir(tester, letra: 2);
    expect(tester.takeException(), isNull);
    expect(find.text('Desbloquear').hitTestable(), findsOneWidget);
  });
}
