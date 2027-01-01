# NB Capital Mobile

<p align="center">
  <img src="docs/assets/branding/NB_Capital_Mobile.svg" alt="NB Capital Mobile" width="112" height="112">
</p>

<p align="center">
  <strong>Tu dinero en tu teléfono: qué tienes, qué debes y qué viene. Y en ningún otro sitio.</strong>
</p>

<p align="center">
  <a href="LICENSE"><img alt="Licencia: Apache 2.0" src="https://img.shields.io/badge/licencia-Apache%202.0-blue.svg"></a>
  <img alt="Versión 1.0" src="https://img.shields.io/badge/versi%C3%B3n-1.0-informational.svg">
  <img alt="Plataformas: Android, iOS (sin probar)" src="https://img.shields.io/badge/plataformas-Android%20%7C%20iOS%20(sin%20probar)-lightgrey.svg">
  <img alt="Hecha con Flutter" src="https://img.shields.io/badge/Flutter-Drift%20%2B%20Riverpod-02569B.svg">
  <img alt="Cero telemetría" src="https://img.shields.io/badge/telemetr%C3%ADa-ninguna-success.svg">
</p>

<p align="center">
  <a href="README.md">English</a> · <strong>Español</strong>
</p>

---

## En pocas palabras

NB Capital Mobile es una app de finanzas personales libre y de código abierto. Hace lo mismo que NB Capital en el
PC, pensada para el momento en que gastas: un toque en **+**, el monto, la categoría y listo. Cuentas,
bolsillos, metas, deudas, tarjetas, suscripciones, inversiones, gastos compartidos y **el Cuaderno**, para quien presta
o vende a cuotas. Todo se queda en tu teléfono: sin registrarte, sin nube y sin telemetría. Nunca pide la clave de tu banco
y no puede mover dinero. Forma parte de la suite comunitaria de NB Digital, con licencia Apache 2.0.

## Qué hace

| Área | Qué tienes |
|---|---|
| **Hoy** | Tu patrimonio, cómo va el mes, el colchón de emergencia y lo que viene |
| **+** | Un gasto en segundos, transferencias, cuotas y facturas electrónicas desde su código QR, una foto o un PDF |
| **Movimientos** | Búsqueda y filtros, varios a la vez, y extractos del banco en CSV, OFX o PDF que revisas antes de guardar |
| **El Cuaderno** | Clientes, préstamos y ventas a cuotas, lo vencido y recibos como imagen, PDF o texto |
| **Cuentas y tarjetas** | Saldos en varias monedas, corte y pago, mejor día para comprar, cuotas o contado, CDT |
| **Bolsillos y metas** | Reparte tu dinero sin moverlo, reglas para la nómina, metas de ahorro y semáforo de deseos |
| **Deudas** | Bola de nieve o avalancha, y cuánto ahorra un pago extra |
| **Suscripciones y mercado** | Próximos cobros, cobros repetidos que encuentra por ti y precios por tienda |
| **Inversiones, grupos y laboratorio** | Portafolio, inmuebles y arriendos, gastos compartidos, calculadoras y tasas de cambio |
| **Tu futuro** | Una línea con lo que tendrás y qué cambia si compras, cambias de trabajo o adelantas una deuda |
| **El río y el cierre** | A dónde se fue el año, y seis pasos cortos para dejar cada mes en orden |
| **El Mostrador** | Catálogo, ventas, fiado, existencias, caja del día y recibos con tu nombre |
| **Tu PC** | Sincronización opcional con NB Capital de escritorio por tu red local, cifrada y sin nadie en medio |
| **Personalización** | Los 100 temas de la suite, tres lenguajes de diseño, ícono de la app, avisos y widgets (Android) |
| **Idiomas** | Español, inglés y portugués |

## Garantías de privacidad

Las hacen cumplir el código y comprobaciones automáticas; la declaración completa está en [PRIVACY.md](PRIVACY.md) y
en [privacidad](docs/audit/privacy.md).

* **Cero telemetría y cero registros.** Sin analítica, sin informes de fallos y sin archivos de registro.
* **Una sola puerta de red.** Tasas de cambio y precios de inversiones, solo cuando los pides y enviando la moneda o el
  símbolo, nunca cuánto tienes; GitHub, solo al tocar «Buscar actualizaciones»; y tu propio PC, solo tras
  vincularlo. Cualquier otro cliente hace fallar las comprobaciones.
* **Discreta de fábrica.** Los avisos y los widgets no muestran montos ni nombres hasta que tú lo eliges.
* **No es asesoría financiera.** Los cálculos parten de lo que tú anotas.

## Arquitectura de un vistazo

```mermaid
flowchart LR
  UI["Interfaz<br/>Flutter"] --> DO["Reglas del dinero<br/>core/dominio"]
  DO --> DB[("Drift / SQLite<br/>todo lo que anotas")]
  UI --> NAT["Puentes de Android<br/>avisos, widgets"]
  DB <--> SY["Motor de sincronización"]
  SY --> NET{{"lib/core/network<br/>única puerta de red"}}
  NET -. "red local" .-> PC(("Tu PC"))
  NET -. "solo si lo pides" .-> PR(("Tasas y precios"))
  NET -. "solo si lo pides" .-> GH(("Publicaciones de GitHub"))
```

