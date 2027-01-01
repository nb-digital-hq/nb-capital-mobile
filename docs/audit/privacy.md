# Privacidad

> **Estado:** Implementado. La declaración vinculante en inglés es [PRIVACY.md](../../PRIVACY.md).

## Lo que la app no hace

* Ninguna cuenta, registro ni comprobación de licencia. Nunca pide credenciales del banco ni mueve dinero.
* Ninguna telemetría, analítica, informe de fallos ni publicidad, tampoco «anónimos» o desactivables.
* Ningún registro: `print`, `debugPrint`, `log` y `android.util.Log` están prohibidos (`tool/guardianes/registro.dart`).
* Ninguna copia automática a la nube: `android:allowBackup="false"`.

## Dónde están los datos

En una base SQLite dentro del almacenamiento privado de la app ([almacenamiento](../architecture/storage.md)). Salen
del teléfono solo si la persona comparte una copia o un recibo, vincula su PC o enciende el puente con NB Hub
Mobile.

## Salidas a internet

| Destino | Cuándo | Qué se envía |
|---|---|---|
| `open.er-api.com` | Al actualizar las tasas de cambio | El código de la moneda |
| `api.coingecko.com`, `stooq.com` | Al actualizar precios de inversiones | El símbolo, nunca cuánto se tiene |
| `api.github.com`, `github.com` | Solo en Android, al tocar «Buscar actualizaciones» | La petición de la última versión |

Cómo se comprueba: `lib/core/network/salidas.dart` limita cada cliente a los hosts de su destino y a HTTPS;
`tool/guardianes/red.dart` rechaza cualquier cliente, socket o imagen remota fuera de `lib/core/network/` y cualquier
conexión en Kotlin; `test/qa_audit/architecture_guardrails_test.dart` rechaza SDK de nube o telemetría.

## Red local

El PC vinculado con un código QR, por HTTPS con certificado fijado ([sincronización](../architecture/sync.md)).

## Lo que ve el resto del teléfono

| Dónde | Qué aparece | Control |
|---|---|---|
| Avisos | Con el modo discreto, encendido de fábrica, ni montos ni nombres | Ajustes, Avisos |
| Widgets | Lo mismo que los avisos | Ajustes, Avisos |
| NB Hub Mobile | Nada de fábrica; los montos tienen su propio interruptor y los números de cuenta nunca se comparten | Ajustes, NB Hub |

## Archivos y cámara

Los extractos y facturas se leen en el teléfono. La clave de un PDF se usa para abrirlo y no se guarda. La cámara
solo se enciende para leer un código o hacer la foto de perfil, y sus imágenes no se conservan.
