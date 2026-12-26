<table><tr>
<td><a href="https://www.youtube.com/@ludoanalisiscrucial"><img src="recursos/logo-ludoanalisis-crucial.png" width="64" alt="LudoAnálisis Crucial"></a></td>
<td>Un parche de <b><a href="https://www.youtube.com/@ludoanalisiscrucial">LudoAnálisis Crucial</a></b>, el canal de análisis técnico de videojuegos retro.<br>
🎬 <a href="https://youtu.be/Pp9xHAihj94">Ver el vídeo: Virtua Racing REMASTERED, el ContraAtaque de Mega Drive</a> · 📺 <a href="https://www.youtube.com/@ludoanalisiscrucial?sub_confirmation=1">Suscríbete al canal</a><br>
💬 <a href="https://t.me/ludoanalisiscrucial">Comunidad en Telegram</a> · <a href="https://t.me/ludoanalisiscrucial/3">tema de Virtua Racing</a></td>
</tr></table>

# Virtua Racing Remastered (Mega Drive / Genesis) · v0.98

Un parche para el **Virtua Racing** de Mega Drive, el del chip SVP. El mismo cartucho y el mismo chip, pero con más
fluidez, más distancia de dibujado, coches con más detalle y la pantalla despejada.

![El original y el Remastered, en la misma carrera](capturas/01_cabina.png)

*La misma carrera en las dos versiones: a la izquierda, el original; a la derecha, el Remastered.*

