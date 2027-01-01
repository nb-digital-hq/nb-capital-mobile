# ADR-005: Temas y lenguajes de la suite

> **Estado:** Aceptado.

**Fecha:** 2026-12-31

## Contexto

La suite comparte 100 temas y tres lenguajes de diseño.

## Alternativas consideradas

1. **El catálogo común generado.**
2. **Una paleta propia**, distinta a la del escritorio.

## Decisión

El catálogo se genera en `lib/shared/theme/temas_suite.dart`, con los de NB Capital primero. Tonal, Suave y Nítido
cambian formas y bordes, no el contenido.

## Consecuencias

Toda vista se prueba en los 100 temas, los de papel incluidos.
