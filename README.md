<table><tr>
<td><a href="https://www.youtube.com/@ludoanalisiscrucial"><img src="recursos/logo-ludoanalisis-crucial.png" width="64" alt="LudoAnálisis Crucial"></a></td>
<td>Un parche de <b><a href="https://www.youtube.com/@ludoanalisiscrucial">LudoAnálisis Crucial</a></b>, el canal de análisis técnico de videojuegos retro.<br>
🎬 <a href="https://youtu.be/Pp9xHAihj94">Ver el vídeo: Virtua Racing REMASTERED, el ContraAtaque de Mega Drive</a> · 📺 <a href="https://www.youtube.com/@ludoanalisiscrucial?sub_confirmation=1">Suscríbete al canal</a><br>
💬 <a href="https://t.me/ludoanalisiscrucial">Comunidad en Telegram</a> · <a href="https://t.me/ludoanalisiscrucial/3">tema de Virtua Racing</a></td>
</tr></table>

# Virtua Racing Remastered (Mega Drive / Genesis) · v1.0.0

Un parche para el **Virtua Racing** de Mega Drive, el del chip SVP. El mismo cartucho y el mismo chip, pero con más
fluidez, más distancia de dibujado, coches con más detalle y la pantalla despejada.

![El original y el Remastered, en la misma carrera](capturas/01_cabina.png)

*La misma carrera en las dos versiones: a la izquierda, el original; a la derecha, el Remastered.*

