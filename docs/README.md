# NB Capital Mobile: documentación

> **Estado:** Aplicable.

Este directorio es la fuente única de verdad de NB Capital Mobile. Si el código y un documento discrepan hay un
defecto, que se corrige en uno de los dos.

| Sección | Pregunta que responde |
|---|---|
| [Manual de uso](user/README.md) | ¿Cómo se usa la aplicación? |
| [Arquitectura](architecture/README.md) | ¿Cómo está construida y qué reglas la rigen? |
| [Decisiones](adr/README.md) | ¿Qué se decidió y por qué? |
| [Desarrollo](developer/README.md) | ¿Cómo se compila, se prueba y se publica? |
| [Auditoría](audit/README.md) | ¿Qué garantías de privacidad y seguridad se pueden comprobar? |
| [Diseño](design/README.md) | ¿Cómo se ve y se usa la interfaz? |
| [Instituciones](institution/README.md) | ¿Qué relación tiene con la oferta institucional? |
| [Legal](legal/README.md) | ¿Bajo qué condiciones se usa y se distribuye? |
| [Marca](assets/branding/README.md) | Recursos gráficos |

## Convenciones

* Cada documento declara su estado en las primeras líneas: **Implementado** (el código lo refleja), **Aceptado** (una
  decisión vigente) o **Aplicable** (una norma o guía).
* Cada hecho tiene un documento propietario; los demás enlazan.
* Lo que no se ha comprobado en un dispositivo real se dice.
* La documentación está en español; los archivos de comunidad de la raíz, en inglés. Sin emoticonos.
* `tool/guardianes/docs.dart` comprueba títulos, estados, enlaces, rutas de una máquina concreta y trabajo pendiente.
