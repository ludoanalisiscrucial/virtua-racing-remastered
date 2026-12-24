"""bolos.py [salida.s]: la escena de la pantalla de SEGA en la que el coche derriba las letras como bolos.

Escribe bolos.s (lo incluye veinte.s): por imagen (15 por segundo), 11 objetos de 7 palabras: visible, x, y, z y ángulos x, y, z
(4096 = una vuelta). Los objetos 0-7 son las piezas de las letras (dos por letra, que se mueven juntas), el 8 es el coche, el 9 la
carretera y el 10 las sombras de las letras (coches.py). También los cinco pasos de paleta del destello a la escena.
El mundo: suelo en y = 0, letras en z = 0, el coche viene de z > 0. La cámara mira hacia abajo CABECEO grados.
VR gira M = Rz(-z)·Rx(-x)·Ry(-y); el alcance de la pantalla es |x| <= 2z, |y| <= 1,5z."""
import math
import os
import sys

import numpy as np

from coches import ESCALA

CAMARA, CABECEO = (0, 700, -740), 15            # dónde está la cámara y grados que mira hacia abajo
ESPERA, VEL, N = 20, 640, 37                    # imágenes hasta el golpe; lo que corre el coche por imagen; duración
X = (-588, -196, 196, 588)
ALTO = 253                                      # media altura de las letras
MORRO = 1110 * ESCALA
PALETA = (0, 0xE80, 0, 0x222, 0x444, 0x666, 0x888, 0xAAA, 0xCCC, 0xEEE, 0x22E, 0x008, 0x0CE, 0, 0, 0)
# golpe de cada letra: imágenes de retraso, velocidad x, y, z y giros por imagen (x, y, z). La E vuela hacia la cámara
GOLPE = ((1, -66, 70, -14, (150, 230, 260)), (0, 13, 84, -36, (-250, 40, 60)),
         (0, 46, 104, 40, (330, -140, -240)), (1, 74, 74, 6, (-170, -300, -330)))
GRAVEDAD = 8


def eje(e, g):
    c, s = math.cos(g), math.sin(g)
    return np.array({"x": [[1, 0, 0], [0, c, -s], [0, s, c]], "y": [[c, 0, s], [0, 1, 0], [-s, 0, c]], "z": [[c, -s, 0], [s, c, 0], [0, 0, 1]]}[e])


def giro(x, y, z):
    k = -2 * math.pi / 4096
    return eje("z", z * k) @ eje("x", x * k) @ eje("y", y * k)


VISTA = eje("x", math.radians(-CABECEO))        # del mundo a la cámara


def ve(vis, p, ang):
    """el objeto visto desde la cámara: sitio y ángulos de VR"""
    q = VISTA @ (np.array(p, float) - CAMARA); M = VISTA @ giro(*ang)
    x = -math.asin(max(-1, min(1, M[2, 1]))); y = -math.atan2(-M[2, 0], M[2, 2]); z = -math.atan2(-M[0, 1], M[1, 1])
    a = [round(v * 4096 / 2 / math.pi) & 4095 for v in (x, y, z)]
    assert abs(giro(*a) - M).max() < .02, (ang, a)
    return [int(vis and q[2] > 40)] + [int(round(v)) for v in q] + a


def coche(k):
    """recto y a toda velocidad, entrando desde un lado y enderezándose; el golpe lo levanta un punto"""
    d = (ESPERA - k) * VEL + 130; f = min(1, max(0, d) / 9000)
    return ve(d + MORRO > -5000, (700 * f * f, 14 if k == ESPERA + 1 else 0, d + MORRO), (0, 2048 + 100 * f, 0))


def letra(i, k):
    ret, vx, vy, vz, w = GOLPE[i]
    t = k - ESPERA - ret
    if t <= 0: return ve(1, (X[i], ALTO, 0), (0, 0, 0))
    y = ALTO + vy * t - GRAVEDAD * t * t / 2; s = 130; f = 1
    if y < s:                                   # bota en el suelo y pierde fuerza
        r = math.sqrt(vy * vy + 2 * GRAVEDAD * (ALTO - s)); t1 = (vy + r) / GRAVEDAD; u = t - t1
        y = max(s, s + r * .45 * u - GRAVEDAD * u * u / 2); f = (t1 + u * .6) / t
    return ve(1, (X[i] + vx * t * f, y, vz * t * f), tuple(a * t * f for a in w))


def cuadros():
    for k in range(N):
        yield [q for i in range(4) for q in [letra(i, k)] * 2] + [coche(k), ve(1, (0, 0, 0), (0, 0, 0)), ve(k <= ESPERA, (0, 0, 0), (0, 0, 0))]


def pasos():
    """del blanco a la paleta de la escena"""
    for p in range(1, 6):
        f = [0xE - ((0xE - (c >> d & 15)) * p + 2) // 5 & 0xE for c in PALETA for d in (8, 4, 0)]
        yield [f[i] << 8 | f[i + 1] << 4 | f[i + 2] for i in range(0, 48, 3)]


def main(sal):
    t = ["| Lo escribe bolos.py (no tocar a mano): el coche y las letras de la pantalla de SEGA.",
         "        .equ BOLOS_N, %d" % N, "        .equ BOLOS_GOLPE, %d" % ESPERA, '        .section .p130300,"ax"', "bolos_pal:"]
    t += ["        .word   " + ", ".join("0x%03X" % c for c in p) for p in pasos()] + ["bolos_rec:"]
    for q in cuadros(): t += ["        .word   " + ", ".join(map(str, o)) for o in q]
    t.append('        .section .nuevo,"ax"')
    with open(sal, "w", encoding="utf-8", newline="\n") as f: f.write("\n".join(t) + "\n")


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "bolos.s"))
