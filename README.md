<table><tr>
<td><a href="https://www.youtube.com/@ludoanalisiscrucial"><img src="recursos/logo-ludoanalisis-crucial.png" width="64" alt="LudoAnálisis Crucial"></a></td>
<td>Un parche de <b><a href="https://www.youtube.com/@ludoanalisiscrucial">LudoAnálisis Crucial</a></b>, el canal de análisis técnico de videojuegos retro.<br>
🎬 <a href="https://youtu.be/Pp9xHAihj94">Ver el vídeo: Virtua Racing REMASTERED, el ContraAtaque de Mega Drive</a> · 📺 <a href="https://www.youtube.com/@ludoanalisiscrucial?sub_confirmation=1">Suscríbete al canal</a></td>
</tr></table>

# Virtua Racing Remastered (Mega Drive / Genesis) · v0.9

Un parche para el **Virtua Racing** de Mega Drive, el del chip SVP. El mismo cartucho y el mismo chip, pero con más
fluidez, más distancia de dibujado, coches con más detalle y la pantalla despejada.

![El original y el Remastered, en la misma carrera](capturas/01_cabina.png)

*La misma carrera en las dos versiones: a la izquierda, el original; a la derecha, el Remastered.*

*[English summary below](#english)*

---

## 🔧 v0.95 DE PRUEBA: se buscan probadores con consola real

**La v0.9 no funciona bien en consola real.** Varios lo habéis contado: solo iba Free Run. Teníais razón, y gracias por avisar.
Esta versión es un intento de arreglarlo, y **todavía no sabemos si lo consigue**: aquí no hay ninguna consola con la que probarla.

| Dónde juegas | Parche de prueba | CRC32 de la ROM ya parcheada |
|---|---|---|
| **Consola real o MiSTer** | [`Virtua_Racing_Remastered_v0.95_consola.ips`](prueba/Virtua_Racing_Remastered_v0.95_consola.ips) | `E13F36A6` |
| **Emulador** | [`Virtua_Racing_Remastered_v0.95_emulador.ips`](prueba/Virtua_Racing_Remastered_v0.95_emulador.ips) | `F1A9F401` |

Se aplican a la ROM **USA original** (CRC32 `7E1A324A`), **no a la que ya tenías parcheada** con la v0.9. Al arrancar, el logo
dice «HACK v0.95».

**Qué trae**

- **Free Run remasterizado**: a 20 imágenes por segundo, con el marcador en las franjas, el coche detallado, las nubes, el mapa
  arriba y más distancia de dibujado. Antes era el del original.
- **Arreglados los cuatro brazos de la cabina**: se dibujaban a la vez las manos del original y las nuevas.
- **El de consola le pide mucho menos al chip SVP**: en el circuito simulado de MiSTer, cada imagen de carrera tarda de 2 a 3
  veces menos que con la v0.9. En las escenas más cargadas de Big Forest aún puede bajar de 20.

**Si lo pruebas en consola, dime** (en un *issue* o en los comentarios del vídeo):

1. **Qué aparato usas**: MiSTer, Mega EverDrive Pro, MegaSD, un cartucho de Virtua Racing modificado…
2. **La intro**: ¿se ve el coche tirando las letras de SEGA y después el logo del canal?
3. **Free Run**: ¿arranca?, ¿va fluido?, ¿sale el marcador en las franjas de arriba y abajo?
4. **La carrera normal en Beginner**: ¿arranca? Si no, ¿pantalla negra, imagen congelada o vuelve al menú?

Que Free Run funcione y la carrera no, o que fallen los dos, ya es una pista buenísima. Un vídeo del móvil ayuda muchísimo.

![Free Run: el original y la v0.95](capturas/03_free_run.png)

*Free Run en el mismo punto: a la izquierda, el original; a la derecha, la v0.95.*

---

## Qué cambia

| | Original | Remastered |
|---|---|---|
| **Imágenes por segundo en carrera** | unas 15 | **20** en Big Forest, unas 19,5 en Bay Bridge y Acropolis |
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

1. Descarga **[`Virtua_Racing_Remastered_v0.9.ips`](Virtua_Racing_Remastered_v0.9.ips)** (botón «Download raw file»), o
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
| CRC32 | `87114415` |
| MD5 | `0c039c29dea11bdbe16ae6acedcca0db` |
| SHA-1 | `abffe5b18dca6833e9574083d6e171c033dbb418` |

Si el CRC32 no coincide, casi seguro que la ROM de partida no era la USA, o que ya estaba parcheada.

## Cómo se juega

- **Emulador**: tiene que admitir el chip SVP. Probado en PC (Windows) con estos:

  | Emulador | Resultado |
  |---|---|
  | [BizHawk](https://tasvideos.org/BizHawk) 2.11.1 | Funciona (es donde está hecho y más probado) |
  | RetroArch, núcleo **Genesis Plus GX** | Funciona (intro y carrera en Big Forest) |
  | RetroArch, núcleo **PicoDrive** | Funciona (intro y carrera en Big Forest) |
  | MAME 0.289 | Arranca y entra en carrera |

  En móviles y consolas portátiles no está probado. **En consola real, la v0.9 falla**: hay una
  [versión de prueba](#-v095-de-prueba-se-buscan-probadores-con-consola-real).
- **Controles**: los del juego original. Con el mando de 6 botones, **X, Y y Z** cambian la cámara.
- Al arrancar, el logo del canal sale con «HACK v0.9». Si lo ves, el parche está bien puesto.

## Si no te funciona

**Pantalla negra o imagen rota** casi siempre es la ROM de partida: el programa de parches no avisa si no es la buena.

1. **Mira el CRC32 de tu ROM antes de parchear**: tiene que ser `7E1A324A`.
   [Rom Patcher JS](https://www.marcrobledo.com/RomPatcher.js/) te lo enseña al cargarla.
2. **Que sea la USA.** Con la europea o la japonesa no funciona.
3. **Que esté en `.md`, `.bin` o `.gen`, no en `.smd`.** El `.smd` guarda los datos en otro orden: el parche se aplica sin
   error y el juego se queda en negro.
4. **Parte de una ROM sin tocar**, sin otros parches. Después de aplicar este, el CRC32 tiene que ser `87114415`.
5. **Prueba el Virtua Racing original en el mismo emulador.** Si tampoco va, ese emulador no admite el chip SVP.

Si los dos CRC32 coinciden y sigue sin ir, abre un *issue* o escríbelo en los comentarios del vídeo: qué emulador y qué
aparato usas, y qué sale en pantalla.

## Lo que hay que saber

- **En una Mega Drive de verdad, la v0.9 no va bien.** Está hecha y medida en emulador, y nos habéis contado que en consola la
  carrera no funciona. Prueba la
  [v0.95 de prueba](#-v095-de-prueba-se-buscan-probadores-con-consola-real) y **cuéntame qué tal**.
- **Es una versión 0.9.** Falta comprobar jugando de principio a fin que una carrera completa llega bien a la meta.
- **Free Run y 2 jugadores** conservan el marcador, los coches y la velocidad del original. En la v0.95 de prueba, Free Run ya
  está remasterizado; 2 jugadores, no.
- **En la vista de cabina, al girar, pueden verse cuatro brazos.** Arreglado en la v0.95 de prueba.
- **Sigue siendo una imagen de 256 de ancho y con franjas negras**: es el rato que necesita la consola para copiar la imagen
  del chip a la pantalla.

¿Has encontrado un fallo? Abre un *issue* aquí o escríbelo en los comentarios del vídeo, con el circuito, la cámara y el
tiempo de vuelta que marcaba la pantalla.

## Cómo está hecho

Aquí está también **el código del parche**, para quien quiera curiosear, aprender o mejorarlo:

| Carpeta o archivo | Qué hay |
|---|---|
| [`fuente/`](fuente/LEEME.md) | El código del parche y cómo construirlo. Salen idénticos los dos `.ips` de la v0.95; el de la v0.9 está en la etiqueta [`v0.9`](../../tree/v0.9) |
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

**Virtua Racing Remastered v0.9** is a patch for the Mega Drive / Genesis version of Virtua Racing (the one with the SVP
chip). Same cartridge, same chip, but smoother, with a longer draw distance, more detailed cars and a clean screen.

### 🔧 v0.95 TEST BUILD: real-hardware testers wanted

**v0.9 does not work properly on real hardware**: several of you reported that only Free Run works. This build is an attempt to
fix that, and **we do not know yet whether it does**: we have no console here to try it on.

| You play on | Test patch | CRC32 after patching |
|---|---|---|
| **Real console or MiSTer** | [`Virtua_Racing_Remastered_v0.95_consola.ips`](prueba/Virtua_Racing_Remastered_v0.95_consola.ips) | `E13F36A6` |
| **Emulator** | [`Virtua_Racing_Remastered_v0.95_emulador.ips`](prueba/Virtua_Racing_Remastered_v0.95_emulador.ips) | `F1A9F401` |

Apply it to the **original USA ROM** (CRC32 `7E1A324A`), **not** to one already patched with v0.9. The boot logo reads "HACK v0.95".

- **Free Run is now remastered**: 20 fps, HUD in the black bars, detailed car, clouds, map on top and longer draw distance.
- **The four-armed driver is fixed**: in cockpit view the original hands were drawn along with the new ones.
- **The console patch asks much less of the SVP chip**: in a simulation of the MiSTer circuit, each race frame takes 2 to 3 times
  less than in v0.9. The busiest Big Forest scenes may still drop below 20 fps.

**Please tell us** (open an issue or comment on the video): your device; whether the intro shows the car knocking down the SEGA
letters; whether **Free Run** starts, runs smoothly and shows the new HUD; and whether a **normal race in Beginner** starts and, if
not, whether you get a black screen, a frozen picture or the menu again. A phone video helps a lot.

### About the patch

- **Frame rate**: about 15 fps → **20 fps** in Big Forest, about 19.5 in Bay Bridge and Acropolis.
- **Draw distance**: 8 track sections → **12** in Big Forest, **11** in the other two.
- **Cars**: yours goes from 104 to **140** polygons, and the two nearest rivals from 51 to **138**.
- **HUD** moved into the black bars, redesigned cockpit view, two layers of moving clouds and a new intro.
- Physics, tracks and rivals are SEGA's own: the same inputs give the same race.

**You need** your own copy of **Virtua Racing (USA)**, 2,097,152 bytes, CRC32 `7E1A324A`. The European and Japanese versions
will not work. There are no ROMs here, and no links to any.

**How to patch**: download `Virtua_Racing_Remastered_v0.9.ips` and apply it to a copy of your ROM with
[Rom Patcher JS](https://www.marcrobledo.com/RomPatcher.js/) (in your browser), Lunar IPS or Floating IPS, or with the included
`parchear.py` (Python 3), which checks your ROM first. The patched ROM
should have CRC32 `87114415`.

**Tested** on Windows in BizHawk 2.11.1, RetroArch (**Genesis Plus GX** and **PicoDrive** cores) and MAME 0.289. Phones and
handhelds are untested. **On real hardware v0.9 is reported not to work**: try the test build above. Finishing a full race still
has to be checked by actually playing one. In v0.9, Free Run and 2-player mode keep the original HUD, cars and speed.

**Not working?** A black screen or broken graphics almost always means the wrong source ROM, and patchers will not warn you:

1. Check the CRC32 **before** patching: it must be `7E1A324A` (Rom Patcher JS shows it when you load the ROM).
2. It must be the **USA** version, in `.md`, `.bin` or `.gen` format, **not `.smd`**, and with no other patches applied.
3. After patching, the CRC32 must be `87114415`.
4. Try the original Virtua Racing in the same emulator. If that fails too, the emulator does not support the SVP chip.

If both CRC32 values match and it still fails, open an issue with your emulator, your device and what you see on screen.

**Source code**: the patch source is in [`fuente/`](fuente/LEEME.md) and rebuilds both v0.95 `.ips` files byte for byte (v0.9: tag `v0.9`); the
profiling tools, including an SVP simulator, are in `medir/` (comments in Spanish). No decompilation was used: the game was
studied by disassembling the original ROM, and neither that disassembly nor any ROM data is included. Third-party tools and
references are linked in the table [above](#cómo-está-hecho).

**License**: our code (`fuente/`, `medir/` and `parchear.py`) is under the [MIT License](LICENSE). It does not cover the game, which
belongs to SEGA, the channel logo or the font.

**Made with AI**: the code was written with **Claude** (Anthropic) and **ChatGPT** (OpenAI). The idea, the decisions and the
hands-on testing are by LudoAnálisis Crucial.

Virtua Racing © SEGA. This is a free fan project, not affiliated with SEGA. You may share the `.ips` file freely and free of
charge, crediting the channel.
