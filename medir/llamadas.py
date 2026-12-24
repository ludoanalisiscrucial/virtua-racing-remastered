"""llamadas.py TRAZA.tr [PROFUNDIDAD] — árbol de llamadas (jsr/bsr … rts) de una traza del 68000 de MAME con las
instrucciones que cuesta cada llamada (incluidas sus hijas). Las interrupciones se cuentan aparte (rte)."""
import re, sys
rx = re.compile(r"^([0-9A-F]{6}): (\S+)\s*(.*)")
prof_max = int(sys.argv[2]) if len(sys.argv) > 2 else 2
pila = [["raiz", 0, 0, []]]  # nombre, instr, profundidad, hijos
espera_entrada = False
for linea in open(sys.argv[1], encoding="latin-1"):
    m = rx.match(linea)
    if not m:
        continue
    pc, op, arg = int(m.group(1), 16), m.group(2), m.group(3)
    if espera_entrada:
        nodo = [f"{pc:06X}", 0, len(pila), []]
        pila[-1][3].append(nodo)
        pila.append(nodo)
        espera_entrada = False
    for n in pila:
        n[1] += 1
    if op in ("jsr", "bsr", "bsr.w", "bsr.s", "bsr.b"):
        espera_entrada = True
    elif op in ("rts",) and len(pila) > 1:
        pila.pop()

def ver(n, nivel):
    if nivel > prof_max:
        return
    # agrupa hijos seguidos iguales
    grupos = []
    for h in n[3]:
        if grupos and grupos[-1][0] == h[0]:
            grupos[-1][1] += h[1]; grupos[-1][2] += 1
        else:
            grupos.append([h[0], h[1], 1, h])
    for nombre, ins, veces, h in grupos:
        print("  " * nivel + f"{nombre} {ins}" + (f" x{veces}" if veces > 1 else ""))
        if veces == 1:
            ver(h, nivel + 1)

print("total", pila[0][1])
ver(pila[0], 0)
