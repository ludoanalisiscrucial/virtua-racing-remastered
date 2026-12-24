"""ver_fot.py CARPETA: por fotograma, trabajo del SVP (instrucciones fuera de su bucle de espera) y del 68000
(instrucciones; las de bucles de espera aparte), y el recorrido del 68000 resumido en tramos de direcciones."""
import glob, os, re, sys
d = sys.argv[1]
rx = re.compile(r"^([0-9A-F]{4,6}): (.*)")
rl = re.compile(r"loops for (\d+) instructions")
OCIO_SVP = set(range(0x425, 0x438))

def leer(ruta):
    filas, ult = [], None
    for linea in open(ruta, encoding="latin-1"):
        m = rx.match(linea)
        if m:
            ult = (int(m.group(1), 16), m.group(2).strip())
            filas.append([ult[0], ult[1], 1])
        else:
            m2 = rl.search(linea)
            if m2 and filas:
                filas[-1][2] += int(m2.group(1))
    return filas

for svp in sorted(glob.glob(os.path.join(d, "svp_*.tr"))):
    k = svp[-7:-3]
    s = leer(svp)
    tot = sum(f[2] for f in s); ocio = sum(f[2] for f in s if f[0] in OCIO_SVP)
    m = leer(os.path.join(d, f"m68k_{k}.tr"))
    mt = sum(f[2] for f in m)
    bucles = sum(f[2] - 1 for f in m if f[2] > 1)
    print(f"== fotograma {k}: SVP {tot} instr, trabajo {tot - ocio} ({100 * (tot - ocio) / max(tot, 1):.0f} %) | "
          f"68000 {mt} instr, en bucles {bucles}")
    # tramos del 68000
    tramos, ini, prev, cnt = [], None, None, 0
    for pc, txt, c in m:
        if prev is None or abs(pc - prev) > 0x40:
            if ini is not None:
                tramos.append((ini, prev, cnt))
            ini, cnt = pc, 0
        cnt += c; prev = pc
    tramos.append((ini, prev, cnt))
    # agrupar tramos repetidos seguidos
    sal = []
    for t in tramos:
        if sal and sal[-1][0] == t[0]:
            sal[-1][2] += t[2]; sal[-1][3] += 1
        else:
            sal.append([t[0], t[1], t[2], 1])
    print("   " + " ".join(f"{a:06X}-{b:06X}:{c}{'x' + str(r) if r > 1 else ''}" for a, b, c, r in sal[:80]))
    vdp = [(pc, txt) for pc, txt, c in m if "C00004" in txt.upper() or "c00004" in txt]
    if vdp:
        print("   VDP:", " ".join(f"{pc:06X}" for pc, _ in vdp[:20]))
