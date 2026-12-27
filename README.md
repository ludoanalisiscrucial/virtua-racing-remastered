<table><tr>
<td><a href="https://www.youtube.com/@ludoanalisiscrucial"><img src="recursos/logo-ludoanalisis-crucial.png" width="64" alt="LudoAnálisis Crucial"></a></td>
<td>Un parche de <b><a href="https://www.youtube.com/@ludoanalisiscrucial">LudoAnálisis Crucial</a></b>, el canal de análisis técnico de videojuegos retro.<br>
🎬 <a href="https://youtu.be/Pp9xHAihj94">Ver el vídeo: Virtua Racing REMASTERED, el ContraAtaque de Mega Drive</a> · 📺 <a href="https://www.youtube.com/@ludoanalisiscrucial?sub_confirmation=1">Suscríbete al canal</a><br>
💬 <a href="https://t.me/ludoanalisiscrucial">Comunidad en Telegram</a> · <a href="https://t.me/ludoanalisiscrucial/3">tema de Virtua Racing</a></td>
</tr></table>

# Virtua Racing Remastered (Mega Drive / Genesis) · v0.9993

Un parche para el **Virtua Racing** de Mega Drive, el del chip SVP. El mismo cartucho y el mismo chip, pero con más
fluidez, más distancia de dibujado, coches con más detalle y la pantalla despejada.

![El original y el Remastered, en la misma carrera](capturas/01_cabina.png)

*La misma carrera en las dos versiones: a la izquierda, el original; a la derecha, el Remastered.*

