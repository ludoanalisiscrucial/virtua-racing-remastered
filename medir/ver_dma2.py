"""ver_dma2.py dma.txt — de lo que apunta fps.lua en cada DMA («fotograma trabajo d8e0 d86c»): cada cuántos
fotogramas cambia la imagen en pantalla (trabajo 8 con $D8E0 distinto del anterior), fotogramas sin DMA y el reparto
de trabajos."""
import collections, sys
filas = [list(map(int, l.split())) for l in open(sys.argv[1])]
cambios, ultimo, prev = [], None, None
for n, trabajo, d8e0, _ in filas:
    if trabajo == 8 and d8e0 != prev:
        if ultimo is not None:
            cambios.append(n - ultimo)
        ultimo, prev = n, d8e0
fot = [f[0] for f in filas]
sin = (fot[-1] - fot[0] + 1) - len(set(fot))
seg = (fot[-1] - fot[0] + 1) / 59.92
print(f"{len(cambios) / seg:.1f} imágenes/s; fotogramas entre imágenes {dict(sorted(collections.Counter(cambios).items()))}; "
      f"fotogramas sin DMA {sin}")
print("trabajos:", dict(sorted(collections.Counter(f[1] for f in filas).items())))
