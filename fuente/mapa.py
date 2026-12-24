"""mapa.py ROM [salida.s]: el mapa de la carrera, fijo, en un solo dibujo con sus rivales (lo lanza construir.py).

En VR el mapa son 9 sprites y cada rival otro: 25, y en una línea caben 16, así que se comían las nubes o el propio mapa. Ahora
`mapa_spr` (veinte.s) pinta los rivales sobre el dibujo en la RAM y todo son 4 sprites. Aquí se saca de la ROM el dibujo de cada
circuito en su orientación fija (y en espejo) y los puntos de los rivales, ya desplazados de 0 a 7 puntos.
El dibujo de Medium trae restos de las curvas del final, rayas sueltas y trazos dobles: `limpia` los borra."""
import os
import sys

import numpy as np

FIJA = (52, 52, 46)                     # orientación (de 72) por circuito: tumbadas, que ocupan menos alto
ESQUINA = (8, 24)                       # x, y de la pantalla donde cae la esquina del dibujo
LIENZO = ((8, 5), (8, 5), (7, 8))       # teselas
MARGEN = (((3, 2), (3, 2), (4, 2)), ((5, 2), (7, 2), (4, 2)))   # del dibujo dentro del lienzo, para que quepan los puntos; y en espejo
ORIGEN = (310, 243)           # orientación, y la x, y (de sprite) del primer punto de la rejilla de BORRAR
# fila: columnas que se borran (primera, última)
BORRAR = {0: [(0, 56)], 1: [(0, 56)], 2: [(0, 56)], 3: [(0, 56)], 4: [(39, 56)], 5: [(43, 56)], 22: [(43, 49)], 23: [(43, 50)],
          24: [(43, 51), (54, 56)], 25: [(35, 51)], 26: [(35, 50)], 27: [(30, 50)], 28: [(28, 33), (43, 49)],
          29: [(36, 38), (43, 49)], 30: [(35, 36)], 31: [(35, 36)], 32: [(35, 38)]}


