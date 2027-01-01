# ADR-001: Flutter, Drift y Riverpod

> **Estado:** Aceptado.

**Fecha:** 2026-12-31

## Contexto

NB Capital de escritorio es una app de Tauri. El teléfono necesita cámara, avisos, widgets y trabajar sin conexión,
y la suite ya tiene cuatro apps móviles.

## Alternativas consideradas

1. **Flutter con Drift y Riverpod**, como las demás apps móviles de la suite.
2. **Tauri móvil**, que comparte código con el escritorio pero no resuelve los servicios nativos.

## Decisión

Flutter estable, Drift sobre SQLite, Riverpod y `go_router`. Las reglas del dinero se escriben en Dart y se
comprueban con los resultados del escritorio.

## Consecuencias

Hay dos implementaciones de las mismas reglas. Las sujetan el esquema generado, los textos generados y las pruebas
de `test/dominio/`.
