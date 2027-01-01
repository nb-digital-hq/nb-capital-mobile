# NB Capital Mobile para instituciones

> **Estado:** Aplicable. **Audiencia:** dirección y áreas de tecnología, jurídicas y de cumplimiento.

NB Capital Mobile es una aplicación para personas: las finanzas de quien la usa, en su teléfono, sin cuentas ni
servidores.

## Lo que la aplicación es

* **Completa y gratuita.** Ninguna función se reserva a una edición de pago.
* **Local.** Sin cuentas, sin servidores de NB Digital y sin telemetría ([privacidad](../audit/privacy.md)).
* **Abierta.** Apache License 2.0, con todo lo que se distribuye dentro de la app también abierto
  ([licencias](../legal/licensing.md)).

## Dos modelos sobre la misma base

* **Las aplicaciones para personas son de código abierto.** NB Capital Mobile es una de ellas.
* **Los módulos y servicios de gobernanza para instituciones son de pago**, con una licencia comercial institucional
  por suscripción, y no forman parte de este repositorio.
* **La frontera es técnica.** NB Capital Mobile no depende de ningún componente comercial, no habla con ningún
  servidor institucional y no envía a nadie los datos financieros de la persona.

NB Capital Mobile no contiene ninguna parte institucional. Ningún dato sale de la app hacia un servidor de una
institución sin una decisión nueva, documentada y aceptada por la persona.

## Despliegue en dispositivos gestionados

* **Android:** los APK firmados de cada publicación se pueden distribuir con la consola de gestión de dispositivos
  de la institución. La huella del certificado de firma está en [cadena de suministro](../audit/supply-chain.md).
* **iOS:** el `.ipa` se publica sin firma de Apple y sin haberse probado en un dispositivo real; una institución
  que lo despliegue lo firma con su propio perfil.
* La app no requiere salida a internet; las consultas posibles (tasas, precios y actualizaciones) son opcionales y
  las pide la persona ([ADR-003](../adr/003-network-exit.md)).

## Datos personales

La app no trata datos personales en servidores: todo queda en el teléfono de la persona
([protección de datos](../legal/data-protection.md)). No presta asesoría financiera ni se conecta a bancos.
