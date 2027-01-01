# ADR-006: Sincronización directa con el escritorio

> **Estado:** Aceptado.

**Fecha:** 2026-12-31

## Contexto

Los datos de dinero no deben pasar por un servidor de nadie.

## Alternativas consideradas

1. **Enlace directo por la red local** con certificado fijado.
2. **Nube propia o de terceros**, contraria a la [Constitución](../architecture/constitution.md).

## Decisión

El teléfono se vincula con un código QR de un solo uso e intercambia cambios con NB Capital de escritorio, que
ordena las revisiones. Un choque nunca se resuelve en silencio. Detalle en
[sincronización](../architecture/sync.md).

## Consecuencias

Solo sincroniza con los dos equipos encendidos, en la misma red y con la app abierta.
