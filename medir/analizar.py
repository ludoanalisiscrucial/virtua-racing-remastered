"""analizar.py TRAZA [FOTOGRAMAS]: tiempo ocioso del SVP (bucle de espera 0425-0437), ráfagas de trabajo (una por
imagen) medidas en fotogramas, y perfil por bloques de 32 palabras del código."""
import collections, re, sys
traza = sys.argv[1]
nfot = int(sys.argv[2]) if len(sys.argv) > 2 else 16
OCIO = set(range(0x425, 0x438))
cuenta = collections.Counter()
rafagas, actual, ocio, total = [], 0, 0, 0
ultimo = None
rx = re.compile(r"^([0-9A-F]{4}): ")
rl = re.compile(r"loops for (\d+) instructions")
for linea in open(traza, encoding="latin-1"):
    m = rx.match(linea)
    if m:
        pc = int(m.group(1), 16)
        n = 1
    else:
        m2 = rl.search(linea)
        if not m2 or ultimo is None:
            continue
        pc, n = ultimo, int(m2.group(1))
    ultimo = pc
    total += n
    cuenta[pc] += n
    if pc in OCIO:
        ocio += n
        if actual > 200:
            rafagas.append(actual)
        actual = 0 if actual > 200 else actual
    else:
        actual += n
if actual:
    rafagas.append(actual)
por_fot = total / nfot
print(f"instrucciones: {total}, por fotograma {por_fot:.0f}; ocio {100 * ocio / total:.1f} %")
print("ráfagas de trabajo (en fotogramas):", [round(r / por_fot, 2) for r in rafagas])
bloques = collections.Counter()
for pc, n in cuenta.items():
    bloques[pc & ~0x1F] += n
trabajo = total - ocio
print("bloques más caros (% del trabajo):")
for b, n in bloques.most_common(25):
    print(f"  {b:04X}-{b + 31:04X}: {100 * n / trabajo:5.1f} %")
with open(traza + ".pcs.txt", "w") as f:
    for pc, n in sorted(cuenta.items()):
        f.write(f"{pc:04X} {n}\n")
