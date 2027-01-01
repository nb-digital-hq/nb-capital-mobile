# Política de dependencias

> **Estado:** Aplicable. La licencia la comprueba `tool/guardianes/licencias.dart`.

Una dependencia nueva se justifica por su coste (tamaño, arranque), su licencia y su mantenimiento. En lo que se
distribuye solo entran Apache-2.0, MIT, BSD, ISC o Zlib: nada GPL, AGPL ni LGPL, ni binarios propietarios.

Prohibidas siempre: SDK de analítica, publicidad o informes de fallos, paquetes que descargan fuentes al ejecutarse y
cualquier cliente de red fuera de `lib/core/network/`.

| Paquete | Para qué |
|---|---|
| `material_ui` | Componentes de Material 3 |
| `flutter_riverpod`, `go_router`, `intl`, `flutter_localizations` | Estado, navegación, idiomas y formatos |
| `drift`, `drift_flutter`, `sqlite3`, `path_provider`, `path` | SQLite empaquetado |
| `dynamic_color` | Tema «Colores de tu fondo» |
| `http`, `crypto` | Salidas de red, huellas y verificación del APK descargado |
| `flutter_secure_storage` | Credenciales del PC vinculado, en el almacén seguro del sistema |
| `nsd` | Reencontrar el PC vinculado si cambia de dirección |
| `flutter_zxing`, `camera`, `image_picker` | Códigos QR, foto de la factura y foto de perfil |
| `file_picker`, `share_plus` | Extractos, copias y recibos |
| `pdf`, `printing` | Recibos en PDF |

`THIRD-PARTY-NOTICES.md` se regenera con `dart run tool/guardianes/licencias.dart --escribir`.
