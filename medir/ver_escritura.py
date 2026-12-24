"""ver_escritura.py escritura.txt — resume quien_escribe.lua: por fotograma y estado, tramos de PC que escriben y qué
direcciones tocan (agrupadas en bloques de 0x40 bytes)."""
import collections, sys
g = collections.OrderedDict()
for linea in open(sys.argv[1]):
    n, e, pc, a = linea.split()
    k = (int(n), int(e))
    g.setdefault(k, collections.OrderedDict())
    pc, a = int(pc, 16), int(a, 16)
    rut = pc & ~0xFF
    d = g[k].setdefault(rut, set())
    d.add(a)
for (n, e), ruts in g.items():
    print(f"fotograma {n} estado {e}:")
    for rut, dirs in ruts.items():
        bloques = sorted({a & ~0x3F for a in dirs})
        print(f"   PC {rut:06X}-{rut + 0xFF:06X}: {len(dirs):3d} palabras en " + " ".join(f"{b:06X}" for b in bloques))
