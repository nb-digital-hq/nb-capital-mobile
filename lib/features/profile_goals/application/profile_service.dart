import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../core/clock/clock.dart';
import '../../../core/database/app_database.dart';
import '../../../core/dominio/perfil.dart';

/// La foto del perfil: vive en la carpeta privada de la app.
class ProfileService {
  ProfileService(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  /// Copia la foto elegida y la fija. Usa un nombre nuevo cada vez para que la imagen no
  /// quede en caché, y borra la anterior.
  Future<void> saveAvatar(String sourcePath) async {
    final Directory dir = await getApplicationDocumentsDirectory();
    final String ext = p.extension(sourcePath).isEmpty ? '.jpg' : p.extension(sourcePath);
    final File saved = await File(sourcePath)
        .copy(p.join(dir.path, 'profile_avatar_${_clock.now().millisecondsSinceEpoch}$ext'));
    await _cambiar(saved.path);
  }

  Future<void> quitarFoto() => _cambiar(null);

  Future<void> _cambiar(String? ruta) async {
    final String? anterior = (await _db.perfil())?.avatarPath;
    await _db.ponerFoto(ruta);
    if (anterior == null || anterior == ruta) return;
    final File vieja = File(anterior);
    if (vieja.existsSync()) await vieja.delete();
  }
}

final profileServiceProvider = Provider<ProfileService>(
  (Ref ref) => ProfileService(ref.watch(appDatabaseProvider), ref.watch(clockProvider)),
);
