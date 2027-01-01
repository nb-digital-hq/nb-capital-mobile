# Plataforma

> **Estado:** Implementado. Android verificado en dispositivo real; iOS sin probar.

## Android

`minSdk 26` (Android 8.0), `targetSdk 36`, `android:allowBackup="false"`.

| Permiso | Para qué | Cuándo se pide |
|---|---|---|
| `CAMERA` | Códigos de facturas y del PC, foto de perfil | Al abrir la cámara |
| `POST_NOTIFICATIONS` | Avisos de cobros y pagos | Al encenderlos |
| `SCHEDULE_EXACT_ALARM` | Que el aviso llegue a su hora | Desde Ajustes, Permisos |
| `RECEIVE_BOOT_COMPLETED` | Reprogramar los avisos tras reiniciar | Permiso normal |
| `USE_BIOMETRIC` | Bloqueo de la app con la huella, la cara o la clave del teléfono | Permiso normal; se usa solo si la persona pone el bloqueo |
| `INTERNET` | Los destinos de [ADR-003](../adr/003-network-exit.md) y el PC vinculado | Permiso normal |
| `CHANGE_WIFI_MULTICAST_STATE` | Reencontrar el PC en la red local | Permiso normal |
| `REQUEST_INSTALL_PACKAGES`, `UPDATE_PACKAGES_WITHOUT_USER_ACTION` | Instalar una versión descargada desde Acerca de | Al tocar «Instalar» |

No pide micrófono ni acceso al almacenamiento: los declara la biblioteca de la cámara y el manifiesto los retira.

La edición de tienda (`--dart-define=NB_STORE=true`) se compila sin actualizador ni sus permisos.

| Clase (`com.nb.capital`) | Qué hace |
|---|---|
| `MainActivity` | Canales de Flutter, permisos, enlaces e ícono por tema |
| `notifications/Avisos`, `NotificationChannels`, `RescheduleReceiver` | Avisos con `AlarmManager`, sin internet, y su reprogramación |
| `widget/Widgets` | Los widgets «Este mes» y «Lo que viene» |
| `Bloqueo` | Pide al sistema que compruebe quién es y oculta el contenido en las apps recientes |
| `SuitePuente` | Proveedor para NB Hub Mobile |
| `AppUpdater` | Entrega el APK ya verificado al instalador del sistema |

Los canales se llaman con `callNative`, que nunca lanza: una respuesta imposible devuelve `null`. Los avisos discretos
no llevan montos ni nombres, y Flutter entrega los textos ya en el idioma activo.

## Bloqueo de la app

Apagado de fábrica (`features/bloqueo/`). Puesto, la app abre cerrada y se vuelve a cerrar tras un minuto fuera. Android
hace la comprobación con `BiometricPrompt` (Android 11 o posterior) o con su pantalla de confirmación, y la app solo
recibe un sí o un no. Tapa todas las pantallas sin perder lo que se estaba escribiendo. Si se quita el bloqueo de
pantalla del teléfono, la app abre: no hay con qué comprobar. No cifra la base ni las copias exportadas y no tapa los
widgets, que tienen los avisos discretos.

## Puente con NB Hub Mobile

Apagado de fábrica. `com.nb.capital.suite` solo responde a apps firmadas con un certificado de la suite
(`signature|knownSigner`, Android 12 o posterior) y lo comprueba en cada llamada: `call` responde `SUITE_FORBIDDEN` y
`openFile` lanza `SecurityException`. Ofrece el tablero (cuentas, mes y vencimientos), la búsqueda, las órdenes
`abrir` y `buscar`, y las copias diarias. Los montos dependen de un interruptor aparte y del modo discreto; los
números de cuenta nunca se comparten.

## Enlaces

El esquema `nb-capital://` abre la sección indicada en Android e iOS (`core/navegacion/enlace_suite.dart`). Una sección
desconocida abre Hoy.

## iOS

El proyecto compila en la CI y se entrega como `.ipa` sin firmar, **sin probar en un dispositivo real**. Los avisos,
los widgets, el puente con NB Hub, el ícono por tema y el actualizador son solo de Android y no se muestran.
