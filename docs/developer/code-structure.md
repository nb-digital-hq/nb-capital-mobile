# Estructura del código

> **Estado:** Implementado. Las capas están en [arquitectura](../architecture/README.md).

```text
lib/
  app/            Armazón, rutas, barra inferior y tareas al abrir o volver
  core/
    dominio/      Reglas del dinero, una extensión de la base por área
    database/     Drift, esquema generado y motor de sincronización
    importar/     Lectura de extractos y facturas
    network/      Única puerta de red y enlace con el PC
    services/     Avisos, copias, widgets, puente con NB Hub
    sync/, l10n/, clock/, platform/, navegacion/
  features/       Una carpeta por módulo
  shared/capital/ Piezas y formularios del dinero
  shared/         Tema, componentes y utilidades
android/app/src/main/kotlin/   Avisos, widgets, puente, actualizador, íconos por tema
ios/Runner/       Proyecto iOS
test/             Pruebas por área
tool/guardianes/  Guardianes de verificación
tool/qa/          Pruebas con el escritorio y capturas sin teléfono
tool/gen_app_icons.py   Íconos desde el SVG del logotipo
```

Identificadores y comentarios en español. Las pantallas leen con `ref.watch` sobre los providers de `core/datos.dart`
y escriben con las reglas de `core/dominio`; nunca escriben en una tabla ni llaman a la red directamente.
