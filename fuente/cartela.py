"""cartela.py [vista.png]: escribe cartela.s, el rótulo REMASTERED de la cartela de la intro.

La cartela de VR es un dibujo de 256x192 a 4 bits en la ROM: la mitad de abajo empieza en $FCC40 (128 bytes por fila) y
bajo el logotipo le sobran 57 filas de azul liso. Aquí solo se reescriben esas filas, así que baja, sube y se funde con
ella sin gastar nada. Colores de la paleta: 1 negro, 2 blanco, 3 granate, 4 azul, 5 amarillo."""
import os
import sys
from PIL import Image, ImageDraw, ImageFont

BASE, F0, ALTO = 0xFCC40, 50, 30                    # primera fila que se toca y cuántas
FUENTE = r"C:\\Windows\\Fonts\\ariblk.ttf"


def dibujo():
    f = ImageFont.truetype(FUENTE, 27); txt = "REMASTERED"; k = 8
    F = ImageFont.truetype(FUENTE, 27 * k)
    x0, y0, x1, y1 = F.getbbox(txt)
    g = Image.new("L", (x1 - x0, y1 - y0)); ImageDraw.Draw(g).text((-x0, -y0), txt, 255, F)
    w, h = 204, 20                                  # ancho y alto en pantalla, antes de inclinar
    g = g.resize((w * k, h * k))
    inc = 6                                         # cursiva
    s = Image.new("L", ((w + inc) * k, h * k))
    for y in range(h * k): s.paste(g.crop((0, y, w * k, y + 1)), (int(inc * k * (1 - y / (h * k))), y))
    m = s.resize((w + inc, h), Image.BOX).point(lambda v: 255 if v > 118 else 0).load()
    p = [[4] * 256 for _ in range(ALTO)]
    X, Y = (256 - w - inc) // 2 + 2, 4
    for d, c in ((2, 1), (1, 1), (0, 5)):           # sombra y letra
        for y in range(h):
            for x in range(w + inc):
                if m[x, y]: p[Y + y + d][X + x + d] = c if d or y < h * .55 else 5
    return p


def main():
    p = dibujo()
    aqui = os.path.dirname(os.path.abspath(__file__))
    t = ["| Lo escribe cartela.py (no tocar a mano)", '        .section .p%06x,"ax"' % (BASE + F0 * 128)]
    for f in p:
        b = [f[i] << 12 | f[i + 1] << 8 | f[i + 2] << 4 | f[i + 3] for i in range(0, 256, 4)]
        t.append("        .word   " + ",".join("0x%04X" % x for x in b))
    open(os.path.join(aqui, "cartela.s"), "w", encoding="utf-8", newline="\n").write("\n".join(t) + "\n")
    if len(sys.argv) > 1:
        P = [(0, 0, 0), (20, 20, 20), (238, 238, 238), (136, 0, 0), (0, 0, 170), (204, 204, 0)]
        i = Image.new("RGB", (256, ALTO)); i.putdata([P[c] for f in p for c in f]); i.resize((1024, ALTO * 4), 0).save(sys.argv[1])


if __name__ == "__main__":
    main()
