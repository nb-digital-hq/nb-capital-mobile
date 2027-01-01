# Convenciones de interfaz

> **Estado:** Aplicable. Lo vigilan `test/design_system/`, `test/accessibility/` y `test/edge_cases/`.

## Estructura

* Barra inferior con Hoy, Movimientos, **+**, Cuaderno y Más ([ADR-004](../adr/004-information-architecture.md)). El
  + es más grande, va siempre en acento y no cambia de sitio.
* Las cuatro secciones llevan cabecera grande (`TopBar`) con el avatar del perfil y sus acciones. Las demás pantallas
  usan `SubHeader`: atrás, título y una acción.
* Los formularios se abren en una hoja inferior (`mostrarFormulario`) y las elecciones, en `elegirDe`.

## Piezas del dinero (`lib/shared/capital/`)

| Pieza | Uso |
|---|---|
| `FilaDinero`, `TarjetaFilas` | Toda lista: ícono, título, detalle y cifra |
| `Extremos` | Un texto y su cifra al otro lado; si no caben, la cifra baja de renglón |
| `Cifra`, `RejillaCifras` | Un rótulo con su valor |
| `Segmentos` | Las pestañas dentro de una pantalla |
| `CampoDinero`, `CampoTasa`, `CampoOpcion`… | Campos de formulario |

Una cifra nunca se recorta con puntos suspensivos: reduce su letra o baja de renglón.

## Color, letra y movimiento

* Un acento por pantalla, el del tema. Verde y rojo solo para dinero que entra o que falta, siempre con su signo.
* Cifras y títulos con Space Grotesk; el resto con Manrope. Los tamaños salen de `context.type`.
* Radios, espacios y tiempos salen de `ScRadius`, `ScSpace` y `ScMotion`. Los lenguajes Tonal, Suave y Nítido cambian
  formas y bordes, no el contenido.
* En los temas de papel: sin elevación, filetes de tinta y sin movimiento. «Quitar animaciones» del sistema se respeta.

## Accesibilidad

* Contraste AA en los 100 temas y zona táctil mínima de 48 dp.
* Toda acción con solo ícono tiene nombre para el lector de pantalla.
* Letra al 200 % y 320 px de ancho sin desbordes, y ninguna palabra partida en ningún idioma.
* En horizontal, la pantalla de anotar pone el teclado al lado.
