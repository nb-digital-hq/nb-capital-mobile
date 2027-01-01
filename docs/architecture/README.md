# Arquitectura

> **Estado:** Implementado.

| Documento | Contenido |
|---|---|
| [Constitución](constitution.md) | Las reglas que ningún cambio puede romper |
| [Almacenamiento](storage.md) | Base local, copias y restauración |
| [Sincronización](sync.md) | El enlace con NB Capital de escritorio |
| [Plataforma](platform.md) | Permisos, código nativo, puente con NB Hub y iOS |
| [Internacionalización](i18n.md) | Idiomas, catálogos, cifras y fechas |
| [Dependencias](dependency-policy.md) | Qué se admite y para qué está cada paquete |

## Capas

```text
features/*          Pantallas y formularios (Flutter)
   lee providers de core/datos.dart y llama a las reglas
core/dominio        Reglas del dinero: extensiones sobre la base, una por área
core/database       Drift y SQLite, motor de sincronización
core/network        Única puerta de red
core/platform       Puentes con Android e iOS
```

* `core/` y `shared/` no dependen de `features/`.
* Toda escritura pasa por `core/dominio`, que valida y agrupa los cambios en una transacción. Las pantallas nunca
  escriben en una tabla.
* Las lecturas son reactivas: al cambiar una tabla se recalculan solo las vistas que dependen de ella.

## El dinero

* Los montos son enteros en centésimas (`*_minor`) y las tasas, puntos básicos (`*_bp`). Las cantidades y precios de
  inversión van en `*_e8`. Nunca se guardan decimales de coma flotante.
* El saldo de una cuenta se calcula: saldo inicial más movimientos. No se guarda.
* Cada monto lleva su moneda. Sumar monedas distintas exige una tasa anotada; si falta, se dice y no se inventa.
* Las reglas son las mismas de NB Capital de escritorio, escritas en Dart, y las pruebas de `test/dominio/` fijan los
  resultados. Los comentarios que citan un ADR en `core/dominio` y `core/sync` se refieren a los del escritorio.
