# Las fuentes del parche

Todo lo que hace falta para volver a construir los dos parches de la v1.0.0. Salen idénticos, byte a byte. (El código de la
v0.9 está en la etiqueta [`v0.9`](../../../tree/v0.9).)

*Everything needed to rebuild both patches, byte for byte. Comments are in Spanish.*

## Construirlo

Necesitas tu ROM de **Virtua Racing (USA)**, Python 3 con `numpy` y [SGDK](https://github.com/Stephane-D/SGDK) para Windows
(probado con la 2.11; solo se usan su ensamblador y su enlazador de 68000).

```
python construir.py "Virtua Racing (USA).md" --salida salida --sgdk C:\ruta\a\sgdk
```

En `salida` queda `vr_20fps.bin`, una ROM intermedia. Faltan dos pasos más:

```
python consola.py "Virtua Racing (USA).md" salida/vr_20fps.bin salida/paso2.bin
python rapido.py salida/paso2.bin "Virtua Racing (USA).md" salida/vr_remastered.bin
```

El último escribe también `vr_remastered.ips`, **el parche que se publica**. Las ROM parcheadas son solo para probar: **no se comparten**.

### La versión con el marcador clásico

El mismo código, con `--clasica`. El logo lleva otro rótulo, así que hay que volver a escribirlo antes (pide `Pillow`):

```
python logo.py --clasica
python construir.py "Virtua Racing (USA).md" --salida clasica --sgdk C:\ruta\a\sgdk --clasica
```

Después, los mismos dos pasos con la carpeta `clasica`. Para volver a la normal, `python logo.py`.

## Qué es cada archivo

| Archivo | Qué hace |
|---|---|
| `veinte.s` | El corazón del parche, en ensamblador de 68000: el ritmo de 20 imágenes por segundo, la interpolación, la distancia de dibujado, el cielo, el suelo, el marcador, la intro… Lleva también los cambios sueltos del programa del SVP |
| `dos.s` | El modo de 2 jugadores: el marcador de cada uno en su franja y los coches nuevos |
| `telemetria.s`, `letras.bin` | La pantalla de datos (mantener START), la lectura del mando de 6 botones y los coches nuevos en la repetición. Las letras son una tipografía de 5x7 dibujada a mano |
| `paleta.s` | Las cargas de paleta y el tiempo de la vuelta |
| `construir.py` | Ensambla todo, comprueba que la ROM es la buena y escribe el `.ips` |
| `consola.py` | El segundo paso: ajusta el programa del SVP y marca los tejados que solo se ven por arriba |
| `rapido.py` | El tercer paso: el dibujo de polígonos y la geometría, más ligeros |
| `pintado.py` | Genera el pintado de polígonos nuevo para el SVP |
| `ssp.py` | Ensamblador mínimo del SSP1601, el procesador del SVP |
| `coches.py` | Los modelos: monoplazas, cabina, manos y volante |
| `bolos.py` | La escena de los bolos |
| `mapa.py` | El mapa del circuito, a partir de los dibujos de tu ROM |
| `logo.py`, `cartela.py`, `choque.py` | El logo, el rótulo REMASTERED y el sonido del choque. Se lanzan a mano solo si cambias algo (los dos primeros piden también `Pillow`) |

`pintado.s`, `coches.s`, `bolos.s` y `mapa.s` se generan al construir y no están aquí. `mapa.s` y parte de `pintado.s` salen de
la ROM de cada uno.
