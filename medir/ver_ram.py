"""ver_ram.py ram.txt [ZONA] — de cada palabra (16 bits) de la zona: cuántas veces cambia, en qué estado de la carrera
($D8DE del fotograma anterior) cambia, y unos valores de muestra. Sirve para encontrar posición, velocidad, ángulos y
relojes del coche, y para ver si avanzan una vez por imagen (todas en el mismo estado) o por fotograma."""
import collections, sys
zonas = collections.defaultdict(dict)
for linea in open(sys.argv[1]):
    n, z, h = linea.split()
    zonas[int(z, 16)][int(n)] = [int(h[i:i + 4], 16) for i in range(0, len(h), 4)]
glob = zonas[0xFFD800]
quiero = int(sys.argv[2], 16) if len(sys.argv) > 2 else 0xFF9000
d = zonas[quiero]
fot = sorted(d)
estado = {n: glob[n][0xDE // 2] for n in fot}
for i in range(len(d[fot[0]])):
    cambios, por_estado, mues = 0, collections.Counter(), []
    for a, b in zip(fot, fot[1:]):
        if d[a][i] != d[b][i]:
            cambios += 1
            por_estado[estado[a]] += 1
    if cambios:
        serie = [d[n][i] for n in fot[::40]]
        print(f"+{2 * i:03X}: {cambios:4d} cambios, estado previo {dict(sorted(por_estado.items()))}  "
              + " ".join(f"{v:04X}" for v in serie[:12]))