*[English summary below](#english)*

---

## 🆕 v0.9993: 2 jugadores, marchas y muchos fallos menos

**[Descargar `Virtua_Racing_Remastered_v0.9993.ips`](Virtua_Racing_Remastered_v0.9993.ips)** · la misma para emulador y para consola. Sustituye a las anteriores.

Todo esto sale de los fallos que habéis ido encontrando los que la probáis en una Mega Drive de verdad y en MiSTer. ❤️ Desde la v0.993:

- **2 jugadores, remasterizado**: coches nuevos y un marcador para cada uno en su franja, arriba el jugador 1 y abajo el 2.
- **En manual, la marcha sale en grande** sobre la velocidad.
- **Algo más de fluidez** en las zonas cargadas.
- **Ya no asoman polígonos** por encima de otros al girar, por ejemplo en el túnel de Bay Bridge.
- **Las voces y los efectos no se cortan**, como pasaba con el «game over».
- **Fuera los parpadeos que quedaban**: las letras de RPM, la línea de arriba de la intro y la vuelta de la pausa a 2 jugadores.
- **Los boxes de Acropolis** se ven enteros desde cualquier ángulo.
- **Pantalla de datos** también a 2 jugadores: mantén **START 3 segundos** en plena carrera. Para salir hay que pulsar RESET, así que se
  pierde la carrera.

Esta versión ya la ha probado un espectador en **MiSTer**, y le va bien. En una **Mega Drive con Mega EverDrive Pro** están confirmadas las anteriores;
esta falta probarla ahí.

### Fluidez en consola real

Medida por el propio parche en partidas de espectadores, con versiones anteriores a esta:

| | Mega Drive + Mega EverDrive Pro | MiSTer |
|---|---|---|
| Un jugador, Big Forest (v0.992) | **18,5** de media; 16,0 en el peor tramo | **20,0** de media; 20,0 en el peor tramo |
| 2 jugadores (v0.9991; el máximo de este modo es 15) | sin medir | **14,9** de media |

Son imágenes por segundo; el peor tramo es de 5 segundos.

**Si la pruebas, cuéntalo** en el [tema de Virtua Racing de Telegram](https://t.me/ludoanalisiscrucial/3), en un *issue* o en los comentarios del
vídeo: qué aparato usas y qué tal va. Una foto de la pantalla de datos ayuda muchísimo.

![2 jugadores, con un marcador en cada franja](capturas/04_dos_jugadores.png)

*2 jugadores: el marcador de cada uno, en su franja.*

![Free Run remasterizado](capturas/03_free_run.png)

*Free Run, ya remasterizado: el puente se ve desde lejos y el marcador va en las franjas.*

---

## Qué cambia

| | Original | Remastered |
|---|---|---|
| **Imágenes por segundo en carrera** | unas 15 | **hasta 20**; en los sitios más cargados baja un poco (medidas en consola, [aquí](#fluidez-en-consola-real)) |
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

1. Descarga **[`Virtua_Racing_Remastered_v0.9993.ips`](Virtua_Racing_Remastered_v0.9993.ips)** (botón «Download raw file»), o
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
| CRC32 | `4897A130` |
| MD5 | `ff677a6c64bc2b8afec6f2808fe1cbad` |
| SHA-1 | `6d117c70dfaaabe942957dbc1de3bf2dc9f2074c` |

Si el CRC32 no coincide, casi seguro que la ROM de partida no era la USA, o que ya estaba parcheada: hay que
partir siempre de la original, no de una con una versión anterior.

## Cómo se juega

- **Emulador**: tiene que admitir el chip SVP. Probado en PC (Windows) con estos:

  | Emulador | Resultado |
  |---|---|
  | [BizHawk](https://tasvideos.org/BizHawk) 2.11.1 | Funciona (es donde está hecho) |
  | RetroArch, núcleo **Genesis Plus GX** | Funciona (intro y carrera en Big Forest) |
  | RetroArch, núcleo **PicoDrive** | Funciona (intro y carrera en Big Forest) |
  | MAME 0.289 | Funciona (los tres circuitos, Free Run y 2 jugadores) |

  En móviles y consolas portátiles no está probado.
- **Consola real**: funciona en una **Mega Drive con Mega EverDrive Pro** y en **MiSTer**, comprobado por espectadores. Hace falta un
  cartucho flash que admita el SVP.
- **Controles**: los del juego original. Con el mando de 6 botones, **X, Y y Z** cambian la cámara.
- Al arrancar, el logo del canal sale con «HACK v0.9993». Si lo ves, el parche está bien puesto.

## Si no te funciona

**Pantalla negra o imagen rota** casi siempre es la ROM de partida: el programa de parches no avisa si no es la buena.

1. **Mira el CRC32 de tu ROM antes de parchear**: tiene que ser `7E1A324A`.
   [Rom Patcher JS](https://www.marcrobledo.com/RomPatcher.js/) te lo enseña al cargarla.
2. **Que sea la USA.** Con la europea o la japonesa no funciona.
3. **Que esté en `.md`, `.bin` o `.gen`, no en `.smd`.** El `.smd` guarda los datos en otro orden: el parche se aplica sin
   error y el juego se queda en negro.
4. **Parte de una ROM sin tocar**, sin otros parches. Después de aplicar este, el CRC32 tiene que ser `4897A130`.
5. **Prueba el Virtua Racing original en el mismo emulador.** Si tampoco va, ese emulador no admite el chip SVP.

Si los dos CRC32 coinciden y sigue sin ir, cuéntalo en [Telegram](https://t.me/ludoanalisiscrucial/3), en un *issue* o en los comentarios del vídeo: qué emulador y qué
aparato usas, y qué sale en pantalla.

## Lo que hay que saber

- **En consola real está probada en dos aparatos**, una Mega Drive con Mega EverDrive Pro y un MiSTer. Si la juegas en otro, **cuéntame qué tal**.
- **Todavía no es la 1.0.** Falta jugar más esta versión en consola, sobre todo carreras completas a 2 jugadores.
- **2 jugadores** va como mucho a 15 imágenes por segundo, porque el chip dibuja dos carreras a la vez. La vista de cabina es la del original.
- **Sigue siendo una imagen de 256 de ancho y con franjas negras**: es el rato que necesita la consola para copiar la imagen
  del chip a la pantalla.

¿Has encontrado un fallo? Cuéntalo en [Telegram](https://t.me/ludoanalisiscrucial/3), en un *issue* o en los comentarios del vídeo, con el circuito, la cámara y el
tiempo de vuelta que marcaba la pantalla.

## Cómo está hecho

Aquí está también **el código del parche**, para quien quiera curiosear, aprender o mejorarlo:

| Carpeta o archivo | Qué hay |
|---|---|
| [`fuente/`](fuente/LEEME.md) | El código del parche y cómo construirlo. Sale idéntico el `.ips` publicado; la v0.9 está en la etiqueta [`v0.9`](../../tree/v0.9) |
| [`parchear.py`](parchear.py) | El programa para aplicar el parche |

No partimos de ninguna decompilación: el juego se ha estudiado desensamblando la ROM original. Ni ese desensamblado ni ningún
dato sacado de la ROM están aquí.

**Herramientas y proyectos de otros que nos han servido** (no van incluidos, cada uno tiene su licencia):

| Proyecto | Para qué |
|---|---|
| [SGDK](https://github.com/Stephane-D/SGDK), de Stephane Dallongeville | Su ensamblador y su desensamblador de 68000 |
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
- Licencia del código (`fuente/` y `parchear.py`): **MIT** (archivo [`LICENSE`](LICENSE)). No cubre el juego, que es de
  SEGA, ni el logo del canal, ni la tipografía.
- Tipografía del logo: **Bangers**, de Vernon Adams (SIL Open Font License).
- La chispa fue **Super Virtua Racing**, el port para Super Nintendo de
  [Retro Lab Conversion](https://www.youtube.com/watch?v=vy7iIT-QkQI), y vuestros comentarios pidiendo la
  revancha.

---

## English

**Virtua Racing Remastered v0.9993** is a patch for the Mega Drive / Genesis version of Virtua Racing (the one with the SVP
chip). Same cartridge, same chip, but smoother, with a longer draw distance, more detailed cars and a clean screen.

### 🆕 v0.9993: 2 players, gears and far fewer glitches

**[Download `Virtua_Racing_Remastered_v0.9993.ips`](Virtua_Racing_Remastered_v0.9993.ips)** · the same file for emulators and real hardware. Replaces earlier versions.

All of this comes from the glitches found by the viewers who test it on a real Mega Drive and on MiSTer. ❤️ Since v0.993:

- **Remastered 2-player mode**: new cars, and each player has a HUD in their own black bar (player 1 on top, player 2 at the bottom).
- **Manual gearbox**: the gear is now shown in large digits above the speed.
- **Slightly smoother** in busy spots.
- **No more polygons poking through others** when you turn, for example in the Bay Bridge tunnel.
- **Voices and sound effects are no longer cut off**, as happened with the "game over" voice.
- **Remaining flicker removed**: RPM lettering, the top line of the intro and unpausing in 2-player mode.
- **The Acropolis pits** look right from any angle.
- **Data screen** in 2-player mode too: hold **START for 3 seconds** during a race. You have to press RESET to leave it, so you lose the race.

A viewer has already tested this version on **MiSTer**, and it runs well. Earlier versions are confirmed on a **Mega Drive with a Mega EverDrive Pro**;
this one has not been tested there yet.

**Measured on real hardware**, with earlier builds: one player in Big Forest (v0.992), **18.5 fps** on average (worst 5 seconds: 16.0) on the Mega Drive and
**20.0 fps** (worst: 20.0) on MiSTer; two players (v0.9991, capped at 15), **14.9 fps** on MiSTer.

**If you try it, please tell us** in the [English topic on Telegram](https://t.me/ludoanalisiscrucial/15), in an issue or in the video comments: your
device and how it runs. A photo of the data screen helps a lot.

### About the patch

- **Frame rate**: about 15 fps → **up to 20 fps**, dropping slightly in the busiest spots.
- **Draw distance**: 8 track sections → **12** in Big Forest, **11** in the other two.
- **Cars**: yours goes from 104 to **140** polygons, and the two nearest rivals from 51 to **138**.
- **HUD** moved into the black bars, redesigned cockpit view, two layers of moving clouds and a new intro.
- Physics, tracks and rivals are SEGA's own: the same inputs give the same race.

**You need** your own copy of **Virtua Racing (USA)**, 2,097,152 bytes, CRC32 `7E1A324A`. The European and Japanese versions
will not work. There are no ROMs here, and no links to any.

**How to patch**: download `Virtua_Racing_Remastered_v0.9993.ips` and apply it to a copy of your **original** ROM with
[Rom Patcher JS](https://www.marcrobledo.com/RomPatcher.js/) (in your browser), Lunar IPS or Floating IPS, or with the included
`parchear.py` (Python 3), which checks your ROM first. The patched ROM
should have CRC32 `4897A130`.

**Tested** on Windows in BizHawk 2.11.1, RetroArch (**Genesis Plus GX** and **PicoDrive** cores) and MAME 0.289. **Real hardware**: confirmed by viewers on a
Mega Drive with a Mega EverDrive Pro and on MiSTer. Phones and handhelds are untested. 2-player mode runs at up to 15 fps and keeps the original cockpit view.

**Not working?** A black screen or broken graphics almost always means the wrong source ROM, and patchers will not warn you:

1. Check the CRC32 **before** patching: it must be `7E1A324A` (Rom Patcher JS shows it when you load the ROM).
2. It must be the **USA** version, in `.md`, `.bin` or `.gen` format, **not `.smd`**, and with no other patches applied.
3. After patching, the CRC32 must be `4897A130`.
4. Try the original Virtua Racing in the same emulator. If that fails too, the emulator does not support the SVP chip.

If both CRC32 values match and it still fails, open an issue with your emulator, your device and what you see on screen.

**Source code**: the patch source is in [`fuente/`](fuente/LEEME.md) and rebuilds the published `.ips` byte for byte (v0.9: tag `v0.9`; comments in
Spanish). No decompilation was used: the game was
studied by disassembling the original ROM, and neither that disassembly nor any ROM data is included. Third-party tools and
references are linked in the table [above](#cómo-está-hecho).

**License**: our code (`fuente/` and `parchear.py`) is under the [MIT License](LICENSE). It does not cover the game, which
belongs to SEGA, the channel logo or the font.

**Made with AI**: the code was written with **Claude** (Anthropic) and **ChatGPT** (OpenAI). The idea, the decisions and the
hands-on testing are by LudoAnálisis Crucial.

Virtua Racing © SEGA. This is a free fan project, not affiliated with SEGA. You may share the `.ips` file freely and free of
charge, crediting the channel.
