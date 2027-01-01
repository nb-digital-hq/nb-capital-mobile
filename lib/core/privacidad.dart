import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'database/app_database.dart';
import 'dominio/dinero.dart' as formato;

/// Clave del ojo en `ui_preferences`. Es de este teléfono: no se sincroniza.
const String kMontosOcultosPrefKey = 'montos_ocultos';

/// Lo leído en `main()` antes del primer fotograma: ninguna cifra se ve un instante.
final Provider<bool> montosOcultosInicialProvider = Provider<bool>((Ref ref) => false);

/// Ocultar los montos en toda la app con un toque.
class MontosOcultos extends Notifier<bool> {
  @override
  bool build() => _fijar(ref.read(montosOcultosInicialProvider));

  bool _fijar(bool v) => formato.montosOcultos = v;

  Future<void> alternar() async {
    state = _fijar(!state);
    await ref.read(appDatabaseProvider).writeUiPreference(kMontosOcultosPrefKey, state ? '1' : '0');
  }

  /// Tras restaurar una copia manda lo que traía guardado.
  Future<void> releer() async {
    final bool v =
        await ref.read(appDatabaseProvider).readUiPreference(kMontosOcultosPrefKey) == '1';
    if (ref.mounted) state = _fijar(v);
  }
}

final NotifierProvider<MontosOcultos, bool> montosOcultosProvider =
    NotifierProvider<MontosOcultos, bool>(MontosOcultos.new);

/// Vuelve a escribir todas las pantallas abiertas cuando cambia el ojo. Las cifras salen de
/// `dinero()`, que no avisa a nadie: redibujar el árbol entero es lo único que no depende de
/// que cada pantalla se acuerde.
class RedibujarConElOjo extends ConsumerStatefulWidget {
  const RedibujarConElOjo({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<RedibujarConElOjo> createState() => _RedibujarConElOjoState();
}

class _RedibujarConElOjoState extends ConsumerState<RedibujarConElOjo> {
  static void _todo(Element e) {
    e
      ..markNeedsBuild()
      ..visitChildren(_todo);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(montosOcultosProvider, (_, _) => (context as Element).visitChildren(_todo));
    return widget.child;
  }
}