*[English summary below](#english)*

---

## 🏁 v1.0.0: ya está aquí, y en dos versiones

| Descarga | Marcador |
|---|---|
| **[`Virtua_Racing_Remastered_v1.0.0.ips`](Virtua_Racing_Remastered_v1.0.0.ips)** | **El nuevo**, en las franjas negras: la carrera queda despejada. Si dudas, esta |
| **[`Virtua_Racing_Remastered_Classic_HUD_v1.0.0.ips`](Virtua_Racing_Remastered_Classic_HUD_v1.0.0.ips)** | **El clásico**, el de SEGA encima de la carrera, con su cuentavueltas de aguja |

Todo lo demás es igual en las dos: la fluidez, la distancia de dibujado, los coches, las nubes y la intro. Valen para emulador y para consola, y
sustituyen a las anteriores. Elige una: cada una se aplica a la ROM original.

![Los dos marcadores, en la misma carrera](capturas/05_dos_marcadores.png)

*La misma carrera con el marcador nuevo, a la izquierda, y con el clásico, a la derecha.*

**Lo nuevo desde la v0.9993:**

- **El marcador clásico**, porque varios lo echabais de menos. La marcha en manual sale junto a la velocidad, como en el original, y a 2 jugadores
  la pantalla también es la de siempre.
- **Muchos menos puntitos de colores** en el borde de la imagen, en la intro, los menús y la carrera. Puede quedar alguno suelto en los menús, fuera
  de la imagen; el original también los tiene.
- **El marcador nuevo ya no parpadea** a partir de la segunda vuelta.

Hemos llegado aquí gracias a los que la habéis probado en una Mega Drive de verdad y en MiSTer, y nos habéis mandado fotos y vídeos de cada fallo. ❤️

**Qué está probado:** la versión del marcador nuevo es la v0.9995, que ya ha pasado por las consolas de los espectadores, con el número cambiado. **La
del marcador clásico es nueva y solo está probada en emulador**: si la juegas en una consola, cuéntanos qué tal.

### Fluidez en consola real

Medida por el propio parche en partidas de espectadores, con versiones anteriores a esta:

| | Mega Drive + Mega EverDrive Pro | MiSTer |
|---|---|---|
| Un jugador, Big Forest | **19,7** de media; 18,4 en el peor tramo (v0.9993) | **20,0** de media; 20,0 en el peor tramo (v0.992) |
| 2 jugadores (el máximo de este modo es 15) | sin medir | **14,9** de media (v0.9991) |

Son imágenes por segundo; el peor tramo es de 5 segundos. En el emulador, el marcador clásico va igual de fluido que el nuevo.

**¿A cuánto va en la tuya?** Mantén **START 3 segundos** en plena carrera y sale una pantalla de datos. Para salir hay que pulsar RESET, así que se
pierde la carrera. Con el marcador clásico, solo a un jugador.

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
| **Marcador** | encima de la carrera | en las franjas negras de arriba y abajo, o el original: tú eliges |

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

1. Descarga **[`Virtua_Racing_Remastered_v1.0.0.ips`](Virtua_Racing_Remastered_v1.0.0.ips)** o, si prefieres el marcador original,
   **[`Virtua_Racing_Remastered_Classic_HUD_v1.0.0.ips`](Virtua_Racing_Remastered_Classic_HUD_v1.0.0.ips)** (botón «Download raw file»). También puedes bajar
   todo el repositorio con **Code → Download ZIP**.
2. Haz una **copia** de tu ROM y trabaja con la copia.
3. Aplica el parche con cualquier programa de parches IPS:
   - En el navegador, sin instalar nada: **[Rom Patcher JS](https://www.marcrobledo.com/RomPatcher.js/)**. Eliges la ROM,
     eliges el `.ips` y pulsas *Apply patch*.
   - Con Python 3: **[`parchear.py`](parchear.py)**, incluido aquí. Comprueba que tu ROM es la buena antes de aplicar nada y
     guarda el resultado en un archivo nuevo: `python parchear.py "Virtua Racing (USA).md"`. Para el
     marcador clásico, añade `--clasica`.
   - En Windows: **Lunar IPS** o **Floating IPS (Flips)**. *Apply IPS Patch* → el `.ips` → tu copia de la ROM.
4. Comprueba el resultado, si quieres ir sobre seguro:

| Ya parcheada | Marcador nuevo | Marcador clásico |
|---|---|---|
| CRC32 | `46FED6FB` | `29C4512F` |
| MD5 | `83d0827f0c097aa3d48c83aa446b672b` | `d542d208b2657379f6d0df06f4f62fa1` |
| SHA-1 | `d7743545992a9a677fade8f0c2c03d924bc5b849` | `dc707d3c557b9bd13e08cbe10e8daf479566ba01` |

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
- Al arrancar, el logo del canal sale con «HACK v1.0.0» (o «HACK v1.0.0 - CLASSIC HUD»). Si lo ves, el parche está bien puesto.

## Si no te funciona

**Pantalla negra o imagen rota** casi siempre es la ROM de partida: el programa de parches no avisa si no es la buena.

1. **Mira el CRC32 de tu ROM antes de parchear**: tiene que ser `7E1A324A`.
   [Rom Patcher JS](https://www.marcrobledo.com/RomPatcher.js/) te lo enseña al cargarla.
2. **Que sea la USA.** Con la europea o la japonesa no funciona.
3. **Que esté en `.md`, `.bin` o `.gen`, no en `.smd`.** El `.smd` guarda los datos en otro orden: el parche se aplica sin
   error y el juego se queda en negro.
4. **Parte de una ROM sin tocar**, sin otros parches. Después de aplicar este, el CRC32 tiene que ser `46FED6FB`, o `29C4512F` con el marcador
   clásico.
5. **Prueba el Virtua Racing original en el mismo emulador.** Si tampoco va, ese emulador no admite el chip SVP.

Si los dos CRC32 coinciden y sigue sin ir, cuéntalo en [Telegram](https://t.me/ludoanalisiscrucial/3), en un *issue* o en los comentarios del vídeo: qué emulador y qué
aparato usas, y qué sale en pantalla.

## Lo que hay que saber

- **En consola real está probada en dos aparatos**, una Mega Drive con Mega EverDrive Pro y un MiSTer. Si la juegas en otro, **cuéntame qué tal**.
- **El marcador clásico es lo más nuevo** y todavía no lo ha probado nadie en una consola.
- **2 jugadores** es lo menos jugado en consola, sobre todo carreras completas.
- **2 jugadores** va como mucho a 15 imágenes por segundo, porque el chip dibuja dos carreras a la vez. La vista de cabina es la del original.
- **Sigue siendo una imagen de 256 de ancho y con franjas negras**: es el rato que necesita la consola para copiar la imagen
  del chip a la pantalla.

¿Has encontrado un fallo? Cuéntalo en [Telegram](https://t.me/ludoanalisiscrucial/3), en un *issue* o en los comentarios del vídeo, con el circuito, la cámara y el
tiempo de vuelta que marcaba la pantalla.

## Cómo está hecho

Aquí está también **el código del parche**, para quien quiera curiosear, aprender o mejorarlo:

| Carpeta o archivo | Qué hay |
|---|---|
| [`fuente/`](fuente/LEEME.md) | El código del parche y cómo construirlo. Salen idénticos los dos `.ips` publicados; la v0.9 está en la etiqueta [`v0.9`](../../tree/v0.9) |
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

**Virtua Racing Remastered v1.0.0** is a patch for the Mega Drive / Genesis version of Virtua Racing (the one with the SVP
chip). Same cartridge, same chip, but smoother, with a longer draw distance, more detailed cars and a clean screen.

### 🏁 v1.0.0 is here, in two versions

| Download | HUD |
|---|---|
| **[`Virtua_Racing_Remastered_v1.0.0.ips`](Virtua_Racing_Remastered_v1.0.0.ips)** | **New HUD** in the black bars, leaving the race view clear. If in doubt, pick this one |
| **[`Virtua_Racing_Remastered_Classic_HUD_v1.0.0.ips`](Virtua_Racing_Remastered_Classic_HUD_v1.0.0.ips)** | **Classic HUD**: SEGA's original one on top of the race, with its needle tachometer |

Everything else is the same in both: frame rate, draw distance, cars, clouds and intro. Both work on emulators and real hardware and replace earlier
versions. Pick one: each is applied to the original ROM.

**New since v0.9993:**

- **Classic HUD version**, because several of you missed it. In manual, the gear is shown next to the speed, as in the original, and 2-player mode
  keeps the original screen layout.
- **Far fewer coloured dots** around the picture in the intro, menus and races. The odd one may remain outside the picture in the menus; the original
  game has them too.
- **The new HUD no longer flickers** from the second lap on.

We got here thanks to the viewers who tested it on a real Mega Drive and on MiSTer and sent photos and videos of every glitch. ❤️

**What has been tested:** the new-HUD version is v0.9995, already played on viewers' hardware, with a new version number. **The classic-HUD version is
brand new and has only been tested in emulators**: if you play it on real hardware, please tell us how it goes.

**Measured on real hardware**, with earlier builds: one player in Big Forest, **19.7 fps** on average (worst 5 seconds: 18.4) on a Mega Drive with a Mega
EverDrive Pro (v0.9993) and **20.0 fps** (worst: 20.0) on MiSTer (v0.992); two players, capped at 15, **14.9 fps** on MiSTer (v0.9991). Hold **START for 3
seconds** during a race to see your own figures; you have to press RESET to leave that screen, so you lose the race. With the classic HUD, one-player only.

**If you try it, please tell us** on [Telegram](https://t.me/ludoanalisiscrucial/87), in an issue or in the video comments: your
device and how it runs. A photo of the data screen helps a lot.

### About the patch

- **Frame rate**: about 15 fps → **up to 20 fps**, dropping slightly in the busiest spots.
- **Draw distance**: 8 track sections → **12** in Big Forest, **11** in the other two.
- **Cars**: yours goes from 104 to **140** polygons, and the two nearest rivals from 51 to **138**.
- **HUD** moved into the black bars (or the original one, your choice), redesigned cockpit view, two layers of moving clouds and a new intro.
- Physics, tracks and rivals are SEGA's own: the same inputs give the same race.

**You need** your own copy of **Virtua Racing (USA)**, 2,097,152 bytes, CRC32 `7E1A324A`. The European and Japanese versions
will not work. There are no ROMs here, and no links to any.

**How to patch**: download `Virtua_Racing_Remastered_v1.0.0.ips` (or `Virtua_Racing_Remastered_Classic_HUD_v1.0.0.ips`) and apply it to a copy of your **original** ROM with
[Rom Patcher JS](https://www.marcrobledo.com/RomPatcher.js/) (in your browser), Lunar IPS or Floating IPS, or with the included
`parchear.py` (Python 3; add `--clasica` for the classic HUD), which checks your ROM first. The patched ROM
should have CRC32 `46FED6FB` (new HUD) or `29C4512F` (classic HUD).

**Tested** on Windows in BizHawk 2.11.1, RetroArch (**Genesis Plus GX** and **PicoDrive** cores) and MAME 0.289. **Real hardware**: confirmed by viewers on a
Mega Drive with a Mega EverDrive Pro and on MiSTer (new HUD; the classic HUD is untested there). Phones and handhelds are untested. 2-player mode runs at up to 15 fps and keeps the original cockpit view.

**Not working?** A black screen or broken graphics almost always means the wrong source ROM, and patchers will not warn you:

1. Check the CRC32 **before** patching: it must be `7E1A324A` (Rom Patcher JS shows it when you load the ROM).
2. It must be the **USA** version, in `.md`, `.bin` or `.gen` format, **not `.smd`**, and with no other patches applied.
3. After patching, the CRC32 must be `46FED6FB` (new HUD) or `29C4512F` (classic HUD).
4. Try the original Virtua Racing in the same emulator. If that fails too, the emulator does not support the SVP chip.

If both CRC32 values match and it still fails, open an issue with your emulator, your device and what you see on screen.

**Source code**: the patch source is in [`fuente/`](fuente/LEEME.md) and rebuilds both published `.ips` files byte for byte (v0.9: tag `v0.9`; comments in
Spanish). No decompilation was used: the game was
studied by disassembling the original ROM, and neither that disassembly nor any ROM data is included. Third-party tools and
references are linked in the table [above](#cómo-está-hecho).

**License**: our code (`fuente/` and `parchear.py`) is under the [MIT License](LICENSE). It does not cover the game, which
belongs to SEGA, the channel logo or the font.

**Made with AI**: the code was written with **Claude** (Anthropic) and **ChatGPT** (OpenAI). The idea, the decisions and the
hands-on testing are by LudoAnálisis Crucial.

Virtua Racing © SEGA. This is a free fan project, not affiliated with SEGA. You may share the `.ips` file freely and free of
charge, crediting the channel.
