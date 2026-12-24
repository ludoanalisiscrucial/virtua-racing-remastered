"""ver_dma.py vdp.txt: DMA de 68000 a VRAM por fotograma (palabras), separando lo que sale de la DRAM del SVP (imagen)
y de la RAM (marcador, sprites)."""
import collections, sys
reg = {}
por = collections.defaultdict(lambda: [0, 0, 0])
for l in open(sys.argv[1]):
    n, a, v = l.split()
    n, v = int(n), int(v, 16)
    palabras = [v >> 16, v & 0xFFFF] if v >> 16 else [v & 0xFFFF]
    for w in palabras:
        if w & 0xC000 == 0x8000:
            reg[(w >> 8) & 0x1F] = w & 0xFF
        elif w & 0xFF80 == 0x0080 and w < 0x100:      # segunda palabra de una orden con DMA (CD5)
            largo = reg.get(0x13, 0) | reg.get(0x14, 0) << 8
            src = (reg.get(0x15, 0) | reg.get(0x16, 0) << 8 | (reg.get(0x17, 0) & 0x7F) << 16) << 1
            k = 0 if 0x300000 <= src < 0x400000 else 1
            por[n][k] += largo
            por[n][2] += 1
for n in sorted(por):
    a, b, c = por[n]
    print(f"f{n}: imagen {a:5d} palabras, otras {b:5d}, DMAs {c}")
tot = sum(v[0] for v in por.values())
print("imagen por fotograma de media:", tot / len(por), " total", tot)
