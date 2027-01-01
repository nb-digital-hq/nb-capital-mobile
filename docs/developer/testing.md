# Pruebas

> **Estado:** Implementado.

`flutter test` ejecuta todas las suites. Las pruebas fijan el idioma del sistema en español y usan una hora fija.

| Carpeta | Qué cubre |
|---|---|
| `dominio/` | Saldos, bolsillos, tarjetas, CDT, deudas, metas, cuaderno, grupos, inversiones y calculadoras |
| `importar/` | Extractos CSV, OFX y PDF de ejemplo, con y sin clave |
| `database/` | Copias, restauración, respaldo previo a una migración y motor de sincronización |
| `core/` | Enlaces, textos, red, sincronización, puente con NB Hub y avisos |
| `features/`, `app/` | Bienvenida, perfil, avisos, widgets y estado tras restaurar |
| `design_system/`, `accessibility/` | Contraste de los 100 temas, movimiento y pautas de accesibilidad |
| `edge_cases/` | Todas las pantallas a 320 px y letra al 200 %, tableta, horizontal, cifras enormes, palabras partidas, copias corruptas, cambios de horario, respuestas nativas imposibles y un «mono» que toca al azar |
| `platform/`, `android/` | Permisos, recursos de iOS y permiso del puente |
| `qa_audit/` | Reglas de arquitectura |

Con poca memoria conviene repartir: `flutter test --total-shards 3 --shard-index 0`.

### Pruebas nativas de Android

Los avisos y el puente con NB Hub tienen las suyas en `android/app/src/test/`. Se lanzan con el mismo Java que
usa Flutter (`flutter config --list`, `jdk-dir`); con uno más nuevo, `camera_android_camerax` no compila:

```bash
cd android && JAVA_HOME=/usr/lib/jvm/java-21-openjdk ./gradlew :app:testDebugUnitTest
```

## Guardianes

`dart run tool/guardianes/todos.dart`:

| Guardián | Comprueba |
|---|---|
| `red` | Ningún cliente de red fuera de `lib/core/network/`; ninguna conexión nativa |
| `registro` | Ningún registro en Dart ni en Kotlin |
| `secretos` | Ni claves privadas ni almacenes de firma ni configuración de agentes |
| `i18n` | Mismas claves y marcadores en los tres idiomas; ninguna sin uso |
| `licencias` | Licencias permitidas y `THIRD-PARTY-NOTICES.md` al día |
| `version` | Misma versión y fecha en todos los sitios |
| `docs` | Títulos, estados, enlaces, emoticonos, rutas locales y pendientes |

## Ver las pantallas sin teléfono

`tool/qa/fotos_test.dart` dibuja las pantallas en PNG con los datos de ejemplo:

```bash
NB_FOTOS=/ruta/de/salida NB_RUTAS=/hoy,/mas NB_IDIOMA=en NB_LETRA=1.3 flutter test tool/qa/fotos_test.dart
```

## Con el escritorio y en el teléfono

`tool/qa/enlace_local.dart` y `tool/qa/sincronizacion_e2e_test.dart` prueban el enlace con el servidor real del
escritorio; los lanza su suite, con datos sintéticos.

Antes de publicar se instala el paquete firmado, con datos de demostración: bienvenida, cada sección, factura,
extracto, recibo, avisos, widgets, copia y restauración, idioma, tema y actualización sobre la versión anterior.
