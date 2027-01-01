# Rendimiento

> **Estado:** Aplicable. Los presupuestos se miden en un teléfono real antes de cada publicación. iOS no se ha medido.

| Medida | Presupuesto |
|---|---|
| Arranque en frío (lanzador a primer fotograma) | Menos de 1 s |
| Memoria en uso (PSS) | Menos de 300 MB |
| APK por arquitectura | Menos de 40 MB |
| APK universal | Menos de 100 MB |

Con el paquete de publicación instalado, nunca la compilación de desarrollo:

```bash
adb shell am force-stop com.nb.capital
adb shell am start -W -n com.nb.capital/.MainActivity   # TotalTime = arranque en frío
adb shell dumpsys meminfo com.nb.capital | grep "TOTAL PSS"
```

* La base se abre en un aislado propio y las consultas son reactivas, así que la interfaz no espera a SQLite.
* El primer fotograma sale con el tema y el idioma elegidos; los avisos, los widgets y la sincronización van después.
* Las pruebas de `test/edge_cases/` cargan cifras enormes y textos muy largos en cada pantalla.
