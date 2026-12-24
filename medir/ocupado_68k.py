"""ocupado_68k.py CARPETA: por fotograma, instrucciones del 68000 en espera (bucle FF000C-FF0010, bucle 0248AC-0248B4
y la interrupción corta 020D7E-020D82-020DC0) frente al resto, y las rutinas (entradas tras jsr/bsr) más caras."""
import collections, glob, os, re, sys
rx = re.compile(r"^([0-9A-F]{6}): (\S+)\s*(.*)")
ESPERA = {0xFF000C, 0xFF0010, 0x0248AC, 0x0248B2, 0x0248B4, 0x0248B6, 0x0248BA}
ISR = {0x020D7E, 0x020D82, 0x020DC0}
for ruta in sorted(glob.glob(os.path.join(sys.argv[1], "m68k_*.tr"))):
    tot = esp = isr = 0
    pila, coste = [], collections.Counter()
    for linea in open(ruta, encoding="latin-1"):
        m = rx.match(linea)
        if not m:
            continue
        pc = int(m.group(1), 16)
        tot += 1
        if pc in ESPERA:
            esp += 1
        elif pc in ISR:
            isr += 1
        else:
            coste[pc >> 8] += 1
    print(f"{os.path.basename(ruta)}: {tot} instr; espera {100 * esp / tot:.0f} %, interrupción corta {100 * isr / tot:.0f} %,"
          f" trabajo {100 * (tot - esp - isr) / tot:.0f} %")
    print("   páginas de 256 bytes más caras:", " ".join(f"{p << 8:06X}:{n}" for p, n in coste.most_common(8)))
