# Constitución

> **Estado:** Aplicable. Se modifica únicamente mediante un ADR aceptado.

Cada regla dice qué la hace cumplir: una regla sin mecanismo es una intención.

| Regla | Mecanismo |
|---|---|
| **1. Nada sale del teléfono sin que la persona lo pida.** Los destinos de red son los de [ADR-003](../adr/003-network-exit.md) y el PC vinculado. Sin telemetría, analítica ni cuentas | `tool/guardianes/red.dart` y `salidas.dart` |
| **2. Nada de la persona en los registros.** Ni `print` en Dart ni `Log` en Kotlin | `tool/guardianes/registro.dart` |
| **3. El dinero es exacto.** Enteros en centésimas, nunca coma flotante; una moneda no se suma con otra sin tasa | `test/dominio/` |
| **4. Los datos son de la persona.** Un archivo SQLite, sin copia automática a la nube, exportable. Una migración publicada no se edita | `architecture_guardrails_test`, `test/database/` |
| **5. La app nunca pide credenciales del banco ni mueve dinero** | Revisión |
| **6. La hora sale de un solo sitio**, `Clock` | `architecture_guardrails_test` |
| **7. Las capas no se saltan** ([arquitectura](README.md)) | `architecture_guardrails_test` |
| **8. Sin culpa ni prisa.** Ningún texto reprocha un gasto ni empuja a comprar | Revisión |
| **9. Lo que se distribuye es abierto** y compatible con Apache 2.0 | `tool/guardianes/licencias.dart` |
| **10. Todo en tres idiomas y en todos los temas**, los de papel incluidos | `tool/guardianes/i18n.dart`, `test/edge_cases/` |
| **11. La documentación es parte del cambio** | `tool/guardianes/docs.dart` |