def limpia(rom):
    def u(a, n=2): return int.from_bytes(rom[a:a + n], "big")
    tabla, d = u(0x2C1B0, 4), FIJA[1] % 36  # 36 dibujos: la otra media vuelta es el mismo del revés
    o1, o2 = u(tabla + 2 * d), u(tabla + 2 * d + 2)
    base, p, borrados = u(0x2C1BC, 4) + 8 * o1, u(0x1CA120 + 4 * FIJA[1], 4), 0
    for i in range(9):
        y, tam, t, x = (u(p + 8 * i + 2 * k) for k in range(4))
        if not 0 < y < 0x8000: continue
        w, h, t0 = (tam >> 10 & 3) + 1, (tam >> 8 & 3) + 1, (t & 0x7FF) - 0x7A8
        for fila in range(8 * h):
            for col in range(8 * w):
                f, c = y + fila - ORIGEN[1], x + col - ORIGEN[0]
                if not any(a <= c <= b for a, b in BORRAR.get(f, ())): continue
                cc, ff = 8 * w - 1 - col if t & 0x800 else col, 8 * h - 1 - fila if t & 0x1000 else fila
                q = t0 + h * (cc // 8) + ff // 8
                if q >= o2 - o1: continue
                dire, bit = base + 8 * q + ff % 8, 0x80 >> cc % 8
                if rom[dire] & bit: rom[dire] &= ~bit; borrados += 1
    assert borrados > 50, "el mapa de Medium no es el esperado"
    return borrados


def dibujo(rom, c, espejo):
    """512x512, en coordenadas de sprite, con el jugador en su sitio de VR."""
    def u(a, n=2): return int.from_bytes(rom[a:a + n], "big")
    k, tabla = FIJA[c], u(0x2C1AC + 4 * c, 4)
    o1, o2 = u(tabla + 2 * (k % 36)), u(tabla + 2 * (k % 36) + 2)
    base = u(0x2C1B8 + 4 * c, 4) + 8 * o1
    bits = np.unpackbits(np.frombuffer(bytes(rom[base:base + 8 * (o2 - o1)]), np.uint8)).reshape(-1, 8, 8)
    p, im = u(0x1CA000 + 0x120 * (c + 3 * espejo) + 4 * k, 4), np.zeros((512, 512), np.uint8)
    for i in range(9):
        y, tam, t, x = (u(p + 8 * i + 2 * j) for j in range(4))
        if not 0 < y < 0x8000: continue
        w, h, t0 = (tam >> 10 & 3) + 1, (tam >> 8 & 3) + 1, (t & 0x7FF) - 0x7A8
        s = np.zeros((8 * h, 8 * w), np.uint8)
        for q in range(w * h):
            if 0 <= t0 + q < len(bits): s[8 * (q % h):8 * (q % h) + 8, 8 * (q // h):8 * (q // h) + 8] = bits[t0 + q]
        if t & 0x800: s = s[:, ::-1]
        if t & 0x1000: s = s[::-1]
        im[y:y + 8 * h, x:x + 8 * w] |= s
    return im


def bytes_s(b, ancho=32):
    return ["        .byte   " + ", ".join(map(str, b[i:i + ancho])) for i in range(0, len(b), ancho)]


def teselas(im):                        # por columnas, 4 bits por punto; el trazo, color 1 (negro) de la paleta 0
    h, w = im.shape
    return b"".join(bytes(im[y, x + i] << 4 | im[y, x + i + 1] for y in range(h) for i in range(0, 8, 2)) for x in range(0, w, 8))


def main(rom, sal):
    rom = bytearray(open(rom, "rb").read()); limpia(rom)
    t = ["| Lo escribe mapa.py (no tocar a mano): el mapa fijo de la carrera.", '        .section .nuevo,"ax"', "        .even",
         "| orientación; suma para la posición de los sprites de VR (x, y); esquina del lienzo (x, y); ancho y alto de la mitad de abajo,",
         "| en teselas; dibujo; tamaño y enlace de los cuatro sprites; patrón del último", "mapas:"]
    datos = ['        .section .p0e7a00,"ax"']
    for e in range(2):
        for c in range(3):
            (w, h), (mx, my), im = LIENZO[c], MARGEN[e][c], dibujo(rom, c, e)
            y, x = np.nonzero(im); x0, y0 = int(x.min()), int(y.min())
            q = im[y0 - my:y0 - my + 8 * h, x0 - mx:x0 - mx + 8 * w]
            assert q.sum() == im.sum() and x.max() - x0 + mx + 3 < 8 * w and y.max() - y0 + my + 3 <= 8 * h, "el mapa no cabe"
            a, b = w - 5 << 2, h - 5
            t += [f"        .word   {(FIJA[c] * 65536 + 71) // 72}, {128 + ESQUINA[0] - x0}, {128 + ESQUINA[1] - y0}, "
                  f"{128 + ESQUINA[0] - mx}, {128 + ESQUINA[1] - my}, {w}, {h - 4}, 0",
                  f"        .long   mapa_{c}{e}", f"        .word   0x0F00+56, {(a | 3) << 8}+57, {(12 | b) << 8}+58, {(a | b) << 8}, "
                  f"{0x86A7 + 4 * (h - 4)}, 0"]
            datos += [f"mapa_{c}{e}:"] + bytes_s(teselas(q[:32]) + teselas(q[32:]))
    datos.append("puntos:                                 | 4 colores x 8 desplazamientos x 5 filas: máscara y puntos, izquierda y derecha")
    for q in range(4):
        d = rom[0x2C3F0 + 32 * q:0x2C410 + 32 * q]
        for s in range(8):
            for f in range(1, 6):
                v = int.from_bytes(d[4 * f:4 * f + 4], "big") << 32 >> 4 * s
                m = sum(15 << 4 * i for i in range(16) if v >> 4 * i & 15) ^ (1 << 64) - 1
                g = lambda n: f"0x{n:08X}"
                datos.append("        .long   " + ", ".join(map(g, (m >> 32, v >> 32, m & 0xFFFFFFFF, v & 0xFFFFFFFF))))
    with open(sal, "w", encoding="utf-8", newline="\n") as f: f.write("\n".join(t + datos + ['        .section .nuevo,"ax"']) + "\n")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2] if len(sys.argv) > 2 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "mapa.s"))
