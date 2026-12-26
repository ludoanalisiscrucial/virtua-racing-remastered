"""logo.py [salida.s] [prueba.png]: el logo de LudoAnálisis Crucial para la pantalla que va entre las letras de SEGA y la intro.

Escribe logo.s (lo incluye veinte.s): la pantalla entera, 256x224 puntos, con el logo centrado y debajo el nombre y la VERSION del
hack; 15 colores de la Mega Drive, en teselas de 8x8 sin repetir, y su mapa de 32x28. Se lanza a mano si cambia algo."""
import collections
import os
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFont

AQUI = os.path.dirname(os.path.abspath(__file__))
ORIGEN = os.path.join(AQUI, "..", "recursos", "logo-ludoanalisis-crucial-800.png")
VERSION = "HACK v0.98 OPT"
FUENTE = os.path.join(AQUI, "..", "recursos", "bangers-latin-400-normal.ttf")
LADO, RADIO, ARO = 160, 377, 14                 # radio del aro negro en el original y ancho del filo claro que lo separa del fondo


def main(sal, png=None):
    a = np.asarray(Image.open(ORIGEN).convert("RGB")).astype(float)
    y, x = np.mgrid[0:800, 0:800]; d = np.hypot(x - 398, y - 399)
    a[d > RADIO + ARO] = 0                      # fuera, el fondo negro de la pantalla
    m = 398 - RADIO - ARO
    im = Image.fromarray(a.astype(np.uint8)).crop((m, m + 1, 796 - m, 797 - m)).resize((LADO, LADO), Image.LANCZOS)
    hoja = Image.new("RGB", (256, 224)); hoja.paste(im, (48, 12)); d = ImageDraw.Draw(hoja)
    for texto, alto, y, color in (("VIRTUA RACING REMASTERED", 17, 188, (238, 238, 204)), (VERSION, 15, 207, (238, 238, 204))):
        d.text((128, y), texto, font=ImageFont.truetype(FUENTE, alto), fill=color, anchor="mm")
    p = np.asarray(hoja).astype(float)
    n = np.clip(np.round(p / 255 * 7), 0, 7).astype(int)
    cuenta = collections.Counter(map(tuple, n.reshape(-1, 3))); del cuenta[(0, 0, 0)]
    pal = [(0, 0, 0)]                           # el negro es el fondo; los demás, los que más salen sin parecerse demasiado
    for c, _ in cuenta.most_common():
        if len(pal) < 16 and min(sum(abs(i - j) for i, j in zip(c, q)) for q in pal) >= 2: pal.append(c)
    P = np.array(pal)
    q = ((p[:, :, None, :] / 255 * 7 - P) ** 2).sum(3).argmin(2)
    T, mapa = {}, []
    for f in range(0, 224, 8):
        for c in range(0, 256, 8):
            t = q[f:f + 8, c:c + 8].astype(np.uint8); mapa.append(T.setdefault(t.tobytes(), len(T)))
    t = ["| Lo escribe logo.py (no tocar a mano): logo de LudoAnálisis Crucial, %d teselas." % len(T),
         "        .equ LOGO_T, %d" % len(T), '        .section .p134000,"ax"', "logo_pal:",
         "        .word   " + ", ".join("0x%X%X%X" % (2 * b, 2 * g, 2 * r) for r, g, b in pal + [(0, 0, 0)] * (16 - len(pal))), "logo_teselas:"]
    for k in T:
        v = np.frombuffer(k, np.uint8).reshape(8, 8)
        t.append("        .long   " + ", ".join("0x" + "".join("%X" % c for c in f) for f in v))
    t.append("logo_mapa:")
    t += ["        .word   " + ", ".join(str(v + 1) for v in mapa[i:i + 32]) for i in range(0, 896, 32)]
    t.append('        .section .nuevo,"ax"')
    with open(sal, "w", encoding="utf-8", newline="\n") as f: f.write("\n".join(t) + "\n")
    if png: Image.fromarray((P[q] * 255 // 7).astype(np.uint8)).resize((768, 672), 0).save(png)
    print(len(T), "teselas;", len(pal), "colores")


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else os.path.join(AQUI, "logo.s"), *sys.argv[2:3])
