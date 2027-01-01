# ADR-003: Una sola puerta de red

> **Estado:** Aceptado.

**Fecha:** 2026-12-31

## Contexto

La app no necesita internet, salvo para consultar precios y tasas o buscar una versión nueva.

## Alternativas consideradas

1. **Una puerta con destinos acotados y un guardián automático.**
2. **Revisión manual**, que falla con el primer descuido.

## Decisión

`lib/core/network/salidas.dart` construye todos los clientes públicos, solo con HTTPS y solo hacia los hosts de su
destino. Los dos empiezan con un gesto de la persona:

| Destino | Hosts | Cuándo |
|---|---|---|
| `precios` | `open.er-api.com`, `api.coingecko.com`, `stooq.com` | Al actualizar tasas o precios de inversiones |
| `actualizaciones` | `api.github.com`, `github.com` | Solo en Android, al tocar «Buscar actualizaciones» |

Viaja la moneda o el símbolo consultado, nunca cantidades, cuentas ni datos de la persona.

## Consecuencias

Un destino nuevo exige una decisión nueva y un cambio en [PRIVACY.md](../../PRIVACY.md). `tool/guardianes/red.dart`
rechaza cualquier otro cliente. El PC vinculado usa `core/network/sincronizacion/`, con certificado fijado.
