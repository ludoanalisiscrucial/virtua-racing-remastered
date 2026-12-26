"""consola.py ROM_ORIGINAL vr_20fps.bin SALIDA.bin: segundo paso, la versión ligera para consola real.

En los emuladores cuesta lo mismo que el SVP lea su programa de la memoria interna (IRAM) que del cartucho; en la consola y en
MiSTer, no. Aquí el trabajo pesado (pintado, proyección, bucle de polígonos y recorrido de casillas) vuelve al programa de SEGA,
que corre en la IRAM, y nuestras mejoras se enganchan a él con saltos cortos. Escribe también el .ips, contra la ROM original."""
import os
import struct
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
from ssp import Prog

if len(sys.argv) != 4: sys.exit(__doc__)
o = open(sys.argv[1], "rb").read(); b = bytearray(open(sys.argv[2], "rb").read())
W = lambda a: o[2 * a] << 8 | o[2 * a + 1]


def deja(a, n): b[2 * a:2 * (a + n)] = o[2 * a:2 * (a + n)]


def pon(p, lim=None):
    for i, w in enumerate(p.fin()): b[2 * (p.org + i):2 * (p.org + i) + 2] = w.to_bytes(2, "big")
    assert lim is None or p.aqui() <= lim, hex(p.aqui())
    return p


# pintado, listas y proyección: los de SEGA
for a in (0x1EB9 + 0x97, 0x1EB9 + 0x21A, 0x19B7 + 0xEA, 0x19B7 + 0x12F): deja(a, 2)
# bucle de polígonos: el de SEGA. Para la pista ($74), tres llamadas a la ROM en vez de los nop de 0038 y de las llamadas a 01C5/01C2
q = Prog(0x7A00)
q.l("elige")
q.o("PMC = #0x803D; PMC = #0x101C; PM4 = -; PM4 = A; PM4 = A; PM4 = A; PMC = #0x8047; PMC = #0x101C; PM4 = -; PM4 = A")   # lo que hacía $1DBE
q.o("PMC = #0x8038; PMC = #0x081C; PM4 = -; cmp ##74; braZ pista")
q.o("PM4 = #0; PM4 = #0; PM4 = #0; PMC = #0x8049; PMC = #0x081C; PM4 = -; PM4 = #0x01C5; PMC = #0x8055; PMC = #0x081C; PM4 = -; PM4 = #0x01C2; ret")
q.l("pista")
q.o("PM4 = #0x4800; PM4 = #caras; PM4 = #0; PMC = #0x8049; PMC = #0x081C; PM4 = -; PM4 = #cuatro; PMC = #0x8055; PMC = #0x081C; PM4 = -; PM4 = #tres; ret")
# las dos caras, menos las marcadas (bit 3 de su byte de marcas, que SEGA no usa ni el SVP mira): tejados de boxes que, vistos desde
# abajo, tapaban la cara de verdad. Las marca el bucle de aqui debajo
q.l("caras"); q.o("A = b11; A &= #0x0040; braZ una; A = aEC; A &= #0x0008; braNZ una; A = aEC; A &= #0xFFBF; aEC = A"); q.l("una"); q.o("ret")
marcadas = 0
for tabla, n in ((0x138000, 128), (0x14C000, 128), (0x164000, 149)):
    for t in range(n):
        p = int.from_bytes(o[tabla + 4 * t:tabla + 4 * t + 4], "big"); caras = int.from_bytes(o[p:p + 2], "big") + 1; p += 2
        for _ in range(caras):
            color, m = o[p], o[p + 1]; k = 3 if m & 16 else 4; y = [int.from_bytes(o[p + 4 + 6 * v:p + 6 + 6 * v], "big") for v in range(k)]
            assert not m & 8
            # todo el gris liso ($88, Beginner) y el tejado blanco tramado de Expert ($28, plano a 297)
            if m & 0x40 and (color == 0x88 or (tabla == 0x164000 and color == 0x28 and set(y) == {297})): b[p + 1] = m | 8; marcadas += 1
            p += 2 + 6 * k
print("tejados marcados:", marcadas)
q.l("cuatro"); q.o("call 0x01C5; A = aEF; A &= -; callNZ 0x9EA0; ret")
q.l("tres"); q.o("call 0x01C2; A = aEF; A &= -; callNZ 0x9F00; ret")
pon(q, 0x7B80)
g = Prog(0x1DBE); g.o("bra %d" % q.e["elige"]); pon(g)
# el suelo, desde la ROM (una vez por imagen); el recorrido de casillas, el de SEGA
c = Prog(0x7E00)
c.o("PMC = #0x837C; PMC = #0x081C; PM4 = -; PM4 = #%d; PM4 = #%d; bra 0x037C" % (W(0x446A // 2), W(0x446A // 2 + 1))); pon(c, 0x7E40)   # quita el salto de la IRAM: la siguiente vuelta ya no pasa por aquí
k = sum(b[i] << 8 | b[i + 1] for i in range(512, len(b), 2)) & 0xFFFF; b[0x18E:0x190] = k.to_bytes(2, "big")
open(sys.argv[3], "wb").write(b)
ips, i = bytearray(b"PATCH"), 0
while i < len(b):
    if b[i] == o[i]: i += 1; continue
    j = i
    while j < len(b) and j - i < 0xFFFF and (b[j] != o[j] or (j + 1 < len(b) and b[j + 1] != o[j + 1])): j += 1
    if i == 0x454F46: i -= 1                    # esa dirección se leería como «EOF», el final del parche
    ips += struct.pack(">I", i)[1:] + struct.pack(">H", j - i) + b[i:j]; i = j
open(os.path.splitext(sys.argv[3])[0] + ".ips", "wb").write(ips + b"EOF")
print("parche:", len(ips) + 3, "bytes")
