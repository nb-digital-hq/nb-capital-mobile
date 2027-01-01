# Sincronización con el escritorio

> **Estado:** Implementado.

El teléfono habla con NB Capital de escritorio por la red local, sin servidores intermedios. El formato lo define el
escritorio; aquí `lib/core/sync/esquema_compartido.dart` se genera desde su especificación y las pruebas usan los
mismos archivos de ejemplo (`test/fixtures/sincronizacion/`).

## Vínculo

* El código QR lleva la dirección privada, el puerto, la huella del certificado y una credencial de un solo uso.
  Solo se admiten direcciones IP privadas; el código caduca.
* La conexión es HTTPS con el certificado fijado por su huella. No se usan las autoridades del sistema ni se siguen
  redirecciones.
* Las credenciales se guardan en el almacén seguro del sistema, nunca en SQLite, copias ni preferencias.
* Si el PC cambia de dirección, se busca en la red local y solo se acepta tras comprobar el mismo certificado
  y la credencial.

## Cambios

* Disparadores de SQLite anotan cada escritura en su misma transacción, con una identidad estable y su revisión.
* Se envían en lotes de hasta 200. Cada operación lleva una huella SHA-256: repetir un envío no repite su efecto.
* Un cambio local aún no enviado no se sustituye. Si los dos equipos cambiaron el mismo registro, queda en revisión y
  decide la persona; se conservan las dos versiones.
* En la primera unión se reconocen los registros equivalentes de los dos equipos por su clave natural. Dos movimientos
  anotados a mano nunca se toman por el mismo, aunque coincidan: solo los importados tienen huella de origen.
* El saldo de los bolsillos se vuelve a calcular al recibir sus movimientos.

## Cuándo

Al volver a la app, cada minuto en primer plano (cada cinco si el PC no responde) y dos segundos después de una
escritura. Lo que queda por enviar al dejar la app sale en ese momento; en segundo plano no se inicia nada más. No se sincronizan la foto de perfil, las preferencias del teléfono ni sus permisos.
