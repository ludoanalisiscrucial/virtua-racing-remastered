# Las fuentes del parche

Todo lo que hace falta para volver a construir `Virtua_Racing_Remastered_v0.993.ips`. Sale idéntico, byte a byte. (El código de la
v0.9 está en la etiqueta [`v0.9`](../../../tree/v0.9).)

*Everything needed to rebuild the patch, byte for byte. Comments are in Spanish.*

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

Un emulador cobra lo mismo por ejecutar el programa del SVP desde su memoria interna que desde el
cartucho; la consola, no. Por eso ahí el trabajo pesado vuelve al programa de SEGA, que corre en la memoria interna.

## Qué es cada archivo

| Archivo | Qué hace |
|---|---|
| `veinte.s` | El corazón del parche, en ensamblador de 68000: el ritmo de 20 imágenes por segundo, la interpolación, la distancia de dibujado, el cielo, el suelo, el marcador, la intro… Lleva también los cambios sueltos del programa del SVP |
| `telemetria.s`, `letras.bin` | La pantalla de datos (mantener START), la lectura del mando de 6 botones y los coches nuevos en la repetición. Las letras son una tipografía de 5x7 dibujada a mano |
| `construir.py` | Ensambla todo, comprueba que la ROM es la buena y escribe el `.ips` |
| `consola.py` | El segundo paso: devuelve el trabajo pesado del SVP a su memoria interna, y marca los tejados que solo se ven por arriba |
| `rapido.py` | El tercer paso: reescribe el dibujo de polígonos para que el chip haga un 18 % menos de trabajo |
| `pintado.py` | Genera el pintado de polígonos nuevo para el SVP: la misma imagen con un 40 % menos de instrucciones |
| `ssp.py` | Ensamblador mínimo del SSP1601, el procesador del SVP |
| `coches.py` | Los modelos: monoplazas, cabina, manos y volante |
| `bolos.py` | La escena de los bolos |
| `mapa.py` | El mapa del circuito, a partir de los dibujos de tu ROM |
| `logo.py`, `cartela.py`, `choque.py` | El logo, el rótulo REMASTERED y el sonido del choque. Se lanzan a mano solo si cambias algo (los dos primeros piden también `Pillow`) |

`pintado.s`, `coches.s`, `bolos.s` y `mapa.s` se generan al construir y no están aquí. `mapa.s` y parte de `pintado.s` salen de
la ROM de cada uno.

## Las herramientas de medida (`../medir/`)

Con ellas se vio qué frenaba al juego. Son herramientas de taller, sin pulir.

| Archivo | Para qué |
|---|---|
| `mame_vr.ps1` | Lanza MAME con uno de los scripts `.lua` y, si hace falta, su depurador |
| `*.lua` | Imágenes por segundo, línea en la que acaba cada trabajo, trazas del 68000 y del SVP, RAM libre, copias a la pantalla (`vr_dma.lua`, para BizHawk) |
| `analizar.py`, `fases_svp.py`, `ocupado_68k.py`, `llamadas.py`, `ver_*.py` | Leen lo que sacan los scripts y lo resumen |
| `svp/vrsim.c` | Simulador del SVP: ejecuta el programa del chip sobre volcados de su memoria, sin emulador, y cuenta instrucciones |
| `svp/compara.py`, `svp/azar.py` | Comparan dos versiones con `vrsim`: el coste, los píxeles que cambian y si algo se cuelga con datos estropeados |
| `svp/des.py`, `svp/img.py` | Desensamblan el SSP1601 y pasan a imagen lo que ha pintado el chip |
| `svp/biz_vol.lua`, `svp/biz_volm.lua` | Sacan los volcados con BizHawk. No van incluidos: llevan datos del juego |

`vrsim.c` se compila con cualquier gcc: `gcc -O2 -o svp/vrsim.exe svp/vrsim.c`.
