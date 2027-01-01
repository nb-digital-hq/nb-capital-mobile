# ADR-009: Actualizaciones desde GitHub

> **Estado:** Aceptado.

**Fecha:** 2026-12-31

## Contexto

La app se instala fuera de una tienda.

## Alternativas consideradas

1. **Buscar bajo demanda desde Acerca de.**
2. **Consultar en segundo plano**, contrario a [ADR-003](003-network-exit.md).

## Decisión

En Android, «Buscar actualizaciones» consulta la última publicación, descarga el APK de la arquitectura del
teléfono, comprueba tamaño y SHA-256 y lo entrega al instalador del sistema. La edición de tienda se compila sin
esto.

## Consecuencias

Android rechaza un APK firmado con otra clave.