*[English summary below](#english)*

---

## 🆕 v0.98: ya funciona en consola real

**[Descargar `Virtua_Racing_Remastered_v0.98.ips`](Virtua_Racing_Remastered_v0.98.ips)** · la misma para emulador y para consola. Sustituye a las anteriores.

**Probada en una Mega Drive de verdad con un Mega EverDrive Pro**: carrera completa y Free Run, gracias a los espectadores que se
ofrecieron a probarla y nos mandaron vídeos. ❤️

- **Arreglada la pantalla en negro** al empezar a jugar en consola, que tenían todas las versiones hasta la v0.96.
- **Arreglados los cuadritos y las rayitas** que salían en la imagen en consola.
- **Más fluida**: el chip SVP hace un 18 % menos de trabajo para dibujar lo mismo.

**Fallos pequeños que ya conocemos y que se están solucionando:**

- **Al cruzar la meta, la cámara da saltos** durante unos segundos. No afecta al resultado.
- **Con el mando de 6 botones, X, Y y Z pueden no responder** en alguna partida. Prueba a apagar y encender la consola.

**Si la pruebas en consola, cuéntalo** en el [tema de Virtua Racing de Telegram](https://t.me/ludoanalisiscrucial/3), en un *issue* o en los comentarios del
vídeo: qué aparato usas y qué tal va. Si algo falla, un vídeo del móvil ayuda muchísimo.

![Free Run remasterizado](capturas/03_free_run.png)

*Free Run, ya remasterizado: el puente se ve desde lejos y el marcador va en las franjas.*

---

## Qué cambia

| | Original | Remastered |
|---|---|---|
| **Imágenes por segundo en carrera** | unas 15 | **hasta 20**; en los sitios más cargados baja un poco |
| **Distancia de dibujado** | 8 tramos de pista | **12** en Big Forest, **11** en los otros dos |
| **Tu coche** | 104 polígonos | **140** |
| **Los dos rivales más cercanos** | 51 polígonos | **138** |
| **Marcador** | encima de la carrera | en las franjas negras de arriba y abajo |

Y además:

- **Cabina rediseñada**, con las manos y el volante con más polígonos.
- **Nubes en dos planos**, que se mueven al girar y con el viento.
- **El horizonte sigue a la cámara**, para que no asome cielo donde toca hierba.
- **Intro nueva**, también a unas 20 imágenes por segundo. No os la destripo.

La física, los circuitos y los rivales son los de SEGA: con los mismos botones, la carrera sale igual.

![La torre del puente ya se ve en el Remastered](capturas/02_distancia.png)

## Qué necesitas

**Tu copia de Virtua Racing, versión USA.** El parche no funciona con la europea ni con la japonesa.

| | |
|---|---|
| Juego | **Virtua Racing (USA)** |
| Tamaño | 2.097.152 bytes |
| CRC32 | `7E1A324A` |
| MD5 | `3d4e16e2743d453f206b1c305b12cd27` |
| SHA-1 | `ff969ae53120cc4e7cb1a8a7e47458f2eb8a2165` |

**Aquí no hay ROMs ni enlaces a ellas.** El parche solo contiene los cambios: sin tu copia del juego no sirve de nada.
Por favor, no pidáis la ROM ni compartáis la ya parcheada.

## Cómo se aplica

1. Descarga **[`Virtua_Racing_Remastered_v0.98.ips`](Virtua_Racing_Remastered_v0.98.ips)** (botón «Download raw file»), o
   todo el repositorio con **Code → Download ZIP**.
2. Haz una **copia** de tu ROM y trabaja con la copia.
3. Aplica el parche con cualquier programa de parches IPS:
   - En el navegador, sin instalar nada: **[Rom Patcher JS](https://www.marcrobledo.com/RomPatcher.js/)**. Eliges la ROM,
     eliges el `.ips` y pulsas *Apply patch*.
   - Con Python 3: **[`parchear.py`](parchear.py)**, incluido aquí. Comprueba que tu ROM es la buena antes de aplicar nada y
     guarda el resultado en un archivo nuevo: `python parchear.py "Virtua Racing (USA).md"`.
   - En Windows: **Lunar IPS** o **Floating IPS (Flips)**. *Apply IPS Patch* → el `.ips` → tu copia de la ROM.
4. Comprueba el resultado, si quieres ir sobre seguro:

| Ya parcheada | |
|---|---|
| CRC32 | `9504DBA1` |
| MD5 | `a7f0f7269a133c62f7f8b23ddd618292` |
| SHA-1 | `5b69e66cf9a9592fa6055bd97cca012a30b7fa4c` |

Si el CRC32 no coincide, casi seguro que la ROM de partida no era la USA, o que ya estaba parcheada: hay que
partir siempre de la original, no de una con una versión anterior.

## Cómo se juega

- **Emulador**: tiene que admitir el chip SVP. Probado en PC (Windows) con estos:

  | Emulador | Resultado |
  |---|---|
  | [BizHawk](https://tasvideos.org/BizHawk) 2.11.1 | Funciona (es donde está hecho) |
  | RetroArch, núcleo **Genesis Plus GX** | Funciona (intro y carrera en Big Forest) |
  | RetroArch, núcleo **PicoDrive** | Funciona (intro y carrera en Big Forest) |
  | MAME 0.289 | La v0.9 arrancaba y entraba en carrera; la v0.98 no la hemos jugado ahí |

  En móviles y consolas portátiles no está probado.
- **Consola real**: funciona en una **Mega Drive con Mega EverDrive Pro**, comprobado por un espectador. Hace falta un cartucho flash
  que admita el SVP. En **MiSTer** se ha jugado la v0.97, la prueba anterior; la v0.98 está pendiente de confirmar.
- **Controles**: los del juego original. Con el mando de 6 botones, **X, Y y Z** cambian la cámara.
- Al arrancar, el logo del canal sale con «HACK v0.98 OPT». Si lo ves, el parche está bien puesto.

## Si no te funciona

**Pantalla negra o imagen rota** casi siempre es la ROM de partida: el programa de parches no avisa si no es la buena.

1. **Mira el CRC32 de tu ROM antes de parchear**: tiene que ser `7E1A324A`.
   [Rom Patcher JS](https://www.marcrobledo.com/RomPatcher.js/) te lo enseña al cargarla.
2. **Que sea la USA.** Con la europea o la japonesa no funciona.
3. **Que esté en `.md`, `.bin` o `.gen`, no en `.smd`.** El `.smd` guarda los datos en otro orden: el parche se aplica sin
   error y el juego se queda en negro.
4. **Parte de una ROM sin tocar**, sin otros parches. Después de aplicar este, el CRC32 tiene que ser `9504DBA1`.
5. **Prueba el Virtua Racing original en el mismo emulador.** Si tampoco va, ese emulador no admite el chip SVP.

Si los dos CRC32 coinciden y sigue sin ir, cuéntalo en [Telegram](https://t.me/ludoanalisiscrucial/3), en un *issue* o en los comentarios del vídeo: qué emulador y qué
aparato usas, y qué sale en pantalla.

## Lo que hay que saber

- **En consola real está probada en un solo aparato**, una Mega Drive con Mega EverDrive Pro. Si la juegas en otro, **cuéntame qué tal**.
- **Todavía no es la 1.0.** Quedan los dos fallos de arriba y probar más los tres circuitos en consola.
- **2 jugadores** conserva el marcador, los coches y la velocidad del original.
- **Sigue siendo una imagen de 256 de ancho y con franjas negras**: es el rato que necesita la consola para copiar la imagen
  del chip a la pantalla.

¿Has encontrado un fallo? Cuéntalo en [Telegram](https://t.me/ludoanalisiscrucial/3), en un *issue* o en los comentarios del vídeo, con el circuito, la cámara y el
tiempo de vuelta que marcaba la pantalla.

## Cómo está hecho

Aquí está también **el código del parche**, para quien quiera curiosear, aprender o mejorarlo:

| Carpeta o archivo | Qué hay |
|---|---|
| [`fuente/`](fuente/LEEME.md) | El código del parche y cómo construirlo. Sale idéntico el `.ips` publicado; la v0.9 está en la etiqueta [`v0.9`](../../tree/v0.9) |
| [`medir/`](fuente/LEEME.md#las-herramientas-de-medida-medir) | Las herramientas con las que se midió el juego, incluido un simulador del chip SVP |
| [`parchear.py`](parchear.py) | El programa para aplicar el parche |

No partimos de ninguna decompilación: el juego se ha estudiado desensamblando la ROM original. Ni ese desensamblado ni ningún
dato sacado de la ROM están aquí.

**Herramientas y proyectos de otros que nos han servido** (no van incluidos, cada uno tiene su licencia):

| Proyecto | Para qué |
|---|---|
| [SGDK](https://github.com/Stephane-D/SGDK), de Stephane Dallongeville | Su ensamblador y su desensamblador de 68000 |
| [w64devkit](https://github.com/skeeto/w64devkit), de Chris Wellons | El gcc con el que se compila el simulador del SVP |
| [BizHawk](https://github.com/TASEmulators/BizHawk), con el núcleo [Genesis Plus GX](https://github.com/ekeeke/Genesis-Plus-GX) | Probar y medir la velocidad |
| [MAME](https://github.com/mamedev/mame) | Su depurador, para trazar el 68000 y el SVP |
| [ssp16as](https://github.com/mikewolak/ssp16as), de Mike Wolak | Ensamblador y desensamblador del SSP1601, para aprender cómo se programa el chip |
| [svp-lara-cart](https://github.com/mikewolak/svp-lara-cart) y [svp-mandelcam](https://github.com/mikewolak/svp-mandelcam), de Mike Wolak | Dos cartuchos hechos desde cero para el SVP: de ahí salieron las primeras pruebas, antes del parche |
| [svpdoc](https://notaz.gp2x.de/docs/svpdoc.txt), de Grazvydas Ignotas (notaz), y el trabajo pionero de Tasco Deluxe | La documentación del SVP |

## Hecho con IA

El código de este parche está hecho con inteligencia artificial: **[Claude](https://claude.com/claude-code)** (Anthropic) y
**[ChatGPT](https://chatgpt.com)** (OpenAI). La idea, las decisiones y las pruebas con el mando en la mano son de
LudoAnálisis Crucial.

## Créditos

- **Virtua Racing** © SEGA. Este parche es un proyecto de aficionado, gratis y sin relación con SEGA.
- Parche: **LudoAnálisis Crucial**, 2026. Puedes compartir el `.ips` libremente y sin cobrar, citando el canal.
- Código escrito con **Claude** (Anthropic) y **ChatGPT** (OpenAI).
- Licencia del código (`fuente/`, `medir/` y `parchear.py`): **MIT** (archivo [`LICENSE`](LICENSE)). No cubre el juego, que es de
  SEGA, ni el logo del canal, ni la tipografía.
- Tipografía del logo: **Bangers**, de Vernon Adams (SIL Open Font License).
- La chispa fue **Super Virtua Racing**, el port para Super Nintendo de
  [Retro Lab Conversion](https://www.youtube.com/watch?v=vy7iIT-QkQI), y vuestros comentarios pidiendo la
  revancha.

---

## English

**Virtua Racing Remastered v0.98** is a patch for the Mega Drive / Genesis version of Virtua Racing (the one with the SVP
chip). Same cartridge, same chip, but smoother, with a longer draw distance, more detailed cars and a clean screen.

### 🆕 v0.98: now working on real hardware

**[Download `Virtua_Racing_Remastered_v0.98.ips`](Virtua_Racing_Remastered_v0.98.ips)** · the same file for emulators and real hardware. Replaces earlier versions.

**Tested on a real Mega Drive with a Mega EverDrive Pro**, both a full race and Free Run, thanks to viewers who volunteered to try it
and sent us videos. ❤️

- **Fixed the black screen** when starting to play on a console, present in every version up to v0.96.
- **Fixed the small blocks and lines** that appeared in the picture on real hardware.
- **Smoother**: the SVP chip does 18% less work to draw the same picture.

**Small known issues, being fixed:**

- **The camera jumps around for a few seconds after the finish line.** It does not affect the result.
- **On a 6-button pad, X, Y and Z may not respond** in some sessions. Try turning the console off and on.

**If you try it on a console, please tell us** in the [English topic on Telegram](https://t.me/ludoanalisiscrucial/15), in an issue or in the video comments: your
device and how it runs. If something fails, a phone video helps a lot.

### About the patch

- **Frame rate**: about 15 fps → **up to 20 fps**, dropping slightly in the busiest spots.
- **Draw distance**: 8 track sections → **12** in Big Forest, **11** in the other two.
- **Cars**: yours goes from 104 to **140** polygons, and the two nearest rivals from 51 to **138**.
- **HUD** moved into the black bars, redesigned cockpit view, two layers of moving clouds and a new intro.
- Physics, tracks and rivals are SEGA's own: the same inputs give the same race.

**You need** your own copy of **Virtua Racing (USA)**, 2,097,152 bytes, CRC32 `7E1A324A`. The European and Japanese versions
will not work. There are no ROMs here, and no links to any.

**How to patch**: download `Virtua_Racing_Remastered_v0.98.ips` and apply it to a copy of your **original** ROM with
[Rom Patcher JS](https://www.marcrobledo.com/RomPatcher.js/) (in your browser), Lunar IPS or Floating IPS, or with the included
`parchear.py` (Python 3), which checks your ROM first. The patched ROM
should have CRC32 `9504DBA1`.

**Tested** on Windows in BizHawk 2.11.1 and RetroArch (**Genesis Plus GX** and **PicoDrive** cores). MAME 0.289 ran v0.9; we have not
played v0.98 there. **Real hardware**: confirmed by a viewer on a Mega Drive with a Mega EverDrive Pro. On **MiSTer**, the previous test build (v0.97) was
played; v0.98 is not confirmed there yet. Phones and handhelds are untested. 2-player mode keeps the original HUD, cars and speed.

**Not working?** A black screen or broken graphics almost always means the wrong source ROM, and patchers will not warn you:

1. Check the CRC32 **before** patching: it must be `7E1A324A` (Rom Patcher JS shows it when you load the ROM).
2. It must be the **USA** version, in `.md`, `.bin` or `.gen` format, **not `.smd`**, and with no other patches applied.
3. After patching, the CRC32 must be `9504DBA1`.
4. Try the original Virtua Racing in the same emulator. If that fails too, the emulator does not support the SVP chip.

If both CRC32 values match and it still fails, open an issue with your emulator, your device and what you see on screen.

**Source code**: the patch source is in [`fuente/`](fuente/LEEME.md) and rebuilds the published `.ips` byte for byte (v0.9: tag `v0.9`); the
profiling tools, including an SVP simulator, are in `medir/` (comments in Spanish). No decompilation was used: the game was
studied by disassembling the original ROM, and neither that disassembly nor any ROM data is included. Third-party tools and
references are linked in the table [above](#cómo-está-hecho).

**License**: our code (`fuente/`, `medir/` and `parchear.py`) is under the [MIT License](LICENSE). It does not cover the game, which
belongs to SEGA, the channel logo or the font.

**Made with AI**: the code was written with **Claude** (Anthropic) and **ChatGPT** (OpenAI). The idea, the decisions and the
hands-on testing are by LudoAnálisis Crucial.

Virtua Racing © SEGA. This is a free fan project, not affiliated with SEGA. You may share the `.ips` file freely and free of
charge, crediting the channel.
