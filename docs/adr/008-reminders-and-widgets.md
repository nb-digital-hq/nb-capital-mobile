# ADR-008: Avisos y widgets locales y discretos

> **Estado:** Aceptado.

**Fecha:** 2026-12-31

## Contexto

Un aviso de cobro es útil y a la vez revela cuánto y a quién en la pantalla de bloqueo.

## Alternativas consideradas

1. **Avisos programados en el teléfono, discretos de fábrica.**
2. **Avisos desde un servidor**, que sabría cuándo pagas.

## Decisión

Los avisos usan `AlarmManager`, uno por vencimiento. De fábrica no muestran montos ni nombres, y los widgets siguen
la misma preferencia.

## Consecuencias

Solo existen en Android. Sin permiso de alarmas exactas pueden retrasarse, y la app lo dice.
