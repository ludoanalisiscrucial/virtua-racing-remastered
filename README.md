<table><tr>
<td><a href="https://www.youtube.com/@ludoanalisiscrucial"><img src="recursos/logo-ludoanalisis-crucial.png" width="64" alt="LudoAnálisis Crucial"></a></td>
<td>Un parche de <b><a href="https://www.youtube.com/@ludoanalisiscrucial">LudoAnálisis Crucial</a></b>, el canal de análisis técnico de videojuegos retro.<br>
🎬 <a href="https://www.youtube.com/@ludoanalisiscrucial">Ver el vídeo: Virtua Racing Remastered</a> · 📺 <a href="https://www.youtube.com/@ludoanalisiscrucial?sub_confirmation=1">Suscríbete al canal</a></td>
</tr></table>

# Virtua Racing Remastered (Mega Drive / Genesis) · v0.9

Un parche para el **Virtua Racing** de Mega Drive, el del chip SVP. El mismo cartucho y el mismo chip, pero con más
fluidez, más distancia de dibujado, coches con más detalle y la pantalla despejada.

![El original y el Remastered, en la misma carrera](capturas/01_cabina.png)

*La misma carrera en las dos versiones: a la izquierda, el original; a la derecha, el Remastered.*

*[English summary below](#english)*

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
   - En Windows: **Lunar IPS** o **Floating IPS (Flips)**. *Apply IPS Patch* → el `.ips` → tu copia de la ROM.
4. Comprueba el resultado, si quieres ir sobre seguro:

| Ya parcheada | |
|---|---|
| CRC32 | `87114415` |
| MD5 | `0c039c29dea11bdbe16ae6acedcca0db` |
| SHA-1 | `abffe5b18dca6833e9574083d6e171c033dbb418` |

Si el CRC32 no coincide, casi seguro que la ROM de partida no era la USA, o que ya estaba parcheada.

## Cómo se juega

- **Emulador**: hecho y probado en **[BizHawk](https://tasvideos.org/BizHawk) 2.11.1**. Tiene que ser un emulador que admita
  el chip SVP.
- **Controles**: los del juego original. Con el mando de 6 botones, **X, Y y Z** cambian la cámara.
- Al arrancar, el logo del canal sale con «HACK v0.9». Si lo ves, el parche está bien puesto.

## Lo que hay que saber

- **No está probado en una Mega Drive de verdad.** Debería funcionar, pero todo está medido en emulador, y en la consola el
  chip podría ir algo más justo. Hace falta un cartucho flash que admita el SVP. Si lo pruebas, **cuéntamelo**.
- **Es una versión 0.9.** Falta comprobar jugando de principio a fin que una carrera completa llega bien a la meta.
- **Free Run y 2 jugadores** conservan el marcador, los coches y la velocidad del original.
- **Sigue siendo una imagen de 256 de ancho y con franjas negras**: es el rato que necesita la consola para copiar la imagen
  del chip a la pantalla.

¿Has encontrado un fallo? Abre un *issue* aquí o escríbelo en los comentarios del vídeo, con el circuito, la cámara y el
tiempo de vuelta que marcaba la pantalla.

## Créditos

- **Virtua Racing** © SEGA. Este parche es un proyecto de aficionado, gratis y sin relación con SEGA.
- Parche: **LudoAnálisis Crucial**, 2026. Puedes compartir el `.ips` libremente y sin cobrar, citando el canal.
- La chispa fue **Super Virtua Racing**, el port para Super Nintendo de
  [Retro Lab Conversion](https://github.com/retrolabconversion/rlc-releases/releases), y vuestros comentarios pidiendo la
  revancha.

---

## English

**Virtua Racing Remastered v0.9** is a patch for the Mega Drive / Genesis version of Virtua Racing (the one with the SVP
chip). Same cartridge, same chip, but smoother, with a longer draw distance, more detailed cars and a clean screen.

- **Frame rate**: about 15 fps → **20 fps** in Big Forest, about 19.5 in Bay Bridge and Acropolis.
- **Draw distance**: 8 track sections → **12** in Big Forest, **11** in the other two.
- **Cars**: yours goes from 104 to **140** polygons, and the two nearest rivals from 51 to **138**.
- **HUD** moved into the black bars, redesigned cockpit view, two layers of moving clouds and a new intro.
- Physics, tracks and rivals are SEGA's own: the same inputs give the same race.

**You need** your own copy of **Virtua Racing (USA)**, 2,097,152 bytes, CRC32 `7E1A324A`. The European and Japanese versions
will not work. There are no ROMs here, and no links to any.

**How to patch**: download `Virtua_Racing_Remastered_v0.9.ips` and apply it to a copy of your ROM with
[Rom Patcher JS](https://www.marcrobledo.com/RomPatcher.js/) (in your browser), Lunar IPS or Floating IPS. The patched ROM
should have CRC32 `87114415`.

**Tested** in BizHawk 2.11.1 only. It has **not** been tested on real hardware, and finishing a full race still has to be
checked by actually playing one. Free Run and 2-player mode keep the original HUD, cars and speed. If you try it on a real
console, please let me know.

Virtua Racing © SEGA. This is a free fan project, not affiliated with SEGA. You may share the `.ips` file freely and free of
charge, crediting the channel.