Más detalle en [docs/architecture](docs/architecture/README.md).

## Capturas y vídeo

[![Un recorrido por NB Capital Mobile](docs/assets/screenshots/es/demo-poster.webp)](docs/assets/video/nb-capital-mobile-demo-es.mp4)

*Un recorrido corto por la app real con un perfil ficticio ([MP4](docs/assets/video/nb-capital-mobile-demo-es.mp4)).*

| Hoy | Tu futuro | El río del dinero |
|---|---|---|
| ![Hoy](docs/assets/screenshots/es/today.webp) | ![Tu futuro](docs/assets/screenshots/es/future.webp) | ![El río del dinero](docs/assets/screenshots/es/river.webp) |

| El cierre del mes | El Mostrador | Ventas y márgenes |
|---|---|---|
| ![El cierre del mes](docs/assets/screenshots/es/close.webp) | ![El Mostrador](docs/assets/screenshots/es/counter.webp) | ![Ventas y márgenes](docs/assets/screenshots/es/sales.webp) |

| Anotar un gasto | Movimientos | El Cuaderno |
|---|---|---|
| ![Anotar un gasto](docs/assets/screenshots/es/add.webp) | ![Movimientos](docs/assets/screenshots/es/transactions.webp) | ![El Cuaderno](docs/assets/screenshots/es/notebook.webp) |

| Bolsillos | Metas | Deudas |
|---|---|---|
| ![Bolsillos](docs/assets/screenshots/es/envelopes.webp) | ![Metas](docs/assets/screenshots/es/goals.webp) | ![Deudas](docs/assets/screenshots/es/debts.webp) |

| Tarjetas | Tu año | Tema de papel |
|---|---|---|
| ![Tarjetas](docs/assets/screenshots/es/cards.webp) | ![Tu año](docs/assets/screenshots/es/year.webp) | ![Tema de papel](docs/assets/screenshots/es/paper.webp) |

Los nombres y montos de estas imágenes se generaron para la demostración; no son de nadie.

## Instalación rápida

Descarga desde la página de publicaciones y verifica con `SHA256SUMS` y su firma Ed25519 `SHA256SUMS.sig` (ver
[cadena de suministro](docs/audit/supply-chain.md)).

| Dispositivo | Paquete |
|---|---|
| La mayoría de teléfonos Android (64 bits) | `NB-Capital-Mobile-1.1.0-arm64-v8a.apk` |
| Teléfonos Android antiguos de 32 bits | `NB-Capital-Mobile-1.1.0-armeabi-v7a.apk` |
| Emuladores Android, Chromebooks Intel/AMD | `NB-Capital-Mobile-1.1.0-x86_64.apk` |
| Cualquier Android | `NB-Capital-Mobile-1.1.0-universal.apk` |
| iPhone y iPad | `NB-Capital-Mobile-1.1.0-ios-unsigned.ipa` (**sin probar**) |

Android 8.0 o posterior es la plataforma verificada. Como la app no viene de una tienda, Android avisa antes de
instalarla. La edición de iOS se publica **sin probar en un dispositivo real** y sin firma de Apple: hay que firmarla
para instalarla. Los avisos, los widgets, el ícono por tema, el puente con NB Hub y el actualizador son solo de Android.

Para compilar desde el código:

```bash
just setup                                   # dependencias, código de Drift y textos
flutter run --dart-define=NB_DEMO=true       # con el perfil ficticio de demostración
just apk
```

Detalles: [puesta en marcha](docs/developer/setup.md).

## Documentación

| Si quieres… | Lee |
|---|---|
| Usar la aplicación | [Manual de uso](docs/user/README.md) |
| Evaluarla para una institución | [Instituciones](docs/institution/README.md) |
| Entender cómo está construida | [Arquitectura](docs/architecture/README.md) |
| Saber por qué está construida así | [ADR](docs/adr/README.md) |
| Contribuir | [CONTRIBUTING.md](CONTRIBUTING.md) y [guía de desarrollo](docs/developer/README.md) |
| Trabajar en ella con un agente de IA | [AGENTS.md](AGENTS.md) |

## Contribuciones, seguridad y conducta

Las contribuciones son bienvenidas bajo el Developer Certificate of Origin (`git commit -s`); ver
[CONTRIBUTING.md](CONTRIBUTING.md). Las vulnerabilidades se reportan en privado como indica
[SECURITY.md](SECURITY.md). La participación se rige por el [Código de conducta](CODE_OF_CONDUCT.md).

## Licencia y marcas

Apache License 2.0; ver [LICENSE](LICENSE) y [NOTICE](NOTICE). Los nombres "NB", "NB Digital", "NB Capital" y
"NB Capital Mobile" y sus logotipos no están licenciados bajo Apache 2.0; ver [TRADEMARKS.md](TRADEMARKS.md). Para
citar el proyecto, usa [CITATION.cff](CITATION.cff).
