"""choque.py [salida.s] [prueba.wav]: el sonido de la escena de los bolos, sintetizado: el motor que se acerca, el golpe, los bolos
que caen y la E que da en la cámara.

Escribe choque.s (lo incluye veinte.s; se lanza a mano). Formato de las muestras de VR: 4 bits por punto, primero el alto; cada
valor es un salto (SALTOS) que el Z80 suma al anterior, desde 128, a unos 7350 puntos por segundo. Los saltos se eligen todos a la
vez (Viterbi) para que el error total sea el menor posible."""
import os
import sys
import wave

import numpy as np

HZ, DURA, GOLPE, CAMARA = 7350, 1.98, .91, 1.60     # s: total, choque y la E contra la cámara (bolos.py y `bolos`)
SALTOS = np.array([0, 1, 2, 4, 8, 16, 32, 64, -128, -1, -2, -4, -8, -16, -32, -64])


def banda(x, a, b):
    F = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1 / HZ)
    return np.fft.irfft(F / (1 + (a / np.maximum(f, 1)) ** 6) ** .5 / (1 + (f / b) ** 6) ** .5, len(x))


def sonido():
    n = int(HZ * DURA); t = np.arange(n) / HZ; r = np.random.default_rng(7); y = np.zeros(n)
    # motor: sube de tono y de volumen al acercarse y cae al pasar
    f = 150 + 95 * np.clip(t / GOLPE, 0, 1) ** 2 - 90 * np.clip((t - GOLPE) / .12, 0, 1)
    f *= 1 + .012 * np.sin(2 * np.pi * 27 * t)
    fase = np.cumsum(f) / HZ
    motor = sum(np.sin(2 * np.pi * k * fase + k * k) / k ** .8 for k in range(1, 9)) + .6 * np.sin(np.pi * fase)
    vol = np.where(t < GOLPE, .05 + .5 * (t / GOLPE) ** 2.5, .4 * np.exp(-(t - GOLPE) / .12))
    y += motor / 2.2 * vol * np.clip(t / .04, 0, 1)
    y += banda(r.standard_normal(n), 500, 2500) * .25 * vol

    def desde(t0): return np.clip(t - t0, 0, None), t >= t0

    def bombo(t0, a, f0, f1, cae):
        u, s = desde(t0); return a * s * np.sin(2 * np.pi * (f1 * u + (f0 - f1) * .05 * (1 - np.exp(-u / .05)))) * np.exp(-u / cae)

    def ruido(t0, a, b0, b1, cae):
        u, s = desde(t0); return a * s * banda(r.standard_normal(n), b0, b1) * np.exp(-u / cae)

    def bolo(t0, a, tono):                          # madera hueca: tres modos que se apagan enseguida, y el chasquido
        u, s = desde(t0)
        m = sum(p * np.sin(2 * np.pi * tono * q * u) * np.exp(-u / d) for p, q, d in ((1, 1, .045), (.7, 2.32, .026), (.45, 3.1, .014)))
        return a * s * m + ruido(t0, a * .9, 1200, 3400, .006)

    y += bombo(GOLPE, 1.5, 210, 58, .16) + ruido(GOLPE, 1.5, 250, 3300, .07) + ruido(GOLPE, .5, 700, 3000, .22)
    golpes = [0, .012, .03, .05, .075, .1, .135, .165, .21, .25, .3, .36, .43, .5]
    for i, g in enumerate(golpes): y += bolo(GOLPE + g, .85 * .9 ** i * r.uniform(.75, 1.2), r.uniform(560, 1050))
    y += bombo(CAMARA, 1.3, 170, 50, .13) + ruido(CAMARA, 1.1, 200, 2600, .05) + bolo(CAMARA, .8, 480) + bolo(CAMARA + .09, .4, 720)
    y = np.tanh(1.15 * y) * np.clip((DURA - t) / .08, 0, 1)
    return y / np.abs(y).max() * 112 + 128


def codifica(y):
    P = np.arange(256); coste = np.full(256, 1e12); coste[128] = 0; de = np.zeros((len(y), 256), np.uint8)
    origen = P[:, None] - SALTOS[None]; vale = (origen >= 0) & (origen < 256); origen = np.clip(origen, 0, 255)
    for i, v in enumerate(y):
        c = np.where(vale, coste[origen], 1e12); de[i] = c.argmin(1); coste = c.min(1) + (P - v) ** 2
    p = 128 if coste[128] < 1e11 else int(coste.argmin()); s = np.zeros(len(y), np.uint8)
    for i in range(len(y) - 1, -1, -1): s[i] = de[i, p]; p = int(origen[p, s[i]])
    return s


def main(sal, wav=None):
    y = sonido(); y = y[:len(y) // 120 * 120]       # trozos enteros de 60 bytes
    s = codifica(y); x = 128 + np.cumsum(SALTOS[s])
    print(len(s) // 2, "bytes; ruido %.1f dB" % (10 * np.log10(((y - 128) ** 2).mean() / ((x - y) ** 2).mean())))
    b = s[::2] << 4 | s[1::2]
    t = ["| Lo escribe choque.py (no tocar a mano): el sonido de los bolos.", '        .section .p0bca00,"ax"', "choque:"]
    t += ["        .byte   " + ", ".join(map(str, b[i:i + 30])) for i in range(0, len(b), 30)]
    t += ["choque_fin:", '        .section .nuevo,"ax"']
    with open(sal, "w", encoding="utf-8", newline="\n") as f: f.write("\n".join(t) + "\n")
    if wav:
        w = wave.open(wav, "wb"); w.setnchannels(1); w.setsampwidth(2); w.setframerate(HZ); w.writeframes(((x - 128) * 250).astype("<i2").tobytes()); w.close()


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "choque.s"), *sys.argv[2:3])
