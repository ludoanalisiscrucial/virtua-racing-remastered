"""ver_fps.py fps.txt — de lo que apunta fps.lua: imágenes por segundo (cambios de $D8E0), pasos de física por
segundo (veces que el estado 3 ha corrido) y fotogramas en que el 68000 no llegó (el estado no avanza)."""
import sys
filas = [list(map(int, l.split())) for l in open(sys.argv[1])]
n = len(filas)
flips = sum(1 for a, b in zip(filas, filas[1:]) if a[3] != b[3])
pasos = sum(1 for a, b in zip(filas, filas[1:]) if a[1] == 12 and b[1] != 12)
quietos = sum(1 for a, b in zip(filas, filas[1:]) if a[1] == b[1])
seg = n / 59.92
print(f"{n} fotogramas ({seg:.1f} s): {flips / seg:.1f} imágenes/s, {pasos / seg:.1f} pasos de física/s, "
      f"{quietos} fotogramas sin avanzar el estado")
huecos = [b[0] - a[0] for a, b in zip([f for f, g in zip(filas, filas[1:]) if f[3] != g[3]],
                                      [g for f, g in zip(filas, filas[1:]) if f[3] != g[3]][1:])]
from collections import Counter
print("fotogramas entre imágenes:", dict(sorted(Counter(huecos).items())))
