# Modelo de amenazas

> **Estado:** Aplicable.

| Amenaza | Mitigación |
|---|---|
| Fuga de datos de dinero a terceros | Sin SDK que informen, sin cuentas ni servidores; destinos de red sin datos de la persona ([privacidad](privacy.md)) |
| Una dependencia que abre conexiones propias | Los clientes de red solo existen en `lib/core/network/` y rechazan hosts ajenos |
| Un equipo de la red que se hace pasar por el PC | Certificado fijado por huella; la credencial no se envía hasta validarlo |
| Un código de vínculo antiguo o ajeno | Credencial de un solo uso con caducidad y solo direcciones privadas |
| Un lote de sincronización manipulado | Límites de tamaño y forma, claves foráneas y huella por operación |
| Un extracto o factura malicioso | Se lee como texto, con límites; nada se guarda sin revisión |
| Una copia manipulada o corrupta | Integridad, tablas y versión antes de restaurar; respaldo previo y una sola transacción |
| Otra app que lee el puente con NB Hub | Permiso por certificado, comprobado en cada llamada, y puente apagado de fábrica |
| Cifras en la pantalla de bloqueo | Avisos discretos de fábrica |
| Alguien toma el teléfono ya desbloqueado | Bloqueo de la app opcional, comprobado por Android, que también oculta la vista en apps recientes |
| Una actualización manipulada | Tamaño y SHA-256 publicados, y la misma firma que la app instalada |
| Fuga por registros o copia del sistema | No hay registros; `android:allowBackup="false"` |

Fuera de alcance: un dispositivo con acceso de superusuario, y quien conozca la clave del teléfono.
